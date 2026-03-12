import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/vehicles_repository.dart';
import '../entities/vehicle_detail.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class UpdateVehicleInsuranceUsecase {
  final VehiclesRepository repository;

  UpdateVehicleInsuranceUsecase(this.repository);

  Future<VehicleDetail> execute({
    required int vehicleId,
    required int insuranceId,
    required DateTime issueDate,
    required DateTime expiryDate,
    required List<int> notifyDays, // Changed from int to List<int>
    File? insuranceImageFront,
    File? insuranceImageBack,
  }) {
    return repository.updateVehicleInsurance(
      vehicleId,
      insuranceId,
      issueDate: issueDate,
      expiryDate: expiryDate,
      notifyDays: notifyDays,
      insuranceImageFront: insuranceImageFront,
      insuranceImageBack: insuranceImageBack,
    );
  }
}

final updateVehicleInsuranceUsecaseProvider =
    Provider<UpdateVehicleInsuranceUsecase>((ref) {
      final repository = ref.watch(vehiclesRepositoryProvider);
      return UpdateVehicleInsuranceUsecase(repository);
    });
