import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/vehicle_registration_api.dart';
import '../../domain/entities/my_vehicle_registration.dart';

class VehicleRegistrationState {
  final bool isLoading;
  final bool hasError;
  final String? errorMessage;

  const VehicleRegistrationState({
    this.isLoading = false,
    this.hasError = false,
    this.errorMessage,
  });

  VehicleRegistrationState copyWith({
    bool? isLoading,
    bool? hasError,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VehicleRegistrationState(
      isLoading: isLoading ?? this.isLoading,
      hasError: clearError ? false : (hasError ?? this.hasError),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class VehicleRegistrationController
    extends StateNotifier<VehicleRegistrationState> {
  final VehicleRegistrationApi vehicleRegistrationApi;

  VehicleRegistrationController(this.vehicleRegistrationApi)
    : super(const VehicleRegistrationState());

  Future<void> createVehicleRegistration({
    required int vehicleId,
    required String plateNumber,
    required String vehicleType,
    String? engineNumber,
    String? vinNumber,
    required String brand,
    required String model,
    required String color,
    required int manufactureYear,
    required String manufactureCountry,
    required File registrationImageFront,
    required File registrationImageBack,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await vehicleRegistrationApi.createVehicleRegistration(
        vehicleId: vehicleId,
        plateNumber: plateNumber,
        vehicleType: vehicleType,
        engineNumber: (engineNumber ?? '').trim(),
        vinNumber: (vinNumber ?? '').trim(),
        brand: brand,
        model: model,
        color: color,
        manufactureYear: manufactureYear,
        manufactureCountry: manufactureCountry,
        notes: 'Đăng ký từ ứng dụng mobile',
        registrationImageFront: registrationImageFront,
        registrationImageBack: registrationImageBack,
      );

      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> updateVehicleRegistration({
    required String id,
    required String plateNumber,
    required String vehicleType,
    String? engineNumber,
    String? vinNumber,
    String? brand,
    String? model,
    String? color,
    required int manufactureYear,
    required String manufactureCountry,
    File? registrationImageFront,
    File? registrationImageBack,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await vehicleRegistrationApi.updateVehicleRegistration(
        id: id,
        plateNumber: plateNumber,
        vehicleType: vehicleType,
        engineNumber: engineNumber,
        vinNumber: vinNumber,
        brand: brand,
        model: model,
        color: color,
        manufactureYear: manufactureYear,
        manufactureCountry: manufactureCountry,
        registrationImageFront: registrationImageFront,
        registrationImageBack: registrationImageBack,
      );

      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final vehicleRegistrationControllerProvider =
    StateNotifierProvider<
      VehicleRegistrationController,
      VehicleRegistrationState
    >((ref) {
      final api = ref.watch(vehicleRegistrationApiProvider);
      return VehicleRegistrationController(api);
    });

// Provider for fetching my vehicle registrations
final myVehicleRegistrationsProvider =
    FutureProvider<List<MyVehicleRegistration>>((ref) async {
      final api = ref.watch(vehicleRegistrationApiProvider);
      final dtos = await api.getMyVehicleRegistrations();
      return dtos.map((dto) => dto.toEntity()).toList();
    });
