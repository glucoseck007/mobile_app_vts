package vn.dktn.vts.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.util.ReflectionTestUtils;
import vn.dktn.vts.dto.payment.SepayWebhookRequest;
import vn.dktn.vts.entity.PaymentTransaction;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.repository.PaymentTransactionRepository;
import vn.dktn.vts.repository.UserRepository;

import java.time.LocalDateTime;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("PremiumService Tests")
class PremiumServiceTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private PaymentTransactionRepository paymentTransactionRepository;

    @Mock
    private NotificationService notificationService;

    @InjectMocks
    private PremiumService premiumService;

    private User testUser;
    private SepayWebhookRequest validWebhookRequest;

    @BeforeEach
    void setUp() {
        // Set the premium duration and price via reflection
        ReflectionTestUtils.setField(premiumService, "premiumDurationDays", 30);
        ReflectionTestUtils.setField(premiumService, "premiumPrice", 45000L);

        testUser = new User();
        testUser.setId(1L);
        testUser.setEmail("test@example.com");
        // No is_premium field anymore - premium is derived from premiumExpiryDate
        testUser.setPremiumExpiryDate(null);

        validWebhookRequest = SepayWebhookRequest.builder()
                .id(12345L)
                .gateway("Vietcombank")
                .transactionDate("2024-12-30 10:00:00")
                .accountNumber("1234567890")
                .content("VTS1 thanh toan premium")
                .transferType("in")
                .transferAmount(45000L)
                .referenceCode("MBVCB.123456789")
                .build();
    }

    @Nested
    @DisplayName("extractUserIdFromContent tests")
    class ExtractUserIdFromContentTests {

        @Test
        @DisplayName("Should extract userId from valid content with VTS prefix")
        void shouldExtractUserIdFromValidContent() {
            Long userId = premiumService.extractUserIdFromContent("VTS123 thanh toan");
            assertEquals(123L, userId);
        }

        @Test
        @DisplayName("Should extract userId when VTS is at different positions")
        void shouldExtractUserIdFromMiddleOfContent() {
            Long userId = premiumService.extractUserIdFromContent("thanh toan VTS456 premium");
            assertEquals(456L, userId);
        }

        @Test
        @DisplayName("Should return null for content without VTS prefix")
        void shouldReturnNullForContentWithoutVTS() {
            Long userId = premiumService.extractUserIdFromContent("thanh toan 123 premium");
            assertNull(userId);
        }

        @Test
        @DisplayName("Should return null for empty content")
        void shouldReturnNullForEmptyContent() {
            Long userId = premiumService.extractUserIdFromContent("");
            assertNull(userId);
        }

        @Test
        @DisplayName("Should return null for null content")
        void shouldReturnNullForNullContent() {
            Long userId = premiumService.extractUserIdFromContent(null);
            assertNull(userId);
        }

        @Test
        @DisplayName("Should handle lowercase vts prefix")
        void shouldHandleLowercaseVtsPrefix() {
            Long userId = premiumService.extractUserIdFromContent("vts789 thanh toan");
            assertEquals(789L, userId);
        }

        @Test
        @DisplayName("Should extract only first VTS match")
        void shouldExtractFirstVtsMatch() {
            Long userId = premiumService.extractUserIdFromContent("VTS100 VTS200 thanh toan");
            assertEquals(100L, userId);
        }

        @Test
        @DisplayName("Should handle VTS at end of content")
        void shouldHandleVtsAtEnd() {
            Long userId = premiumService.extractUserIdFromContent("thanh toan VTS999");
            assertEquals(999L, userId);
        }

        @Test
        @DisplayName("Should handle mixed case VTS")
        void shouldHandleMixedCaseVts() {
            Long userId = premiumService.extractUserIdFromContent("Vts555 thanh toan");
            assertEquals(555L, userId);
        }
    }

    @Nested
    @DisplayName("processPayment tests")
    class ProcessPaymentTests {

        @Test
        @DisplayName("Should successfully process valid payment and set 30-day premium")
        void shouldProcessValidPaymentAndSetPremium() {
            when(paymentTransactionRepository.existsBySepayTransactionId(12345L)).thenReturn(false);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(paymentTransactionRepository.save(any(PaymentTransaction.class)))
                    .thenAnswer(invocation -> invocation.getArgument(0));
            when(userRepository.save(any(User.class))).thenAnswer(invocation -> invocation.getArgument(0));

            boolean result = premiumService.processPayment(validWebhookRequest);

            assertTrue(result);
            assertTrue(testUser.isPremium());
            assertNotNull(testUser.getPremiumExpiryDate());
            assertTrue(testUser.getPremiumExpiryDate().isAfter(LocalDateTime.now()));
            verify(paymentTransactionRepository).save(any(PaymentTransaction.class));
            verify(userRepository).save(testUser);
        }

        @Test
        @DisplayName("Should reject duplicate payment with same transaction ID")
        void shouldRejectDuplicatePayment() {
            when(paymentTransactionRepository.existsBySepayTransactionId(12345L)).thenReturn(true);

            boolean result = premiumService.processPayment(validWebhookRequest);

            assertTrue(result); // Still return true to prevent Sepay retry
            verify(userRepository, never()).save(any(User.class));
        }

        @Test
        @DisplayName("Should reject payment when user not found")
        void shouldRejectPaymentWhenUserNotFound() {
            when(paymentTransactionRepository.existsBySepayTransactionId(12345L)).thenReturn(false);
            when(userRepository.findById(1L)).thenReturn(Optional.empty());

            boolean result = premiumService.processPayment(validWebhookRequest);

            assertFalse(result);
            verify(userRepository, never()).save(any(User.class));
        }

        @Test
        @DisplayName("Should reject payment when content has no valid user ID")
        void shouldRejectPaymentWhenNoValidUserId() {
            validWebhookRequest.setContent("thanh toan khong co user id");
            when(paymentTransactionRepository.existsBySepayTransactionId(12345L)).thenReturn(false);

            boolean result = premiumService.processPayment(validWebhookRequest);

            assertFalse(result);
            verify(userRepository, never()).save(any(User.class));
        }

        @Test
        @DisplayName("Should reject outgoing transfers (transferType = out)")
        void shouldRejectOutgoingTransfers() {
            validWebhookRequest.setTransferType("out");

            boolean result = premiumService.processPayment(validWebhookRequest);

            assertFalse(result);
            verify(userRepository, never()).save(any(User.class));
        }

        @Test
        @DisplayName("Should reject payment when amount is less than premium price")
        void shouldRejectPaymentWhenAmountTooLow() {
            validWebhookRequest.setTransferAmount(30000L); // Less than 45000
            when(paymentTransactionRepository.existsBySepayTransactionId(12345L)).thenReturn(false);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));

            boolean result = premiumService.processPayment(validWebhookRequest);

            assertFalse(result);
            verify(userRepository, never()).save(any(User.class));
        }

        @Test
        @DisplayName("Should grant 60 days premium for 90000 VND payment")
        void shouldGrantProportionalDaysForLargerPayment() {
            validWebhookRequest.setTransferAmount(90000L); // 2x premium price = 60 days
            when(paymentTransactionRepository.existsBySepayTransactionId(12345L)).thenReturn(false);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(paymentTransactionRepository.save(any(PaymentTransaction.class)))
                    .thenAnswer(invocation -> invocation.getArgument(0));
            when(userRepository.save(any(User.class))).thenAnswer(invocation -> invocation.getArgument(0));

            boolean result = premiumService.processPayment(validWebhookRequest);

            assertTrue(result);
            assertTrue(testUser.isPremium());
            // Should be approximately 60 days (2 * 30 days)
            assertTrue(testUser.getPremiumExpiryDate().isAfter(LocalDateTime.now().plusDays(59)));
            assertTrue(testUser.getPremiumExpiryDate().isBefore(LocalDateTime.now().plusDays(61)));
        }

        @Test
        @DisplayName("Should save payment transaction record on success")
        void shouldSavePaymentTransactionOnSuccess() {
            when(paymentTransactionRepository.existsBySepayTransactionId(12345L)).thenReturn(false);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(paymentTransactionRepository.save(any(PaymentTransaction.class)))
                    .thenAnswer(invocation -> invocation.getArgument(0));
            when(userRepository.save(any(User.class))).thenAnswer(invocation -> invocation.getArgument(0));

            premiumService.processPayment(validWebhookRequest);

            verify(paymentTransactionRepository, times(1)).save(any(PaymentTransaction.class));
        }
    }

    @Nested
    @DisplayName("upgradeToPremium tests")
    class UpgradeToPremiumTests {

        @Test
        @DisplayName("Should set expiry date for new premium user")
        void shouldSetExpiryForNewUser() {
            when(userRepository.save(any(User.class))).thenAnswer(invocation -> invocation.getArgument(0));

            premiumService.upgradeToPremium(testUser);

            assertTrue(testUser.isPremium());
            assertNotNull(testUser.getPremiumExpiryDate());
            // Expiry should be approximately 30 days from now
            assertTrue(testUser.getPremiumExpiryDate().isAfter(LocalDateTime.now().plusDays(29)));
            assertTrue(testUser.getPremiumExpiryDate().isBefore(LocalDateTime.now().plusDays(31)));
            verify(userRepository).save(testUser);
        }

        @Test
        @DisplayName("Should extend premium expiry if user already has active premium")
        void shouldExtendPremiumIfAlreadyActive() {
            LocalDateTime currentExpiry = LocalDateTime.now().plusDays(10);
            testUser.setPremiumExpiryDate(currentExpiry);
            when(userRepository.save(any(User.class))).thenAnswer(invocation -> invocation.getArgument(0));

            premiumService.upgradeToPremium(testUser);

            assertTrue(testUser.isPremium());
            // Should extend from current expiry, not from now
            assertTrue(testUser.getPremiumExpiryDate().isAfter(currentExpiry.plusDays(29)));
            assertTrue(testUser.getPremiumExpiryDate().isBefore(currentExpiry.plusDays(31)));
            verify(userRepository).save(testUser);
        }

        @Test
        @DisplayName("Should start fresh if user has expired premium")
        void shouldStartFreshIfPremiumExpired() {
            testUser.setPremiumExpiryDate(LocalDateTime.now().minusDays(5)); // Expired 5 days ago
            when(userRepository.save(any(User.class))).thenAnswer(invocation -> invocation.getArgument(0));

            premiumService.upgradeToPremium(testUser);

            assertTrue(testUser.isPremium());
            // Should start from now, not extend from expired date
            assertTrue(testUser.getPremiumExpiryDate().isAfter(LocalDateTime.now().plusDays(29)));
            assertTrue(testUser.getPremiumExpiryDate().isBefore(LocalDateTime.now().plusDays(31)));
            verify(userRepository).save(testUser);
        }
    }

    @Nested
    @DisplayName("isPremium tests")
    class IsPremiumTests {

        @Test
        @DisplayName("Should return true for user with active premium (not expired)")
        void shouldReturnTrueForActivePremiumUser() {
            testUser.setPremiumExpiryDate(LocalDateTime.now().plusDays(15));
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));

            boolean result = premiumService.isPremium(1L);

            assertTrue(result);
        }

        @Test
        @DisplayName("Should return false for user with expired premium")
        void shouldReturnFalseForExpiredPremiumUser() {
            testUser.setPremiumExpiryDate(LocalDateTime.now().minusDays(1)); // Expired
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));

            boolean result = premiumService.isPremium(1L);

            assertFalse(result);
        }

        @Test
        @DisplayName("Should return false for non-premium user (null expiry)")
        void shouldReturnFalseForNonPremiumUser() {
            testUser.setPremiumExpiryDate(null);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));

            boolean result = premiumService.isPremium(1L);

            assertFalse(result);
        }

        @Test
        @DisplayName("Should return false for non-existent user")
        void shouldReturnFalseForNonExistentUser() {
            when(userRepository.findById(999L)).thenReturn(Optional.empty());

            boolean result = premiumService.isPremium(999L);

            assertFalse(result);
        }

        @Test
        @DisplayName("Should return false for user with null expiry date")
        void shouldReturnFalseForUserWithNullExpiry() {
            testUser.setPremiumExpiryDate(null);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));

            boolean result = premiumService.isPremium(1L);

            assertFalse(result);
        }
    }

    @Nested
    @DisplayName("getRemainingPremiumDays tests")
    class GetRemainingPremiumDaysTests {

        @Test
        @DisplayName("Should return correct remaining days for active premium")
        void shouldReturnCorrectRemainingDays() {
            testUser.setPremiumExpiryDate(LocalDateTime.now().plusDays(20));
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));

            long remainingDays = premiumService.getRemainingPremiumDays(1L);

            assertTrue(remainingDays >= 19 && remainingDays <= 20);
        }

        @Test
        @DisplayName("Should return 0 for expired premium")
        void shouldReturnZeroForExpiredPremium() {
            testUser.setPremiumExpiryDate(LocalDateTime.now().minusDays(5));
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));

            long remainingDays = premiumService.getRemainingPremiumDays(1L);

            assertEquals(0L, remainingDays);
        }

        @Test
        @DisplayName("Should return 0 for non-premium user")
        void shouldReturnZeroForNonPremiumUser() {
            testUser.setPremiumExpiryDate(null);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));

            long remainingDays = premiumService.getRemainingPremiumDays(1L);

            assertEquals(0L, remainingDays);
        }
    }

    @Nested
    @DisplayName("getPremiumExpiryDate tests")
    class GetPremiumExpiryDateTests {

        @Test
        @DisplayName("Should return expiry date for active premium user")
        void shouldReturnExpiryDateForActivePremium() {
            LocalDateTime expectedExpiry = LocalDateTime.now().plusDays(15);
            testUser.setPremiumExpiryDate(expectedExpiry);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));

            LocalDateTime expiryDate = premiumService.getPremiumExpiryDate(1L);

            assertEquals(expectedExpiry, expiryDate);
        }

        @Test
        @DisplayName("Should return null for expired premium user")
        void shouldReturnNullForExpiredPremium() {
            testUser.setPremiumExpiryDate(LocalDateTime.now().minusDays(1));
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));

            LocalDateTime expiryDate = premiumService.getPremiumExpiryDate(1L);

            assertNull(expiryDate);
        }

        @Test
        @DisplayName("Should return null for non-premium user")
        void shouldReturnNullForNonPremiumUser() {
            testUser.setPremiumExpiryDate(null);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));

            LocalDateTime expiryDate = premiumService.getPremiumExpiryDate(1L);

            assertNull(expiryDate);
        }
    }
}
