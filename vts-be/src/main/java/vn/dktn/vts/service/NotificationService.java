package vn.dktn.vts.service;

import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.Notification;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.VehicleRegistrationPlan;
import vn.dktn.vts.repository.NotificationRepository;

import java.util.HashMap;
import java.util.Map;

@Slf4j
@Service
public class NotificationService {

    @Autowired
    private NotificationRepository notificationRepository;

    /**
     * Send FCM push notification to user's device
     */
    public void sendPushNotification(User user, String title, String body, Map<String, String> data) {
        log.error(">>> NOTIFICATION: sendPushNotification called for user={}, title={}", user.getId(), title);
        if (user.getFcmToken() == null || user.getFcmToken().isEmpty()) {
            log.error(">>> NOTIFICATION: User {} has NO FCM token, SKIPPING push notification", user.getId());
            return;
        }
        log.error(">>> NOTIFICATION: User {} has FCM token, proceeding with push", user.getId());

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
     * Send notification when plan is accepted
     */
    @Transactional
    public void sendPlanAcceptedNotification(VehicleRegistrationPlan plan) {
        log.error(">>> NOTIFICATION: sendPlanAcceptedNotification called for planId={}", plan.getId());
        User user = plan.getUser();
        log.error(">>> NOTIFICATION: User={}, FCM Token={}", user.getId(),
                user.getFcmToken() != null
                        ? user.getFcmToken().substring(0, Math.min(20, user.getFcmToken().length())) + "..."
                        : "NULL");
        String vehiclePlate = plan.getVehicle().getPlateNumber();
        String centerName = plan.getCenter() != null ? plan.getCenter().getName() : "Trung tâm đăng kiểm";

        String title = "Kế hoạch đăng kiểm được chấp nhận";
        String body = String.format("Xe %s đã được chấp nhận đăng kiểm tại %s vào ngày %s",
                vehiclePlate, centerName, plan.getPlannedDate());

        Map<String, String> data = new HashMap<>();
        data.put("type", "PLAN_ACCEPTED");
        data.put("planId", plan.getId().toString());
        data.put("vehicleId", plan.getVehicle().getId().toString());

        // Save notification to database
        saveNotification(user, "PLAN_ACCEPTED", title, body);

        // Send push notification
        sendPushNotification(user, title, body, data);
    }

    /**
     * Send notification when plan is rejected
     */
    @Transactional
    public void sendPlanRejectedNotification(VehicleRegistrationPlan plan) {
        log.error(">>> NOTIFICATION: sendPlanRejectedNotification called for planId={}", plan.getId());
        User user = plan.getUser();
        log.error(">>> NOTIFICATION: User={}, FCM Token={}", user.getId(),
                user.getFcmToken() != null
                        ? user.getFcmToken().substring(0, Math.min(20, user.getFcmToken().length())) + "..."
                        : "NULL");
        String vehiclePlate = plan.getVehicle().getPlateNumber();

        String title = "Kế hoạch đăng kiểm bị từ chối";
        String body = String.format("Xe %s bị từ chối đăng kiểm. Lý do: %s",
                vehiclePlate, plan.getNote() != null ? plan.getNote() : "Không rõ");

        Map<String, String> data = new HashMap<>();
        data.put("type", "PLAN_REJECTED");
        data.put("planId", plan.getId().toString());
        data.put("vehicleId", plan.getVehicle().getId().toString());

        // Save notification to database
        saveNotification(user, "PLAN_REJECTED", title, body);

        // Send push notification
        sendPushNotification(user, title, body, data);
    }

    /**
     * Send notification when premium subscription is activated
     */
    @Transactional
    public void sendPremiumActivatedNotification(User user, int durationMonths) {
        String title = "Nâng cấp Premium thành công!";
        String body = String.format("Tài khoản của bạn đã được nâng cấp Premium %d tháng. Tận hưởng đầy đủ tính năng!",
                durationMonths);

        Map<String, String> data = new HashMap<>();
        data.put("type", "PREMIUM_ACTIVATED");
        data.put("durationMonths", String.valueOf(durationMonths));

        // Save notification to database
        saveNotification(user, "PREMIUM_ACTIVATED", title, body);

        // Send push notification
        sendPushNotification(user, title, body, data);
    }

    /**
     * Save notification to database
     */
    public void saveNotification(User user, String type, String title, String content) {
        vn.dktn.vts.entity.Notification notification = vn.dktn.vts.entity.Notification.builder()
                .user(user)
                .type(type)
                .title(title)
                .content(content)
                .build();

        notificationRepository.save(notification);
        log.info("Notification saved for user {}: type={}", user.getId(), type);
    }
}
