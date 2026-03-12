import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/vehicles/domain/entities/vehicle.dart';
import '../../features/vehicles/domain/usecases/get_vehicle_registration.dart';
import '../../features/vehicles/domain/usecases/providers.dart';

/// Service to get unified vehicle registration status across the app
class VehicleRegistrationStatusService {
  final GetVehicleRegistrationUsecase _getVehicleRegistrationUsecase;

  VehicleRegistrationStatusService(this._getVehicleRegistrationUsecase);

  /// Get registration issues for a vehicle, fetching registration details if needed
  Future<List<Map<String, dynamic>>> getVehicleRegistrationIssues(
    Vehicle vehicle,
    DateTime now,
  ) async {
    final List<Map<String, dynamic>> issues = [];

    // If vehicle has registrationExpiryDate directly, use it
    if (vehicle.registrationExpiryDate != null) {
      return _processRegistrationData(
        vehicle: vehicle,
        expiryDate: vehicle.registrationExpiryDate!,
        notifyDays: vehicle.registrationNotifyDays,
        now: now,
      );
    }

    // If vehicle has registrationId but no expiry date, fetch registration details
    if (vehicle.registrationId != null) {
      try {
        final registration = await _getVehicleRegistrationUsecase.execute(
          vehicle.id,
        );
        if (registration != null) {
          // Check if expiryDate is null
          if (registration.expiryDate == null) {
            issues.add({
              'message':
                  'Xe ${vehicle.plateNumber} chưa có ngày hết hạn đăng kiểm',
              'type': 'incomplete',
              'vehicleId': vehicle.id,
              'plateNumber': vehicle.plateNumber,
            });
            return issues;
          }

          return _processRegistrationData(
            vehicle: vehicle,
            expiryDate: registration.expiryDate!,
            notifyDays: registration.notifyDays,
            now: now,
          );
        } else {
          // Has registration ID but registration data is not found - incomplete
          issues.add({
            'message':
                'Xe ${vehicle.plateNumber} chưa có thông tin đăng kiểm chi tiết',
            'type': 'incomplete',
            'vehicleId': vehicle.id,
            'plateNumber': vehicle.plateNumber,
          });
        }
      } catch (e) {
        // Error fetching registration data
        issues.add({
          'message':
              'Xe ${vehicle.plateNumber} không thể tải thông tin đăng kiểm',
          'type': 'error',
          'vehicleId': vehicle.id,
          'plateNumber': vehicle.plateNumber,
        });
      }
    } else {
      // No registration information at all
      issues.add({
        'message': 'Xe ${vehicle.plateNumber} chưa có thông tin đăng kiểm',
        'type': 'missing',
        'vehicleId': vehicle.id,
        'plateNumber': vehicle.plateNumber,
      });
    }

    return issues;
  }

  /// Process registration data and return appropriate issues
  List<Map<String, dynamic>> _processRegistrationData({
    required Vehicle vehicle,
    required DateTime expiryDate,
    required int? notifyDays,
    required DateTime now,
  }) {
    final List<Map<String, dynamic>> issues = [];

    // Normalize dates to start of day for accurate comparison
    final today = DateTime(now.year, now.month, now.day);
    final expiryDay = DateTime(
      expiryDate.year,
      expiryDate.month,
      expiryDate.day,
    );
    final daysUntilExpiry = expiryDay.difference(today).inDays;
    final notificationDays = notifyDays ?? 15;

    if (daysUntilExpiry < 0) {
      // Already expired (past days)
      issues.add({
        'message':
            'Xe ${vehicle.plateNumber} đã hết hạn đăng kiểm ${-daysUntilExpiry} ngày',
        'type': 'expired',
        'vehicleId': vehicle.id,
        'plateNumber': vehicle.plateNumber,
      });
    } else if (daysUntilExpiry == 0) {
      // Expires today - treat as expired
      issues.add({
        'message': 'Xe ${vehicle.plateNumber} đã hết hạn đăng kiểm',
        'type': 'expired',
        'vehicleId': vehicle.id,
        'plateNumber': vehicle.plateNumber,
      });
    } else if (daysUntilExpiry <= notificationDays) {
      // Will expire soon
      issues.add({
        'message':
            'Xe ${vehicle.plateNumber} sắp hết hạn đăng kiểm ($daysUntilExpiry ngày)',
        'type': 'warning',
        'vehicleId': vehicle.id,
        'plateNumber': vehicle.plateNumber,
      });
    }

    // Check if notify days is not set
    if (notifyDays == null) {
      issues.add({
        'message':
            'Xe ${vehicle.plateNumber} cần thiết lập để được nhắc nhở ngày sắp đến hạn đăng kiểm',
        'type': 'notify_missing',
        'vehicleId': vehicle.id,
        'plateNumber': vehicle.plateNumber,
      });
    }

    return issues;
  }

  /// Get the most urgent registration issue from a list of vehicles
  Future<Map<String, dynamic>?> getMostUrgentRegistrationIssue(
    List<Vehicle> vehicles,
  ) async {
    if (vehicles.isEmpty) return null;

    final now = DateTime.now();
    Map<String, dynamic>? mostUrgent;
    int highestPriority = 0;

    for (final vehicle in vehicles) {
      final issues = await getVehicleRegistrationIssues(vehicle, now);

      for (final issue in issues) {
        int priority = _getIssuePriority(issue['type'] as String);
        if (priority > highestPriority) {
          highestPriority = priority;
          mostUrgent = issue;
        }
      }
    }

    return mostUrgent;
  }

  /// Get priority level for different issue types
  int _getIssuePriority(String type) {
    switch (type) {
      case 'expired':
        return 5;
      case 'warning':
        return 4;
      case 'incomplete':
        return 3;
      case 'missing':
        return 2;
      case 'notify_missing':
        return 1;
      case 'error':
        return 1;
      default:
        return 0;
    }
  }
}

/// Provider for VehicleRegistrationStatusService
final vehicleRegistrationStatusServiceProvider =
    Provider<VehicleRegistrationStatusService>((ref) {
      final getVehicleRegistrationUsecase = ref.watch(
        getVehicleRegistrationUsecaseProvider,
      );
      return VehicleRegistrationStatusService(getVehicleRegistrationUsecase);
    });

/// Provider that returns the most urgent registration issue
final mostUrgentRegistrationIssueProvider =
    FutureProvider.family<Map<String, dynamic>?, List<Vehicle>>((
      ref,
      vehicles,
    ) async {
      final service = ref.watch(vehicleRegistrationStatusServiceProvider);
      return await service.getMostUrgentRegistrationIssue(vehicles);
    });

/// Provider that returns all registration issues for multiple vehicles
final allVehicleRegistrationIssuesProvider =
    FutureProvider.family<List<Map<String, dynamic>>, List<Vehicle>>((
      ref,
      vehicles,
    ) async {
      final service = ref.watch(vehicleRegistrationStatusServiceProvider);
      final now = DateTime.now();
      final List<Map<String, dynamic>> allIssues = [];

      for (final vehicle in vehicles) {
        final issues = await service.getVehicleRegistrationIssues(vehicle, now);
        allIssues.addAll(issues);
      }

      return allIssues;
    });
