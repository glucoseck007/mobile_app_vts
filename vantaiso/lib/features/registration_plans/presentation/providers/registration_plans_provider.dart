import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/http_client.dart';
import '../../data/services/registration_plan_service.dart';
import '../../domain/entities/registration_plan.dart';

// Provider for RegistrationPlanService
final registrationPlanServiceProvider = Provider<RegistrationPlanService>((
  ref,
) {
  final httpClient = ref.watch(httpClientProvider);
  return RegistrationPlanService(httpClient);
});

/// State cho danh sách kế hoạch
class RegistrationPlansState {
  final List<RegistrationPlan> plans;
  final bool isLoading;
  final String? error;

  RegistrationPlansState({
    this.plans = const [],
    this.isLoading = false,
    this.error,
  });

  RegistrationPlansState copyWith({
    List<RegistrationPlan>? plans,
    bool? isLoading,
    String? error,
  }) {
    return RegistrationPlansState(
      plans: plans ?? this.plans,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier cho danh sách kế hoạch
class RegistrationPlansNotifier extends StateNotifier<RegistrationPlansState> {
  final RegistrationPlanService _service;

  RegistrationPlansNotifier(this._service) : super(RegistrationPlansState());

  /// Load danh sách kế hoạch
  Future<void> loadPlans() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final plans = await _service.getMyPlans();
      state = state.copyWith(plans: plans, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Create new plan
  Future<RegistrationPlan> createPlan({
    required int vehicleId,
    required DateTime plannedDate,
    int? centerId,
  }) async {
    final plan = await _service.createPlan(
      vehicleId: vehicleId,
      plannedDate: plannedDate,
      centerId: centerId,
    );

    // Reload list after creating
    await loadPlans();

    return plan;
  }

  /// Xóa kế hoạch
  Future<void> deletePlan(int planId) async {
    await _service.deletePlan(planId);

    // Reload danh sách sau khi xóa
    await loadPlans();
  }
}

/// Provider cho RegistrationPlansNotifier
final registrationPlansProvider =
    StateNotifierProvider<RegistrationPlansNotifier, RegistrationPlansState>((
      ref,
    ) {
      final service = ref.watch(registrationPlanServiceProvider);
      return RegistrationPlansNotifier(service);
    });
