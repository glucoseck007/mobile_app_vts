import 'package:timezone/timezone.dart' as tz;
import 'package:vantaiso/core/utils/app_logger.dart';
import 'notification_service.dart';

/// Smart notification scheduler that schedules reminders at optimal times
/// (8 AM, 3 PM, 8 PM) for better user engagement
class SmartNotificationScheduler {
  static final SmartNotificationScheduler _instance =
      SmartNotificationScheduler._internal();
  factory SmartNotificationScheduler() => _instance;
  SmartNotificationScheduler._internal();

  final NotificationService _notificationService = NotificationService();

  /// Time slots for notifications (in 24-hour format)
  static const List<int> timeSlots = [8, 15, 20]; // 8 AM, 3 PM, 8 PM

  /// Schedule smart reminders for vehicle inspection or insurance
  ///
  /// [expiryDate] - The expiry date of inspection/insurance
  /// [notifyDays] - List of days before expiry to notify (e.g., [7, 14])
  /// [vehicleId] - Unique identifier for the vehicle
  /// [plateNumber] - Vehicle plate number for display
  /// [type] - 'inspection' or 'insurance'
  /// [centerName] - Registration center name (optional)
  Future<void> scheduleVehicleReminders({
    required DateTime expiryDate,
    required List<int> notifyDays,
    required int vehicleId,
    required String plateNumber,
    required String type,
    String? centerName,
  }) async {
    AppLogger.d(
      'Scheduling smart reminders for $plateNumber ($type)\n'
      '  Expiry: ${expiryDate.toString().substring(0, 10)}\n'
      '  Notify days: $notifyDays\n'
      '  Time slots: ${timeSlots.join(", ")} hours',
    );

    await _notificationService.initialize();

    int scheduledCount = 0;

    // For each notify day preference (e.g., 7 days, 14 days)
    for (final daysBeforeExpiry in notifyDays) {
      // Calculate the notification date
      final notificationDate = expiryDate.subtract(
        Duration(days: daysBeforeExpiry),
      );

      // Skip if notification date is in the past
      if (notificationDate.isBefore(DateTime.now())) {
        AppLogger.d('Skipped $daysBeforeExpiry days (in the past)');
        continue;
      }

      // Schedule notifications for each time slot on that day
      for (final hour in timeSlots) {
        final scheduledDateTime = tz.TZDateTime(
          tz.local,
          notificationDate.year,
          notificationDate.month,
          notificationDate.day,
          hour,
          0,
          0,
        );

        // Skip if this specific time is in the past
        if (scheduledDateTime.isBefore(tz.TZDateTime.now(tz.local))) {
          continue;
        }

        // Generate unique notification ID
        final notificationId = _generateNotificationId(
          vehicleId,
          type,
          daysBeforeExpiry,
          hour,
        );

        // Create notification title and body
        final title = type == 'inspection'
            ? '🔔 Nhắc nhở đăng kiểm xe'
            : '🔔 Nhắc nhở bảo hiểm xe';

        final body = _generateNotificationBody(
          type: type,
          plateNumber: plateNumber,
          daysRemaining: daysBeforeExpiry,
          expiryDate: expiryDate,
          centerName: centerName,
        );

        // Schedule the notification
        await _notificationService.scheduleNotification(
          id: notificationId,
          title: title,
          body: body,
          scheduledDate: scheduledDateTime.toLocal(),
          payload: {
            'type': 'vehicle_$type',
            'vehicleId': vehicleId.toString(),
            'plateNumber': plateNumber,
            'daysBeforeExpiry': daysBeforeExpiry,
            'hour': hour,
            'expiryDate': expiryDate.toIso8601String(),
          },
        );

        scheduledCount++;
      }
    }

    AppLogger.d('Scheduled $scheduledCount smart reminders for $plateNumber');
  }

  /// Schedule smart reminders for driver license
  Future<void> scheduleDriverLicenseReminders({
    required DateTime expiryDate,
    required List<int> notifyDays,
    required int licenseId,
    required String licenseNumber,
  }) async {
    AppLogger.d(
      'Scheduling smart reminders for license $licenseNumber\n'
      '  Expiry: ${expiryDate.toString().substring(0, 10)}\n'
      '  Notify days: $notifyDays',
    );

    await _notificationService.initialize();

    int scheduledCount = 0;

    for (final daysBeforeExpiry in notifyDays) {
      final notificationDate = expiryDate.subtract(
        Duration(days: daysBeforeExpiry),
      );

      if (notificationDate.isBefore(DateTime.now())) {
        AppLogger.d('Skipped $daysBeforeExpiry days (in the past)');
        continue;
      }

      for (final hour in timeSlots) {
        final scheduledDateTime = tz.TZDateTime(
          tz.local,
          notificationDate.year,
          notificationDate.month,
          notificationDate.day,
          hour,
          0,
          0,
        );

        if (scheduledDateTime.isBefore(tz.TZDateTime.now(tz.local))) {
          continue;
        }

        final notificationId = _generateNotificationId(
          licenseId,
          'license',
          daysBeforeExpiry,
          hour,
        );

        const title = '🔔 Nhắc nhở giấy phép lái xe';
        final body = _generateLicenseNotificationBody(
          licenseNumber: licenseNumber,
          daysRemaining: daysBeforeExpiry,
          expiryDate: expiryDate,
        );

        await _notificationService.scheduleNotification(
          id: notificationId,
          title: title,
          body: body,
          scheduledDate: scheduledDateTime.toLocal(),
          payload: {
            'type': 'driver_license',
            'licenseId': licenseId.toString(),
            'licenseNumber': licenseNumber,
            'daysBeforeExpiry': daysBeforeExpiry,
            'hour': hour,
            'expiryDate': expiryDate.toIso8601String(),
          },
        );

        scheduledCount++;
      }
    }

    AppLogger.d('Scheduled $scheduledCount smart reminders for license');
  }

  /// Generate unique notification ID based on parameters
  String _generateNotificationId(
    int entityId,
    String type,
    int daysBeforeExpiry,
    int hour,
  ) {
    return 'smart_${type}_${entityId}_${daysBeforeExpiry}d_${hour}h';
  }

  /// Generate notification body for vehicle reminders
  String _generateNotificationBody({
    required String type,
    required String plateNumber,
    required int daysRemaining,
    required DateTime expiryDate,
    String? centerName,
  }) {
    final formattedDate =
        '${expiryDate.day.toString().padLeft(2, '0')}/${expiryDate.month.toString().padLeft(2, '0')}/${expiryDate.year}';

    if (type == 'inspection') {
      String message =
          'Xe $plateNumber sẽ hết hạn đăng kiểm vào ngày $formattedDate (còn $daysRemaining ngày).';

      if (centerName != null && centerName.isNotEmpty) {
        message += ' Đề nghị đưa xe đến $centerName để thực hiện kiểm định.';
      } else {
        message +=
            ' Đề nghị đưa xe đến trung tâm đăng kiểm gần nhất để thực hiện kiểm định.';
      }

      return message;
    } else {
      // insurance
      return 'Bảo hiểm xe $plateNumber sẽ hết hạn vào ngày $formattedDate (còn $daysRemaining ngày). '
          'Vui lòng gia hạn bảo hiểm để đảm bảo quyền lợi.';
    }
  }

  /// Generate notification body for driver license reminders
  String _generateLicenseNotificationBody({
    required String licenseNumber,
    required int daysRemaining,
    required DateTime expiryDate,
  }) {
    final formattedDate =
        '${expiryDate.day.toString().padLeft(2, '0')}/${expiryDate.month.toString().padLeft(2, '0')}/${expiryDate.year}';

    return 'Giấy phép lái xe số $licenseNumber sẽ hết hạn vào ngày $formattedDate (còn $daysRemaining ngày). '
        'Vui lòng liên hệ cơ quan có thẩm quyền để gia hạn.';
  }

  /// Cancel all smart reminders for a specific vehicle.
  ///
  /// [notifyDays] should match the days that were used when scheduling.
  /// Defaults to common values if not provided, but passing the exact list
  /// is strongly recommended to avoid leaving orphaned notifications.
  Future<void> cancelVehicleReminders({
    required int vehicleId,
    required String type,
    List<int> notifyDays = const [7, 14, 30, 60, 90],
  }) async {
    AppLogger.d('Canceling smart reminders for vehicle $vehicleId ($type)');

    for (final days in notifyDays) {
      for (final hour in timeSlots) {
        final notificationId = _generateNotificationId(
          vehicleId,
          type,
          days,
          hour,
        );
        await _notificationService.cancelNotification(notificationId);
      }
    }

    AppLogger.d('Canceled smart reminders for vehicle');
  }

  /// Cancel all smart reminders for a driver license.
  ///
  /// [notifyDays] should match the days that were used when scheduling.
  /// Defaults to common values if not provided, but passing the exact list
  /// is strongly recommended to avoid leaving orphaned notifications.
  Future<void> cancelLicenseReminders({
    required int licenseId,
    List<int> notifyDays = const [7, 14, 30, 60, 90],
  }) async {
    AppLogger.d('Canceling smart reminders for license $licenseId');

    for (final days in notifyDays) {
      for (final hour in timeSlots) {
        final notificationId = _generateNotificationId(
          licenseId,
          'license',
          days,
          hour,
        );
        await _notificationService.cancelNotification(notificationId);
      }
    }

    AppLogger.d('Canceled smart reminders for license');
  }
}
