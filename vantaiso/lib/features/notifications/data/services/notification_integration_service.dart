import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../vehicles/presentation/providers/vehicles_provider.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../domain/usecases/notification_usecase.dart';
import '../../data/services/notification_service.dart';
import '../../data/repositories/notification_repository_impl.dart';

class NotificationIntegrationService {
  static final NotificationIntegrationService _instance =
      NotificationIntegrationService._internal();
  factory NotificationIntegrationService() => _instance;
  NotificationIntegrationService._internal();

  late NotificationUseCase _notificationUseCase;
  bool _isInitialized = false;
  DateTime? _lastScheduleTime;

  Future<void> initialize() async {
    if (_isInitialized) return;

    final notificationService = NotificationService();
    final repository = NotificationRepositoryImpl(notificationService);
    _notificationUseCase = NotificationUseCase(repository);

    await notificationService.initialize();
    _isInitialized = true;

    // Check if we need to restore notifications
    await _checkAndRestoreNotifications();
  }

  /// Kiểm tra và restore notifications nếu cần
  Future<void> _checkAndRestoreNotifications() async {
    try {
      print('🔍 Checking if notifications need restoration...');

      final notificationService = NotificationService();
      final storedNotifications = await notificationService
          .getScheduledNotifications();
      final pendingNotifications = await notificationService
          .getPendingNotificationCount();

      print('   Stored in database: ${storedNotifications.length}');
      print('   Pending in system: $pendingNotifications');

      // Nếu có stored notifications nhưng không có pending, cần restore
      if (storedNotifications.isNotEmpty && pendingNotifications == 0) {
        print('⚠️  Notifications lost! Need to restore.');
        // Sẽ được restore khi scheduleAllUserNotifications được gọi
      } else if (storedNotifications.isEmpty) {
        print('ℹ️  No notifications stored yet');
      } else {
        print('✅ Notifications are intact');
      }
    } catch (e) {
      print('⚠️  Could not check notification status: $e');
    }
  }

  /// Schedule notifications for all user data (vehicles and license)
  Future<void> scheduleAllUserNotifications(WidgetRef ref) async {
    if (!_isInitialized) await initialize();

    try {
      print('📋 scheduleAllUserNotifications: Starting...');

      // Get current vehicles data
      final vehiclesState = ref.read(vehiclesControllerProvider);
      final profileState = ref.read(profileControllerProvider);

      print('   Vehicles count: ${vehiclesState.vehicles.length}');

      // Convert vehicles to the format expected by usecase
      // For each vehicle, we need to load its registration data to get centerName
      final vehiclesData = <Map<String, dynamic>>[];

      for (final vehicle in vehiclesState.vehicles) {
        String? centerName;

        // Try to load vehicle registration to get centerName
        if (vehicle.registrationId != null) {
          try {
            final controller = ref.read(vehiclesControllerProvider.notifier);
            final registration = await controller.getVehicleRegistrationUsecase
                .execute(vehicle.id);
            centerName = registration?.centerName;
            print(
              '   📝 Vehicle ${vehicle.plateNumber}: centerName = ${centerName ?? "null"}',
            );
          } catch (e) {
            print(
              '   ⚠️ Could not load registration for vehicle ${vehicle.plateNumber}: $e',
            );
          }
        }

        vehiclesData.add({
          'id': vehicle.id,
          'plateNumber': vehicle.plateNumber,
          'registrationExpiryDate': vehicle.registrationExpiryDate
              ?.toIso8601String(),
          'insuranceExpiryDate': vehicle.insuranceExpiryDate?.toIso8601String(),
          'registrationCenter': vehicle.registrationCenter,
          'centerName': centerName, // Add centerName here
          'registrationNotifyDays': vehicle.registrationNotifyDays,
          'insuranceNotifyDays': vehicle.insuranceNotifyDays,
        });
      }

      print('   Vehicles data prepared: ${vehiclesData.length}');

      // Convert driver license data (use first/latest license if available)
      Map<String, dynamic>? licenseData;
      if (profileState.profile?.driverLicenses.isNotEmpty == true) {
        final license = profileState.profile!.driverLicenses.first;
        licenseData = {
          'id': license.id,
          'licenseNumber': license.licenseNumber,
          'expiryDate': license.expiryDate.toIso8601String(),
          'notifyDays': license.notifyDays,
        };
        print('   Driver license data prepared');
      }

      // Schedule all notifications
      print('   Calling scheduleAllUserNotifications usecase...');
      await _notificationUseCase.scheduleAllUserNotifications(
        vehicles: vehiclesData,
        driverLicense: licenseData,
      );

      _lastScheduleTime = DateTime.now();
      print('✅ scheduleAllUserNotifications completed');
      print('   Last scheduled at: ${_lastScheduleTime!.toString()}');
    } catch (e) {
      print('❌ Error scheduling notifications: $e');
      print('   Stack trace: ${StackTrace.current}');
      rethrow;
    }
  }

  /// Schedule notifications when a new vehicle is added
  Future<void> onVehicleAdded({
    required int vehicleId,
    required String plateNumber,
    required DateTime registrationExpiryDate,
    required DateTime insuranceExpiryDate,
    required String registrationCenter,
    required int registrationNotifyDays,
    required int insuranceNotifyDays,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      // Get notification preferences
      final preferences = await _notificationUseCase
          .getNotificationPreferences();

      // Schedule vehicle inspection notifications if enabled
      if (preferences['enableVehicleInspection'] == true) {
        final inspectionDays = List<int>.from(
          preferences['vehicleInspectionDays'] ?? [registrationNotifyDays],
        );

        for (final days in inspectionDays) {
          await _notificationUseCase.scheduleVehicleInspectionReminder(
            vehicleId: vehicleId.toString(),
            plateNumber: plateNumber,
            inspectionDueDate: registrationExpiryDate,
            registrationCenterName: registrationCenter,
            daysBefore: days,
          );
        }
      }

      // Schedule insurance expiry notifications if enabled
      if (preferences['enableInsuranceExpiry'] == true) {
        final insuranceDays = List<int>.from(
          preferences['insuranceDays'] ?? [insuranceNotifyDays],
        );

        for (final days in insuranceDays) {
          await _notificationUseCase.scheduleInsuranceExpiryReminder(
            vehicleId: vehicleId.toString(),
            plateNumber: plateNumber,
            insuranceExpiryDate: insuranceExpiryDate,
            daysBefore: days,
          );
        }
      }
    } catch (e) {
      print('Error scheduling vehicle notifications: $e');
      rethrow;
    }
  }

  /// Schedule notifications when driver license is added/updated
  Future<void> onLicenseUpdated({
    required int licenseId,
    required String licenseNumber,
    required DateTime expiryDate,
    required List<int> notifyDays,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      // Get notification preferences
      final preferences = await _notificationUseCase
          .getNotificationPreferences();

      // Schedule license expiry notifications if enabled
      if (preferences['enableLicenseExpiry'] == true) {
        final licenseDays = List<int>.from(
          preferences['licenseDays'] ?? notifyDays,
        );

        for (final days in licenseDays) {
          await _notificationUseCase.scheduleLicenseExpiryReminder(
            licenseId: licenseId.toString(),
            licenseNumber: licenseNumber,
            licenseExpiryDate: expiryDate,
            daysBefore: days,
          );
        }
      }
    } catch (e) {
      print('Error scheduling license notifications: $e');
      rethrow;
    }
  }

  /// Refresh all notifications when user changes notification preferences
  Future<void> onPreferencesChanged(WidgetRef ref) async {
    if (!_isInitialized) await initialize();

    try {
      print('🔄 onPreferencesChanged: Starting refresh...');

      // Cancel all existing notifications through the repository
      final notificationService = NotificationService();
      print('🗑️  Cancelling all existing notifications...');
      await notificationService.cancelAllNotifications();
      print('✅ All notifications cancelled');

      // Reschedule with new preferences
      print('📅 Rescheduling notifications with new preferences...');
      await scheduleAllUserNotifications(ref);
      print('✅ Notifications rescheduled');
    } catch (e) {
      print('❌ Error refreshing notifications: $e');
      rethrow;
    }
  }

  /// Cancel notifications for a specific vehicle when deleted
  Future<void> onVehicleDeleted(String vehicleId) async {
    if (!_isInitialized) await initialize();

    try {
      // For now, we'll cancel all and reschedule remaining
      // In a more sophisticated implementation, you'd track notification IDs per vehicle
      // await _notificationUseCase.cancelAllNotifications();
      // Then reschedule for remaining vehicles
    } catch (e) {
      print('Error handling vehicle deletion: $e');
      rethrow;
    }
  }
}

// Provider for the integration service
final notificationIntegrationServiceProvider =
    Provider<NotificationIntegrationService>((ref) {
      return NotificationIntegrationService();
    });
