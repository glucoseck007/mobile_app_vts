import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/http_client.dart';
import '../../../../core/data/dtos/api_response_dto.dart';
import '../../domain/entities/registration_plan.dart';

class RegistrationPlanService {
  final HttpClient _httpClient;

  RegistrationPlanService(this._httpClient);

  /// Create new registration plan
  Future<RegistrationPlan> createPlan({
    required int vehicleId,
    required DateTime plannedDate,
    int? centerId,
  }) async {
    final response = await _httpClient.post(
      '/registration-plans',
      body: {
        'vehicleId': vehicleId,
        'plannedDate': plannedDate.toIso8601String(),
        if (centerId != null) 'centerId': centerId,
      },
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    return RegistrationPlan.fromJson(apiResponse.data ?? {});
  }

  /// Get my registration plans
  Future<List<RegistrationPlan>> getMyPlans() async {
    final response = await _httpClient.get('/registration-plans');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    final plansData = apiResponse.data ?? [];
    return plansData
        .map((json) => RegistrationPlan.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Get plan by ID
  Future<RegistrationPlan> getPlanById(int planId) async {
    final response = await _httpClient.get('/registration-plans/$planId');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    return RegistrationPlan.fromJson(apiResponse.data ?? {});
  }

  /// Delete plan (only if pending)
  Future<void> deletePlan(int planId) async {
    await _httpClient.delete('/registration-plans/$planId');
  }
}

// Provider for RegistrationPlanService
final registrationPlanServiceProvider = Provider<RegistrationPlanService>((
  ref,
) {
  final httpClient = ref.watch(httpClientProvider);
  return RegistrationPlanService(httpClient);
});
