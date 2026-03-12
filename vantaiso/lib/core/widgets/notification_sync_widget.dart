import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vantaiso/core/utils/app_logger.dart';
import '../../features/notifications/data/services/notification_integration_service.dart';
import '../../features/vehicles/presentation/providers/vehicles_provider.dart';
import '../../features/profile/presentation/providers/profile_provider.dart';

/// Widget that automatically schedules notifications when user data changes.
class NotificationSyncWidget extends ConsumerStatefulWidget {
  final Widget child;

  const NotificationSyncWidget({super.key, required this.child});

  @override
  ConsumerState<NotificationSyncWidget> createState() =>
      _NotificationSyncWidgetState();
}

class _NotificationSyncWidgetState
    extends ConsumerState<NotificationSyncWidget> {
  @override
  void initState() {
    super.initState();
    // Schedule initial sync after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncNotifications();
    });
  }

  Future<void> _syncNotifications() async {
    try {
      final integrationService = NotificationIntegrationService();
      await integrationService.scheduleAllUserNotifications(ref);
    } catch (e) {
      AppLogger.e('Error syncing notifications', e);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Re-sync when a new vehicle is added
    ref.listen<VehiclesState>(vehiclesControllerProvider, (previous, next) {
      if (previous != null &&
          next.vehicles.length != previous.vehicles.length) {
        AppLogger.d(
          'Vehicle list changed (${previous.vehicles.length} → ${next.vehicles.length}), re-syncing notifications',
        );
        _syncNotifications();
      }
    });

    // Re-sync when driver licenses change
    ref.listen<ProfileState>(profileControllerProvider, (previous, next) {
      if (previous?.profile?.driverLicenses != next.profile?.driverLicenses) {
        AppLogger.d('Driver license updated, re-syncing notifications');
        _syncNotifications();
      }
    });

    return widget.child;
  }
}

/// Utility to manually refresh all notifications.
class NotificationRefreshHelper {
  static Future<void> refreshAllNotifications(WidgetRef ref) async {
    try {
      final integrationService = NotificationIntegrationService();
      await integrationService.scheduleAllUserNotifications(ref);
    } catch (e) {
      AppLogger.e('Error refreshing notifications', e);
      rethrow;
    }
  }

  static Future<void> refreshNotificationsAfterPreferenceChange(
    WidgetRef ref,
  ) async {
    try {
      final integrationService = NotificationIntegrationService();
      await integrationService.onPreferencesChanged(ref);
    } catch (e) {
      AppLogger.e('Error refreshing notifications after preference change', e);
      rethrow;
    }
  }
}
