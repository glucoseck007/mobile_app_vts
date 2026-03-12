package vn.dktn.vts.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mockito.junit.jupiter.MockitoSettings;
import org.mockito.quality.Strictness;
import vn.dktn.vts.entity.*;
import vn.dktn.vts.enums.VehicleRegistrationPlanStatus;
import vn.dktn.vts.repository.NotificationRepository;

import java.time.LocalDate;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
class NotificationServiceTest {

    @Mock
    private NotificationRepository notificationRepository;

    @InjectMocks
    private NotificationService notificationService;

    private User testUser;
    private Vehicle testVehicle;
    private VehicleRegistrationPlan testPlan;
    private RegistrationCenter testCenter;

    @BeforeEach
    void setUp() {
        testUser = User.builder()
                .id(1L)
                .email("test@example.com")
                .fcmToken("test-fcm-token")
                .build();

        testVehicle = Vehicle.builder()
                .id(1L)
                .plateNumber("30A-12345")
                .user(testUser)
                .build();

        testCenter = RegistrationCenter.builder()
                .id(1L)
                .name("Trung tâm đăng kiểm Hà Nội")
                .address("123 Đường ABC")
                .build();

        testPlan = VehicleRegistrationPlan.builder()
                .id(1L)
                .vehicle(testVehicle)
                .user(testUser)
                .center(testCenter)
                .plannedDate(LocalDate.now().plusDays(7))
                .status(VehicleRegistrationPlanStatus.ACCEPTED)
                .build();
    }

    @Nested
    @DisplayName("Save Notification Tests")
    class SaveNotificationTests {

        @Test
        @DisplayName("Should save notification to database")
        void shouldSaveNotificationToDatabase() {
            when(notificationRepository.save(any(Notification.class)))
                    .thenAnswer(invocation -> invocation.getArgument(0));

            notificationService.saveNotification(testUser, "TEST_TYPE", "Test Title", "Test Content");

            verify(notificationRepository, times(1)).save(any(Notification.class));
        }
    }

    @Nested
    @DisplayName("Send Plan Notification Tests")
    class SendPlanNotificationTests {

        @Test
        @DisplayName("Should save notification when plan is accepted")
        void shouldSaveNotificationWhenPlanAccepted() {
            when(notificationRepository.save(any(Notification.class)))
                    .thenAnswer(invocation -> invocation.getArgument(0));

            // We can't easily mock static FirebaseMessaging, so we just verify notification
            // is saved
            notificationService.sendPlanAcceptedNotification(testPlan);

            verify(notificationRepository, times(1)).save(any(Notification.class));
        }

        @Test
        @DisplayName("Should save notification when plan is rejected")
        void shouldSaveNotificationWhenPlanRejected() {
            testPlan.setStatus(VehicleRegistrationPlanStatus.REJECTED);
            testPlan.setNote("Missing documents");

            when(notificationRepository.save(any(Notification.class)))
                    .thenAnswer(invocation -> invocation.getArgument(0));

            notificationService.sendPlanRejectedNotification(testPlan);

            verify(notificationRepository, times(1)).save(any(Notification.class));
        }

        @Test
        @DisplayName("Should not fail when user has no FCM token")
        void shouldNotFailWhenUserHasNoFcmToken() {
            testUser.setFcmToken(null);

            when(notificationRepository.save(any(Notification.class)))
                    .thenAnswer(invocation -> invocation.getArgument(0));

            // Should not throw exception
            notificationService.sendPlanAcceptedNotification(testPlan);

            // Notification should still be saved to DB
            verify(notificationRepository, times(1)).save(any(Notification.class));
        }
    }

    @Nested
    @DisplayName("Send Premium Notification Tests")
    class SendPremiumNotificationTests {

        @Test
        @DisplayName("Should save notification when premium is activated")
        void shouldSaveNotificationWhenPremiumActivated() {
            when(notificationRepository.save(any(Notification.class)))
                    .thenAnswer(invocation -> invocation.getArgument(0));

            notificationService.sendPremiumActivatedNotification(testUser, 1);

            verify(notificationRepository, times(1)).save(any(Notification.class));
        }

        @Test
        @DisplayName("Should not fail when user has empty FCM token")
        void shouldNotFailWhenUserHasEmptyFcmToken() {
            testUser.setFcmToken("");

            when(notificationRepository.save(any(Notification.class)))
                    .thenAnswer(invocation -> invocation.getArgument(0));

            // Should not throw exception
            notificationService.sendPremiumActivatedNotification(testUser, 1);

            // Notification should still be saved to DB
            verify(notificationRepository, times(1)).save(any(Notification.class));
        }
    }
}
