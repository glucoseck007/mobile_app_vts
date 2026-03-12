import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../features/vehicles/domain/entities/vehicle.dart';

class VehicleNotificationService {
  final FlutterSecureStorage _storage;
  static const String _kHasShownNotificationKey =
      'has_shown_registration_notification';

  VehicleNotificationService(this._storage);

  /// Check if there are vehicles without registration information
  List<Vehicle> getVehiclesWithoutRegistration(List<Vehicle> vehicles) {
    return vehicles.where((vehicle) {
      // Check if vehicle has no registration ID (means no registration cert uploaded)
      return vehicle.registrationId == null;
    }).toList();
  }

  /// Check for vehicles with expired registration
  List<Vehicle> getVehiclesWithExpiredRegistration(List<Vehicle> vehicles) {
    final now = DateTime.now();
    // Normalize to start of day for accurate comparison
    final today = DateTime(now.year, now.month, now.day);

    return vehicles.where((vehicle) {
      if (vehicle.registrationExpiryDate == null) return false;

      // Normalize expiry date to start of day
      final expiryDay = DateTime(
        vehicle.registrationExpiryDate!.year,
        vehicle.registrationExpiryDate!.month,
        vehicle.registrationExpiryDate!.day,
      );

      // Registration is expired if expiry date is before or equal to today
      return expiryDay.isBefore(today) || expiryDay.isAtSameMomentAs(today);
    }).toList();
  }

  /// Check for vehicles with registration expiring soon (within notify days)
  List<Vehicle> getVehiclesWithExpiringSoonRegistration(
    List<Vehicle> vehicles,
  ) {
    final now = DateTime.now();
    // Normalize to start of day for accurate comparison
    final today = DateTime(now.year, now.month, now.day);

    return vehicles.where((vehicle) {
      if (vehicle.registrationExpiryDate == null) return false;

      // Normalize expiry date to start of day
      final expiryDay = DateTime(
        vehicle.registrationExpiryDate!.year,
        vehicle.registrationExpiryDate!.month,
        vehicle.registrationExpiryDate!.day,
      );

      // Use custom notify days if set, otherwise default to 15 days
      final notifyDays = vehicle.registrationNotifyDays ?? 15;
      final notifyDate = today.add(Duration(days: notifyDays));

      // Registration is expiring soon if:
      // 1. Expiry date is after today (not expired or expiring today)
      // 2. Expiry date is before or on the notify date
      return expiryDay.isAfter(today) &&
          (expiryDay.isBefore(notifyDate) ||
              expiryDay.isAtSameMomentAs(notifyDate));
    }).toList();
  }

  /// Get all vehicles that need attention (missing, expired, or expiring soon)
  Map<String, List<Vehicle>> getVehiclesNeedingAttention(
    List<Vehicle> vehicles,
  ) {
    return {
      'missing': getVehiclesWithoutRegistration(vehicles),
      'expired': getVehiclesWithExpiredRegistration(vehicles),
      'expiring_soon': getVehiclesWithExpiringSoonRegistration(vehicles),
    };
  }

  /// Check if notification has been shown before (persistent)
  Future<bool> hasShownNotificationBefore() async {
    final value = await _storage.read(key: _kHasShownNotificationKey);
    print('[DEBUG Service] 📖 Reading notification flag from storage: $value');
    return value == 'true';
  }

  /// Mark notification as shown (persistent)
  Future<void> markNotificationAsShown() async {
    print('[DEBUG Service] 💾 Marking notification as shown in storage');
    await _storage.write(key: _kHasShownNotificationKey, value: 'true');
    print('[DEBUG Service] ✅ Notification flag saved');
  }

  /// Check if notification should be shown
  /// Will keep showing every time app launches until all issues are resolved
  Future<bool> shouldShowNotification(
    Map<String, List<Vehicle>> vehiclesNeedingAttention,
  ) async {
    print('[DEBUG Service] 🔍 Checking shouldShowNotification...');

    final missingCount = vehiclesNeedingAttention['missing']?.length ?? 0;
    final expiredCount = vehiclesNeedingAttention['expired']?.length ?? 0;
    final expiringSoonCount =
        vehiclesNeedingAttention['expiring_soon']?.length ?? 0;

    print('[DEBUG Service] 📊 Vehicles without registration: $missingCount');
    print(
      '[DEBUG Service] 📊 Vehicles with expired registration: $expiredCount',
    );
    print(
      '[DEBUG Service] 📊 Vehicles with registration expiring soon: $expiringSoonCount',
    );

    // Show if there are any issues
    final shouldShow =
        missingCount > 0 || expiredCount > 0 || expiringSoonCount > 0;
    print(
      '[DEBUG Service] 📊 Should show: $shouldShow (will show until all issues resolved)',
    );
    return shouldShow;
  }

  /// Reset the notification flag (useful for testing or if user wants to see it again)
  Future<void> resetNotificationFlag() async {
    print('[DEBUG Service] 🔄 Resetting notification flag');
    await _storage.delete(key: _kHasShownNotificationKey);
    print('[DEBUG Service] ✅ Notification flag reset complete');
  }
}

final vehicleNotificationServiceProvider = Provider<VehicleNotificationService>(
  (ref) {
    const storage = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    );
    return VehicleNotificationService(storage);
  },
);
