import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/usecases/get_vehicle_registration.dart';
import '../../domain/usecases/get_vehicle_insurance_detail.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

final getVehicleRegistrationUsecaseProvider =
    Provider<GetVehicleRegistrationUsecase>((ref) {
      final repository = ref.watch(vehiclesRepositoryProvider);
      return GetVehicleRegistrationUsecase(repository);
    });

final getVehicleInsuranceDetailUsecaseProvider =
    Provider<GetVehicleInsuranceDetailUsecase>((ref) {
      final repository = ref.watch(vehiclesRepositoryProvider);
      return GetVehicleInsuranceDetailUsecase(repository);
    });
