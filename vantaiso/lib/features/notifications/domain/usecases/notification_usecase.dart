import '../entities/notification_entities.dart';
import '../repositories/notification_repository.dart';

class NotificationUseCase {
  final NotificationRepository _repository;

  NotificationUseCase(this._repository);

  Future<void> scheduleVehicleInspectionReminder({
    required String vehicleId,
    required String plateNumber,
    required DateTime inspectionDueDate,
    String? registrationCenterName,
    String? registrationCenterAddress,
    String? registrationCenterPhone,
    required int daysBefore,
  }) async {
    print(
      '📅 Scheduling vehicle inspection for $plateNumber, daysBefore: $daysBefore',
    );

    final notification = VehicleInspectionNotification(
      vehicleId: vehicleId,
      plateNumber: plateNumber,
      inspectionDueDate: inspectionDueDate,
      registrationCenterName: registrationCenterName,
      registrationCenterAddress: registrationCenterAddress,
      registrationCenterPhone: registrationCenterPhone,
      daysBefore: daysBefore,
    );

    await _repository.scheduleVehicleInspectionNotification(
      notification: notification,
    );

    print('✅ Vehicle inspection notification scheduled for $plateNumber');
  }

  Future<void> scheduleInsuranceExpiryReminder({
    required String vehicleId,
    required String plateNumber,
    required DateTime insuranceExpiryDate,
    required int daysBefore,
  }) async {
    final notification = InsuranceExpiryNotification(
      vehicleId: vehicleId,
      plateNumber: plateNumber,
      insuranceExpiryDate: insuranceExpiryDate,
      daysBefore: daysBefore,
    );

    await _repository.scheduleInsuranceExpiryNotification(
      notification: notification,
    );
  }

  Future<void> scheduleLicenseExpiryReminder({
    required String licenseId,
    required String licenseNumber,
    required DateTime licenseExpiryDate,
    required int daysBefore,
  }) async {
    final notification = LicenseExpiryNotification(
      licenseId: licenseId,
      licenseNumber: licenseNumber,
      licenseExpiryDate: licenseExpiryDate,
      daysBefore: daysBefore,
    );

    await _repository.scheduleLicenseExpiryNotification(
      notification: notification,
    );
  }

  Future<void> scheduleAllUserNotifications({
    required List<Map<String, dynamic>> vehicles,
    required Map<String, dynamic>? driverLicense,
  }) async {
    print('🎯 NotificationUseCase.scheduleAllUserNotifications called');
    print('   Vehicles: ${vehicles.length}');

    // Cancel existing notifications first
    print('🗑️  Cancelling existing notifications from usecase...');
    await _repository.cancelAllNotifications();

    // Get user preferences
    final preferences = await _repository.getNotificationPreferences();
    print('📝 User preferences loaded:');
    print(
      '   enableVehicleInspection: ${preferences['enableVehicleInspection']}',
    );
    print('   vehicleInspectionDays: ${preferences['vehicleInspectionDays']}');

    // Schedule vehicle-related notifications
    int scheduledCount = 0;
    for (final vehicle in vehicles) {
      try {
        final vehicleId = vehicle['id']?.toString();
        final plateNumber = vehicle['plateNumber'] as String?;

        print('🚗 Processing vehicle: $plateNumber (ID: $vehicleId)');

        // Skip if required fields are missing
        if (vehicleId == null || plateNumber == null || plateNumber.isEmpty) {
          print(
            '   ⏭️  Skipping vehicle ${vehicle['id']} - missing required fields',
          );
          continue;
        }

        // Vehicle inspection notifications
        if (preferences['enableVehicleInspection'] == true) {
          final registrationExpiryDateStr =
              vehicle['registrationExpiryDate'] as String?;

          print('   Registration expiry date: $registrationExpiryDateStr');

          final daysList = List<int>.from(
            preferences['vehicleInspectionDays'] ?? [7, 14],
          );

          print('   Scheduling for days: $daysList');

          if (registrationExpiryDateStr != null &&
              registrationExpiryDateStr.isNotEmpty) {
            final inspectionExpiryDate = DateTime.parse(
              registrationExpiryDateStr,
            );

            for (final days in daysList) {
              print('   📅 Scheduling notification for $days days before...');
              await scheduleVehicleInspectionReminder(
                vehicleId: vehicleId,
                plateNumber: plateNumber,
                inspectionDueDate: inspectionExpiryDate,
                registrationCenterName:
                    vehicle['centerName']
                        as String?, // Use centerName instead of registrationCenter
                daysBefore: days,
              );
              scheduledCount++;
              print('   ✅ Scheduled ($scheduledCount total so far)');
            }
          } else {
            print(
              '   ⚠️  No registration expiry date - skipping vehicle inspection notification',
            );
          }
        }

        // Insurance expiry notifications
        if (preferences['enableInsuranceExpiry'] == true) {
          final insuranceExpiryDateStr =
              vehicle['insuranceExpiryDate'] as String?;

          if (insuranceExpiryDateStr != null &&
              insuranceExpiryDateStr.isNotEmpty) {
            final insuranceExpiryDate = DateTime.parse(insuranceExpiryDateStr);
            final daysList = List<int>.from(
              preferences['insuranceDays'] ?? [7, 14],
            );

            for (final days in daysList) {
              await scheduleInsuranceExpiryReminder(
                vehicleId: vehicleId,
                plateNumber: plateNumber,
                insuranceExpiryDate: insuranceExpiryDate,
                daysBefore: days,
              );
            }
          }
        }
      } catch (e) {
        print(
          'Error scheduling notifications for vehicle ${vehicle['id']}: $e',
        );
        // Continue with next vehicle
      }
    }

    // Schedule license expiry notifications
    if (driverLicense != null && preferences['enableLicenseExpiry'] == true) {
      try {
        final licenseId = driverLicense['id']?.toString();
        final licenseNumber = driverLicense['licenseNumber'] as String?;
        final expiryDateStr = driverLicense['expiryDate'] as String?;

        // Skip if required fields are missing
        if (licenseId == null ||
            licenseNumber == null ||
            licenseNumber.isEmpty ||
            expiryDateStr == null ||
            expiryDateStr.isEmpty) {
          print('Skipping license - missing required fields');
        } else {
          final licenseExpiryDate = DateTime.parse(expiryDateStr);
          final daysList = List<int>.from(
            preferences['licenseDays'] ?? [30, 60],
          );

          for (final days in daysList) {
            await scheduleLicenseExpiryReminder(
              licenseId: licenseId,
              licenseNumber: licenseNumber,
              licenseExpiryDate: licenseExpiryDate,
              daysBefore: days,
            );
            scheduledCount++;
          }
        }
      } catch (e) {
        print('Error scheduling license notifications: $e');
      }
    }

    print('✅ scheduleAllUserNotifications completed!');
    print('   Total notifications scheduled: $scheduledCount');

    // Verify all scheduled notifications
    final allScheduled = await _repository.getScheduledNotifications();
    print('📊 Verification:');
    print('   Stored in database: ${allScheduled.length}');

    // Group by type
    final byType = <NotificationType, int>{};
    for (final notif in allScheduled) {
      byType[notif.type] = (byType[notif.type] ?? 0) + 1;
    }

    if (byType.isNotEmpty) {
      print('   Breakdown:');
      byType.forEach((type, count) {
        print('     - ${type.toString().split('.').last}: $count');
      });
    }
  }

  Future<List<NotificationData>> getScheduledNotifications() async {
    return await _repository.getScheduledNotifications();
  }

  Future<void> cancelNotification(String notificationId) async {
    await _repository.cancelNotification(notificationId);
  }

  Future<void> updateNotificationPreferences({
    required bool enableVehicleInspection,
    required bool enableInsuranceExpiry,
    required bool enableLicenseExpiry,
    required List<int> vehicleInspectionDays,
    required List<int> insuranceDays,
    required List<int> licenseDays,
  }) async {
    await _repository.updateNotificationPreferences(
      enableVehicleInspection: enableVehicleInspection,
      enableInsuranceExpiry: enableInsuranceExpiry,
      enableLicenseExpiry: enableLicenseExpiry,
      vehicleInspectionDays: vehicleInspectionDays,
      insuranceDays: insuranceDays,
      licenseDays: licenseDays,
    );
  }

  Future<Map<String, dynamic>> getNotificationPreferences() async {
    return await _repository.getNotificationPreferences();
  }
}
