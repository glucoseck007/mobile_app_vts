package vn.dktn.vts.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.Vehicle;
import vn.dktn.vts.entity.VehicleRegistration;
import vn.dktn.vts.repository.NotificationRepository;
import vn.dktn.vts.repository.VehicleRegistrationRepository;

import java.time.LocalDate;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class RegistrationExpiryNotificationServiceTest {

    @Mock
    private VehicleRegistrationRepository vehicleRegistrationRepository;

    @Mock
    private NotificationRepository notificationRepository;

    @InjectMocks
    private RegistrationExpiryNotificationService service;

    private User testUser;
    private Vehicle testVehicle;
    private VehicleRegistration testRegistration;

    @BeforeEach
    void setUp() {
        testUser = new User();
        testUser.setId(1L);
        testUser.setEmail("test@example.com");
        testUser.setFcmToken("test_fcm_token");

        testVehicle = new Vehicle();
        testVehicle.setId(1L);
        testVehicle.setPlateNumber("30A-12345");
        testVehicle.setUser(testUser);

        testRegistration = new VehicleRegistration();
        testRegistration.setId(1L);
        testRegistration.setVehicle(testVehicle);
        testRegistration.setExpiryDate(LocalDate.now().plusDays(7));
        testRegistration.setNotifyDays("3,7,14");
    }

    @Test
    void testGetValidNotifyDays() {
        List<Integer> validDays = service.getValidNotifyDays();

        assertNotNull(validDays);
        assertTrue(validDays.contains(0));
        assertTrue(validDays.contains(3));
        assertTrue(validDays.contains(7));
        assertTrue(validDays.contains(14));
        assertEquals(4, validDays.size());
    }

    @Test
    void testIsValidNotifyDays_validInput() {
        assertTrue(service.isValidNotifyDays(Arrays.asList(3, 7, 14)));
        assertTrue(service.isValidNotifyDays(Arrays.asList(3)));
        assertTrue(service.isValidNotifyDays(Arrays.asList(0)));
        assertTrue(service.isValidNotifyDays(Collections.emptyList()));
        assertTrue(service.isValidNotifyDays(null));
    }

    @Test
    void testIsValidNotifyDays_invalidInput() {
        assertFalse(service.isValidNotifyDays(Arrays.asList(1, 2)));
        assertFalse(service.isValidNotifyDays(Arrays.asList(5)));
        assertFalse(service.isValidNotifyDays(Arrays.asList(30)));
        assertFalse(service.isValidNotifyDays(Arrays.asList(3, 5, 7)));
    }

    @Test
    void testProcessExpiryNotifications_noRegistrations() {
        when(vehicleRegistrationRepository.findAll()).thenReturn(Collections.emptyList());

        service.processExpiryNotifications();

        verify(vehicleRegistrationRepository, times(1)).findAll();
        verify(notificationRepository, never()).save(any());
    }

    @Test
    void testProcessExpiryNotifications_registrationWithNoNotifyDays() {
        testRegistration.setNotifyDays(null);
        when(vehicleRegistrationRepository.findAll()).thenReturn(Collections.singletonList(testRegistration));

        service.processExpiryNotifications();

        verify(vehicleRegistrationRepository, times(1)).findAll();
        verify(notificationRepository, never()).save(any());
    }

    @Test
    void testProcessExpiryNotifications_registrationWithDisabledNotify() {
        testRegistration.setNotifyDays("0");
        when(vehicleRegistrationRepository.findAll()).thenReturn(Collections.singletonList(testRegistration));

        service.processExpiryNotifications();

        verify(vehicleRegistrationRepository, times(1)).findAll();
        verify(notificationRepository, never()).save(any());
    }

    @Test
    void testProcessExpiryNotifications_registrationExpiringSoon() {
        // Registration expires in exactly 7 days, which matches notifyDays config
        testRegistration.setExpiryDate(LocalDate.now().plusDays(7));
        testRegistration.setNotifyDays("3,7,14");
        when(vehicleRegistrationRepository.findAll()).thenReturn(Collections.singletonList(testRegistration));

        service.processExpiryNotifications();

        verify(vehicleRegistrationRepository, times(1)).findAll();
        // Notification should be saved because 7 days matches the config
        verify(notificationRepository, times(1)).save(any());
    }

    @Test
    void testProcessExpiryNotifications_registrationNotInNotifyRange() {
        // Registration expires in 10 days, which doesn't match any notifyDays
        testRegistration.setExpiryDate(LocalDate.now().plusDays(10));
        testRegistration.setNotifyDays("3,7,14");
        when(vehicleRegistrationRepository.findAll()).thenReturn(Collections.singletonList(testRegistration));

        service.processExpiryNotifications();

        verify(vehicleRegistrationRepository, times(1)).findAll();
        verify(notificationRepository, never()).save(any());
    }

    @Test
    void testProcessExpiryNotifications_userWithNoFcmToken() {
        testUser.setFcmToken(null);
        testRegistration.setExpiryDate(LocalDate.now().plusDays(7));
        when(vehicleRegistrationRepository.findAll()).thenReturn(Collections.singletonList(testRegistration));

        service.processExpiryNotifications();

        verify(vehicleRegistrationRepository, times(1)).findAll();
        verify(notificationRepository, never()).save(any());
    }

    @Test
    void testScheduleTestNotification() {
        // Should not throw any exceptions
        assertDoesNotThrow(() -> service.scheduleTestNotification(1L, 1L));
    }

    @Test
    void testSendTestNotificationNow_noRegistration() {
        when(vehicleRegistrationRepository.findByVehicleId(1L)).thenReturn(Collections.emptyList());

        service.sendTestNotificationNow(1L, 1L);

        verify(vehicleRegistrationRepository, times(1)).findByVehicleId(1L);
        verify(notificationRepository, never()).save(any());
    }

    @Test
    void testSendTestNotificationNow_userMismatch() {
        testUser.setId(2L); // Different user ID
        when(vehicleRegistrationRepository.findByVehicleId(1L)).thenReturn(Collections.singletonList(testRegistration));

        service.sendTestNotificationNow(1L, 1L);

        verify(vehicleRegistrationRepository, times(1)).findByVehicleId(1L);
        verify(notificationRepository, never()).save(any());
    }

    @Test
    void testSendTestNotificationNow_success() {
        when(vehicleRegistrationRepository.findByVehicleId(1L)).thenReturn(Collections.singletonList(testRegistration));

        service.sendTestNotificationNow(1L, 1L);

        verify(vehicleRegistrationRepository, times(1)).findByVehicleId(1L);
        // Should save notification even though FCM might fail (Firebase not initialized in tests)
        verify(notificationRepository, times(1)).save(any());
    }
}
