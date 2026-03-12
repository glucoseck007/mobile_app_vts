import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/notification_entities.dart';
import '../../domain/usecases/notification_usecase.dart';
import '../../data/services/notification_service.dart';
import '../../data/repositories/notification_repository_impl.dart';

class NotificationState {
  final bool isLoading;
  final List<NotificationData> scheduledNotifications;
  final Map<String, dynamic> preferences;
  final String? errorMessage;

  const NotificationState({
    this.isLoading = false,
    this.scheduledNotifications = const [],
    this.preferences = const {},
    this.errorMessage,
  });

  NotificationState copyWith({
    bool? isLoading,
    List<NotificationData>? scheduledNotifications,
    Map<String, dynamic>? preferences,
    String? errorMessage,
  }) {
    return NotificationState(
      isLoading: isLoading ?? this.isLoading,
      scheduledNotifications:
          scheduledNotifications ?? this.scheduledNotifications,
      preferences: preferences ?? this.preferences,
      errorMessage: errorMessage,
    );
  }
}

class NotificationController extends StateNotifier<NotificationState> {
  final NotificationUseCase _notificationUseCase;
  final NotificationService _notificationService;

  NotificationController(this._notificationUseCase, this._notificationService)
    : super(const NotificationState());

  Future<void> initialize() async {
    await _notificationService.initialize();
    await loadPreferences();
    await loadScheduledNotifications();
  }

  Future<void> loadPreferences() async {
    try {
      state = state.copyWith(isLoading: true);
      final preferences = await _notificationUseCase
          .getNotificationPreferences();
      state = state.copyWith(
        isLoading: false,
        preferences: preferences,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Không thể tải cài đặt thông báo: ${e.toString()}',
      );
    }
  }

  Future<void> loadScheduledNotifications() async {
    try {
      final notifications = await _notificationUseCase
          .getScheduledNotifications();
      state = state.copyWith(
        scheduledNotifications: notifications,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Không thể tải danh sách thông báo: ${e.toString()}',
      );
    }
  }

  Future<void> updatePreferences({
    required bool enableVehicleInspection,
    required bool enableInsuranceExpiry,
    required bool enableLicenseExpiry,
    required List<int> vehicleInspectionDays,
    required List<int> insuranceDays,
    required List<int> licenseDays,
  }) async {
    try {
      state = state.copyWith(isLoading: true);

      await _notificationUseCase.updateNotificationPreferences(
        enableVehicleInspection: enableVehicleInspection,
        enableInsuranceExpiry: enableInsuranceExpiry,
        enableLicenseExpiry: enableLicenseExpiry,
        vehicleInspectionDays: vehicleInspectionDays,
        insuranceDays: insuranceDays,
        licenseDays: licenseDays,
      );

      final updatedPreferences = await _notificationUseCase
          .getNotificationPreferences();

      state = state.copyWith(
        isLoading: false,
        preferences: updatedPreferences,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Không thể cập nhật cài đặt: ${e.toString()}',
      );
    }
  }

  Future<void> scheduleAllUserNotifications({
    required List<Map<String, dynamic>> vehicles,
    required Map<String, dynamic>? driverLicense,
  }) async {
    try {
      state = state.copyWith(isLoading: true);

      await _notificationUseCase.scheduleAllUserNotifications(
        vehicles: vehicles,
        driverLicense: driverLicense,
      );

      // Reload scheduled notifications to show updated list
      await loadScheduledNotifications();

      state = state.copyWith(isLoading: false, errorMessage: null);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Không thể lên lịch thông báo: ${e.toString()}',
      );
    }
  }

  Future<void> cancelNotification(String notificationId) async {
    try {
      await _notificationUseCase.cancelNotification(notificationId);
      await loadScheduledNotifications();
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Không thể hủy thông báo: ${e.toString()}',
      );
    }
  }

  Future<void> cancelAllNotifications() async {
    try {
      state = state.copyWith(isLoading: true);
      await _notificationService.cancelAllNotifications();

      state = state.copyWith(
        isLoading: false,
        scheduledNotifications: [],
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Không thể hủy tất cả thông báo: ${e.toString()}',
      );
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

// Provider
final notificationControllerProvider =
    StateNotifierProvider<NotificationController, NotificationState>((ref) {
      final notificationService = NotificationService();
      final notificationRepository = NotificationRepositoryImpl(
        notificationService,
      );
      final notificationUseCase = NotificationUseCase(notificationRepository);

      return NotificationController(notificationUseCase, notificationService);
    });

// Convenience providers
final scheduledNotificationsProvider = Provider<List<NotificationData>>((ref) {
  return ref.watch(notificationControllerProvider).scheduledNotifications;
});

final notificationPreferencesProvider = Provider<Map<String, dynamic>>((ref) {
  return ref.watch(notificationControllerProvider).preferences;
});

final isNotificationLoadingProvider = Provider<bool>((ref) {
  return ref.watch(notificationControllerProvider).isLoading;
});
