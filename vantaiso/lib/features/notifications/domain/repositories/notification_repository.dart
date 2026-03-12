import '../entities/notification_entities.dart';

abstract class NotificationRepository {
  Future<void> scheduleNotification(NotificationData notification);
  Future<void> cancelNotification(String notificationId);
  Future<void> cancelAllNotifications();
  Future<List<NotificationData>> getScheduledNotifications();
  Future<void> markNotificationAsSent(String notificationId);

  // Specific notification scheduling methods
  Future<void> scheduleVehicleInspectionNotification({
    required VehicleInspectionNotification notification,
  });

  Future<void> scheduleInsuranceExpiryNotification({
    required InsuranceExpiryNotification notification,
  });

  Future<void> scheduleLicenseExpiryNotification({
    required LicenseExpiryNotification notification,
  });

  // Notification preferences
  Future<void> updateNotificationPreferences({
    required bool enableVehicleInspection,
    required bool enableInsuranceExpiry,
    required bool enableLicenseExpiry,
    required List<int> vehicleInspectionDays,
    required List<int> insuranceDays,
    required List<int> licenseDays,
  });

  Future<Map<String, dynamic>> getNotificationPreferences();
}
