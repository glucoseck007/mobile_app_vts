package vn.dktn.vts.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.dto.payment.SepayWebhookRequest;
import vn.dktn.vts.entity.PaymentTransaction;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.repository.PaymentTransactionRepository;
import vn.dktn.vts.repository.UserRepository;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Optional;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Service for handling premium subscription and Sepay payment processing.
 * Premium is a 30-day subscription determined by premiumExpiryDate.
 */
@Service
public class PremiumService {
    private static final Logger logger = LoggerFactory.getLogger(PremiumService.class);

    // Pattern to match VTS followed by digits (case insensitive)
    private static final Pattern USER_ID_PATTERN = Pattern.compile("(?i)VTS(\\d+)");

    @Value("${premium.duration-days:30}")
    private int premiumDurationDays;

    @Value("${premium.price:45000}")
    private long premiumPrice;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private PaymentTransactionRepository paymentTransactionRepository;

    @Autowired
    private NotificationService notificationService;

    /**
     * Extract userId from payment content.
     * Looks for pattern like "VTS123" where 123 is the userId.
     *
     * @param content The transfer content from Sepay
     * @return The extracted userId or null if not found
     */
    public Long extractUserIdFromContent(String content) {
        if (content == null || content.isEmpty()) {
            return null;
        }

        Matcher matcher = USER_ID_PATTERN.matcher(content);
        if (matcher.find()) {
            try {
                return Long.parseLong(matcher.group(1));
            } catch (NumberFormatException e) {
                logger.warn("Failed to parse userId from content: {}", content);
                return null;
            }
        }
        return null;
    }

    /**
     * Process an incoming payment from Sepay webhook.
     * 
     * @param request The Sepay webhook request
     * @return true if payment was processed (or already processed), false if
     *         processing failed
     */
    @Transactional
    public boolean processPayment(SepayWebhookRequest request) {
        logger.info("Processing Sepay payment: id={}, amount={}, content={}",
                request.getId(), request.getTransferAmount(), request.getContent());

        // Only process incoming transfers
        if (!"in".equals(request.getTransferType())) {
            logger.info("Ignoring outgoing transfer: id={}", request.getId());
            return false;
        }

        // Check for duplicate transaction
        if (paymentTransactionRepository.existsBySepayTransactionId(request.getId())) {
            logger.info("Duplicate transaction detected, already processed: id={}", request.getId());
            return true; // Return true to prevent Sepay from retrying
        }

        // Extract userId from content
        Long userId = extractUserIdFromContent(request.getContent());
        if (userId == null) {
            logger.warn("Could not extract userId from content: {}", request.getContent());
            return false;
        }

        // Find user
        Optional<User> userOpt = userRepository.findById(userId);
        if (userOpt.isEmpty()) {
            logger.warn("User not found: id={}", userId);
            return false;
        }

        User user = userOpt.get();

        // Validate payment amount - must be at least the premium price
        Long amount = request.getTransferAmount();
        if (amount == null || amount < premiumPrice) {
            logger.warn("Payment amount {} is less than required premium price {} for user {}",
                    amount, premiumPrice, userId);
            return false;
        }

        // Calculate premium days based on amount paid (proportional)
        // e.g., 45000 VND = 30 days, 90000 VND = 60 days
        int paidDays = (int) ((amount / premiumPrice) * premiumDurationDays);
        logger.info("User {} paid {} VND, granting {} days of premium", userId, amount, paidDays);

        // Create payment transaction record
        PaymentTransaction transaction = PaymentTransaction.builder()
                .sepayTransactionId(request.getId())
                .referenceCode(request.getReferenceCode())
                .userId(userId)
                .amount(amount)
                .gateway(request.getGateway())
                .content(request.getContent())
                .transactionDate(parseTransactionDate(request.getTransactionDate()))
                .status(PaymentTransaction.PaymentStatus.SUCCESS)
                .build();

        paymentTransactionRepository.save(transaction);

        // Upgrade/extend user premium subscription with calculated days
        upgradeToPremium(user, paidDays);

        // Send push notification
        notificationService.sendPremiumActivatedNotification(user, paidDays / premiumDurationDays);

        logger.info("Successfully upgraded/extended user {} premium subscription for {} days",
                userId, paidDays);
        return true;
    }

    /**
     * Upgrade or extend a user's premium subscription.
     * If user already has active premium, extends from current expiry date.
     * Otherwise, starts from now.
     *
     * @param user The user to upgrade
     * @param days Number of premium days to add
     */
    @Transactional
    public void upgradeToPremium(User user, int days) {
        LocalDateTime newExpiryDate;
        if (user.isPremium() && user.getPremiumExpiryDate() != null) {
            // Extend from current expiry date
            newExpiryDate = user.getPremiumExpiryDate().plusDays(days);
            logger.info("Extending user {} premium from {} to {} (+{} days)",
                    user.getId(), user.getPremiumExpiryDate(), newExpiryDate, days);
        } else {
            // Start fresh from now
            newExpiryDate = LocalDateTime.now().plusDays(days);
            logger.info("Setting user {} premium expiry to {} ({} days)", user.getId(), newExpiryDate, days);
        }

        user.setPremiumExpiryDate(newExpiryDate);
        userRepository.save(user);
        logger.info("User {} upgraded to premium until {}", user.getId(), newExpiryDate);
    }

    /**
     * Upgrade a user with the default premium duration.
     * Convenience method for testing.
     *
     * @param user The user to upgrade
     */
    @Transactional
    public void upgradeToPremium(User user) {
        upgradeToPremium(user, premiumDurationDays);
    }

    /**
     * Check if a user currently has active premium subscription.
     * Premium is active if expiry date is set and in the future.
     *
     * @param userId The user ID
     * @return true if user has active premium, false otherwise
     */
    public boolean isPremium(Long userId) {
        return userRepository.findById(userId)
                .map(User::isPremium)
                .orElse(false);
    }

    /**
     * Get the premium expiry date for a user.
     *
     * @param userId The user ID
     * @return The expiry date or null if not premium
     */
    public LocalDateTime getPremiumExpiryDate(Long userId) {
        return userRepository.findById(userId)
                .filter(User::isPremium)
                .map(User::getPremiumExpiryDate)
                .orElse(null);
    }

    /**
     * Get remaining premium days for a user.
     *
     * @param userId The user ID
     * @return Number of days remaining, or 0 if not premium
     */
    public long getRemainingPremiumDays(Long userId) {
        return userRepository.findById(userId)
                .filter(User::isPremium)
                .map(user -> {
                    LocalDateTime expiry = user.getPremiumExpiryDate();
                    if (expiry == null)
                        return 0L;
                    long days = java.time.temporal.ChronoUnit.DAYS.between(LocalDateTime.now(), expiry);
                    return Math.max(0, days);
                })
                .orElse(0L);
    }

    /**
     * Parse transaction date from Sepay format.
     */
    private LocalDateTime parseTransactionDate(String dateStr) {
        if (dateStr == null || dateStr.isEmpty()) {
            return null;
        }
        try {
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
            return LocalDateTime.parse(dateStr, formatter);
        } catch (Exception e) {
            logger.warn("Failed to parse transaction date: {}", dateStr);
            return null;
        }
    }
}
