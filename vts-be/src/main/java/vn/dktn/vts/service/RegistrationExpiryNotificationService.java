package vn.dktn.vts.service;

import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.Notification;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.VehicleRegistration;
import vn.dktn.vts.repository.NotificationRepository;
import vn.dktn.vts.repository.VehicleRegistrationRepository;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Service xử lý thông báo hết hạn đăng kiểm xe.
 *
 * Tính năng:
 * - Thông báo trước 3, 7, 14 ngày hết hạn đăng kiểm
 * - Gửi thông báo lúc 8h, 15h, 20h hàng ngày
 * - Hỗ trợ test mode (5 phút)
 * - Người dùng có thể tắt thông báo
 */
@Slf4j
@Service
public class RegistrationExpiryNotificationService {

    // Các mốc thông báo hợp lệ (số ngày trước khi hết hạn)
    public static final List<Integer> VALID_NOTIFY_DAYS = Arrays.asList(0, 3, 7, 14);

    // Test mode: 5 phút (được lưu dưới dạng -5 để phân biệt với ngày)
    public static final int TEST_MODE_MINUTES = -5;

    // Cache để tránh gửi thông báo trùng lặp trong cùng 1 ngày
    // Key: "userId_vehicleId_daysRemaining", Value: timestamp đã gửi
    private final Map<String, LocalDateTime> sentNotificationCache = new ConcurrentHashMap<>();

    // Cache cho test notifications
    // Key: "userId_vehicleId_test", Value: scheduled time
    private final Map<String, LocalDateTime> testNotificationSchedule = new ConcurrentHashMap<>();

    @Autowired
    private VehicleRegistrationRepository vehicleRegistrationRepository;

    @Autowired
    private NotificationRepository notificationRepository;

    /**
     * Scheduled job chạy lúc 8h sáng mỗi ngày
     * Cron: "0 0 8 * * ?" = 8:00 AM
     */
    @Scheduled(cron = "0 0 8 * * ?")
    public void sendMorningNotifications() {
        log.info("=== Starting morning (8 AM) expiry notification job ===");
        processExpiryNotifications();
    }

    /**
     * Scheduled job chạy lúc 3h chiều mỗi ngày
     * Cron: "0 0 15 * * ?" = 3:00 PM
     */
    @Scheduled(cron = "0 0 15 * * ?")
    public void sendAfternoonNotifications() {
        log.info("=== Starting afternoon (3 PM) expiry notification job ===");
        processExpiryNotifications();
    }

    /**
     * Scheduled job chạy lúc 8h tối mỗi ngày
     * Cron: "0 0 20 * * ?" = 8:00 PM
     */
    @Scheduled(cron = "0 0 20 * * ?")
    public void sendEveningNotifications() {
        log.info("=== Starting evening (8 PM) expiry notification job ===");
        processExpiryNotifications();
    }

    /**
     * Scheduled job chạy mỗi phút để check test notifications
     */
    @Scheduled(fixedRate = 60000) // Every 1 minute
    public void processTestNotifications() {
        if (testNotificationSchedule.isEmpty()) {
            return;
        }

        LocalDateTime now = LocalDateTime.now();
        List<String> keysToRemove = new ArrayList<>();

        for (Map.Entry<String, LocalDateTime> entry : testNotificationSchedule.entrySet()) {
            if (now.isAfter(entry.getValue()) || now.isEqual(entry.getValue())) {
                String[] parts = entry.getKey().split("_");
                if (parts.length >= 3) {
                    Long userId = Long.parseLong(parts[0]);
                    Long vehicleId = Long.parseLong(parts[1]);
                    sendTestNotificationForVehicle(userId, vehicleId);
                }
                keysToRemove.add(entry.getKey());
            }
        }

        keysToRemove.forEach(testNotificationSchedule::remove);
    }

    /**
     * Xử lý và gửi thông báo hết hạn cho tất cả vehicle registrations
     */
    @Transactional(readOnly = true)
    public void processExpiryNotifications() {
        LocalDate today = LocalDate.now();

        // Lấy tất cả vehicle registrations có notifyDays được cấu hình
        List<VehicleRegistration> registrations = vehicleRegistrationRepository.findAll();

        int totalProcessed = 0;
        int notificationsSent = 0;

        for (VehicleRegistration registration : registrations) {
            if (registration.getNotifyDays() == null || registration.getNotifyDays().isEmpty()) {
                continue;
            }

            if (registration.getExpiryDate() == null) {
                continue;
            }

            // Parse notifyDays
            List<Integer> notifyDaysList = parseNotifyDays(registration.getNotifyDays());

            // Bỏ qua nếu notifyDays rỗng (người dùng tắt thông báo)
            if (notifyDaysList.isEmpty()) {
                continue;
            }

            // Tính số ngày còn lại đến ngày hết hạn
            long daysUntilExpiry = ChronoUnit.DAYS.between(today, registration.getExpiryDate());

            // Kiểm tra xem có cần gửi thông báo không
            if (shouldSendNotification(notifyDaysList, daysUntilExpiry)) {
                User user = registration.getVehicle().getUser();
                if (user != null && user.getFcmToken() != null && !user.getFcmToken().isEmpty()) {
                    String cacheKey = generateCacheKey(user.getId(), registration.getVehicle().getId(), (int) daysUntilExpiry);

                    // Kiểm tra đã gửi trong ngày chưa
                    if (!hasNotificationBeenSent(cacheKey)) {
                        sendExpiryNotification(user, registration, (int) daysUntilExpiry);
                        markNotificationSent(cacheKey);
                        notificationsSent++;
                    }
                }
            }
            totalProcessed++;
        }

        log.info("Expiry notification job completed. Processed: {}, Notifications sent: {}",
                totalProcessed, notificationsSent);

        // Dọn dẹp cache cũ (xóa các entry từ ngày hôm trước)
        cleanupOldCacheEntries();
    }

    /**
     * Đăng ký test notification cho một vehicle registration
     * Thông báo sẽ được gửi sau 5 phút
     */
    public void scheduleTestNotification(Long userId, Long vehicleId) {
        String key = userId + "_" + vehicleId + "_test";
        LocalDateTime scheduledTime = LocalDateTime.now().plusMinutes(5);
        testNotificationSchedule.put(key, scheduledTime);
        log.info("Scheduled test notification for user {} vehicle {} at {}", userId, vehicleId, scheduledTime);
    }

    /**
     * Gửi test notification ngay lập tức (cho development/testing)
     */
    @Transactional(readOnly = true)
    public void sendTestNotificationNow(Long userId, Long vehicleId) {
        sendTestNotificationForVehicle(userId, vehicleId);
    }

    /**
     * Gửi test notification cho một vehicle cụ thể
     */
    private void sendTestNotificationForVehicle(Long userId, Long vehicleId) {
        List<VehicleRegistration> registrations = vehicleRegistrationRepository.findByVehicleId(vehicleId);
        if (registrations.isEmpty()) {
            log.warn("No registration found for vehicle {} to send test notification", vehicleId);
            return;
        }

        VehicleRegistration registration = registrations.get(0);
        User user = registration.getVehicle().getUser();

        if (user == null || !user.getId().equals(userId)) {
            log.warn("User mismatch for test notification. Expected: {}, Found: {}",
                    userId, user != null ? user.getId() : "null");
            return;
        }

        if (user.getFcmToken() == null || user.getFcmToken().isEmpty()) {
            log.warn("User {} has no FCM token for test notification", userId);
            return;
        }

        // Gửi test notification
        String plateNumber = registration.getVehicle().getPlateNumber();
        String title = "[TEST] Nhắc nhở đăng kiểm xe";
        String body = String.format("Đây là thông báo test cho xe %s. Thông báo thực tế sẽ gửi trước ngày hết hạn đăng kiểm.",
                plateNumber);

        Map<String, String> data = new HashMap<>();
        data.put("type", "REGISTRATION_EXPIRY_TEST");
        data.put("vehicleId", vehicleId.toString());
        data.put("plateNumber", plateNumber);

        sendPushNotificationInternal(user, title, body, data);
        saveNotificationToDb(user, "REGISTRATION_EXPIRY_TEST", title, body);

        log.info("Test notification sent successfully for user {} vehicle {}", userId, vehicleId);
    }

    /**
     * Parse chuỗi notifyDays thành list số ngày
     * VD: "3,7,14" -> [3, 7, 14]
     * VD: "" hoặc "0" -> [] (tắt thông báo)
     * VD: "-5" -> test mode
     */
    private List<Integer> parseNotifyDays(String notifyDays) {
        if (notifyDays == null || notifyDays.trim().isEmpty()) {
            return Collections.emptyList();
        }

        List<Integer> result = new ArrayList<>();
        String[] parts = notifyDays.split(",");

        for (String part : parts) {
            try {
                int days = Integer.parseInt(part.trim());
                // 0 có nghĩa là tắt thông báo
                if (days == 0) {
                    return Collections.emptyList();
                }
                // Chỉ thêm các giá trị hợp lệ (3, 7, 14) hoặc test mode (-5)
                if (VALID_NOTIFY_DAYS.contains(days) || days == TEST_MODE_MINUTES) {
                    result.add(days);
                }
            } catch (NumberFormatException e) {
                log.warn("Invalid notifyDays value: {}", part);
            }
        }

        return result;
    }

    /**
     * Kiểm tra có cần gửi thông báo dựa trên cấu hình và số ngày còn lại
     */
    private boolean shouldSendNotification(List<Integer> notifyDaysList, long daysUntilExpiry) {
        // Chỉ gửi thông báo nếu số ngày còn lại khớp với cấu hình
        for (Integer notifyDay : notifyDaysList) {
            if (notifyDay > 0 && notifyDay == daysUntilExpiry) {
                return true;
            }
        }
        return false;
    }

    /**
     * Gửi thông báo hết hạn đăng kiểm
     */
    @Transactional
    public void sendExpiryNotification(User user, VehicleRegistration registration, int daysRemaining) {
        String plateNumber = registration.getVehicle().getPlateNumber();
        String expiryDateStr = registration.getExpiryDate().toString();

        String title;
        String body;

        if (daysRemaining <= 0) {
            title = "⚠️ Đăng kiểm xe đã hết hạn!";
            body = String.format("Đăng kiểm xe %s đã hết hạn vào ngày %s. Vui lòng gia hạn ngay!",
                    plateNumber, expiryDateStr);
        } else if (daysRemaining <= 3) {
            title = "🔴 Sắp hết hạn đăng kiểm!";
            body = String.format("Đăng kiểm xe %s sẽ hết hạn trong %d ngày (ngày %s). Hãy gia hạn sớm!",
                    plateNumber, daysRemaining, expiryDateStr);
        } else if (daysRemaining <= 7) {
            title = "🟡 Nhắc nhở đăng kiểm";
            body = String.format("Đăng kiểm xe %s sẽ hết hạn trong %d ngày (ngày %s).",
                    plateNumber, daysRemaining, expiryDateStr);
        } else {
            title = "📋 Thông báo đăng kiểm";
            body = String.format("Đăng kiểm xe %s sẽ hết hạn trong %d ngày (ngày %s).",
                    plateNumber, daysRemaining, expiryDateStr);
        }

        Map<String, String> data = new HashMap<>();
        data.put("type", "REGISTRATION_EXPIRY");
        data.put("vehicleId", registration.getVehicle().getId().toString());
        data.put("registrationId", registration.getId().toString());
        data.put("plateNumber", plateNumber);
        data.put("expiryDate", expiryDateStr);
        data.put("daysRemaining", String.valueOf(daysRemaining));

        // Gửi push notification
        sendPushNotificationInternal(user, title, body, data);

        // Lưu vào database
        saveNotificationToDb(user, "REGISTRATION_EXPIRY", title, body);

        log.info("Expiry notification sent to user {} for vehicle {} ({} days remaining)",
                user.getId(), plateNumber, daysRemaining);
    }

    /**
     * Gửi FCM push notification
     */
    private void sendPushNotificationInternal(User user, String title, String body, Map<String, String> data) {
        if (user.getFcmToken() == null || user.getFcmToken().isEmpty()) {
            log.warn("User {} has no FCM token, skipping push notification", user.getId());
            return;
        }

        try {
            Message.Builder messageBuilder = Message.builder()
                    .setToken(user.getFcmToken())
                    .setNotification(Notification.builder()
                            .setTitle(title)
                            .setBody(body)
                            .build());

            if (data != null && !data.isEmpty()) {
                messageBuilder.putAllData(data);
            }

            String response = FirebaseMessaging.getInstance().send(messageBuilder.build());
            log.info("FCM notification sent to user {}: {}", user.getId(), response);
        } catch (FirebaseMessagingException e) {
            log.error("Failed to send FCM notification to user {}: {}", user.getId(), e.getMessage());
        } catch (IllegalStateException e) {
            // Firebase not initialized (e.g., in tests or when config is missing)
            log.warn("Firebase not initialized, skipping FCM push for user {}", user.getId());
        }
    }

    /**
     * Lưu notification vào database
     */
    private void saveNotificationToDb(User user, String type, String title, String content) {
        vn.dktn.vts.entity.Notification notification = vn.dktn.vts.entity.Notification.builder()
                .user(user)
                .type(type)
                .title(title)
                .content(content)
                .build();

        notificationRepository.save(notification);
        log.info("Notification saved for user {}: type={}", user.getId(), type);
    }

    /**
     * Tạo cache key để tránh gửi thông báo trùng lặp
     */
    private String generateCacheKey(Long userId, Long vehicleId, int daysRemaining) {
        return userId + "_" + vehicleId + "_" + daysRemaining + "_" + LocalDate.now();
    }

    /**
     * Kiểm tra đã gửi thông báo trong ngày chưa
     */
    private boolean hasNotificationBeenSent(String cacheKey) {
        return sentNotificationCache.containsKey(cacheKey);
    }

    /**
     * Đánh dấu đã gửi thông báo
     */
    private void markNotificationSent(String cacheKey) {
        sentNotificationCache.put(cacheKey, LocalDateTime.now());
    }

    /**
     * Dọn dẹp cache entries cũ (từ ngày hôm trước)
     */
    private void cleanupOldCacheEntries() {
        LocalDate today = LocalDate.now();
        String todayStr = today.toString();

        sentNotificationCache.entrySet().removeIf(entry -> !entry.getKey().endsWith(todayStr));
        log.debug("Cache cleanup completed. Remaining entries: {}", sentNotificationCache.size());
    }

    /**
     * Lấy danh sách các mốc thông báo hợp lệ
     */
    public List<Integer> getValidNotifyDays() {
        return VALID_NOTIFY_DAYS;
    }

    /**
     * Validate notifyDays input
     */
    public boolean isValidNotifyDays(List<Integer> notifyDays) {
        if (notifyDays == null || notifyDays.isEmpty()) {
            return true; // Empty means disabled
        }

        for (Integer day : notifyDays) {
            if (!VALID_NOTIFY_DAYS.contains(day) && day != TEST_MODE_MINUTES) {
                return false;
            }
        }
        return true;
    }
}
