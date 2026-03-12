import '../../domain/entities/notification_entities.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/services/notification_templates.dart';
import '../services/notification_service.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationService _notificationService;

  NotificationRepositoryImpl(this._notificationService);

  @override
  Future<void> scheduleNotification(NotificationData notification) async {
    await _notificationService.scheduleNotification(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      scheduledDate: notification.scheduledDate,
      payload: notification.payload,
    );
  }

  @override
  Future<void> cancelNotification(String notificationId) async {
    await _notificationService.cancelNotification(notificationId);
  }

  @override
  Future<void> cancelAllNotifications() async {
    await _notificationService.cancelAllNotifications();
  }

  @override
  Future<List<NotificationData>> getScheduledNotifications() async {
    final storedNotifications = await _notificationService
        .getScheduledNotifications();

    return storedNotifications.map((stored) {
      return NotificationData(
        id: stored['id'],
        type: _parseNotificationType(stored['payload']['type']),
        title: stored['title'],
        body: stored['body'],
        scheduledDate: DateTime.parse(stored['scheduledDate']),
        status: NotificationStatus.scheduled,
        payload: Map<String, dynamic>.from(stored['payload'] ?? {}),
        createdAt: DateTime.parse(stored['createdAt']),
      );
    }).toList();
  }

  @override
  Future<void> markNotificationAsSent(String notificationId) async {
    // This is handled automatically when the notification is sent
    await _notificationService.cancelNotification(notificationId);
  }

  @override
  Future<void> scheduleVehicleInspectionNotification({
    required VehicleInspectionNotification notification,
  }) async {
    final notificationData =
        NotificationTemplates.createVehicleInspectionNotification(
          notification: notification,
        );

    // Only schedule if notification data was created (not skipped in test mode)
    if (notificationData != null) {
      await scheduleNotification(notificationData);
    } else {
      print('   ℹ️  Notification skipped for ${notification.plateNumber}');
    }
  }

  @override
  Future<void> scheduleInsuranceExpiryNotification({
    required InsuranceExpiryNotification notification,
  }) async {
    final notificationData =
        NotificationTemplates.createInsuranceExpiryNotification(
          notification: notification,
        );

    await scheduleNotification(notificationData);
  }

  @override
  Future<void> scheduleLicenseExpiryNotification({
    required LicenseExpiryNotification notification,
  }) async {
    final notificationData =
        NotificationTemplates.createLicenseExpiryNotification(
          notification: notification,
        );

    await scheduleNotification(notificationData);
  }

  @override
  Future<void> updateNotificationPreferences({
    required bool enableVehicleInspection,
    required bool enableInsuranceExpiry,
    required bool enableLicenseExpiry,
    required List<int> vehicleInspectionDays,
    required List<int> insuranceDays,
    required List<int> licenseDays,
  }) async {
    await _notificationService.saveNotificationPreferences(
      enableVehicleInspection: enableVehicleInspection,
      enableInsuranceExpiry: enableInsuranceExpiry,
      enableLicenseExpiry: enableLicenseExpiry,
      vehicleInspectionDays: vehicleInspectionDays,
      insuranceDays: insuranceDays,
      licenseDays: licenseDays,
    );
  }

  @override
  Future<Map<String, dynamic>> getNotificationPreferences() async {
    return await _notificationService.getNotificationPreferences();
  }

  NotificationType _parseNotificationType(String? type) {
    switch (type) {
      case 'vehicle_inspection':
        return NotificationType.vehicleInspection;
      case 'insurance_expiry':
        return NotificationType.insuranceExpiry;
      case 'license_expiry':
        return NotificationType.licenseExpiry;
      default:
        return NotificationType.vehicleInspection;
    }
  }
}
