import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/vehicles_repository.dart';
import '../entities/vehicle_detail.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class UpdateVehicleRegistrationUsecase {
  final VehiclesRepository repository;

  UpdateVehicleRegistrationUsecase(this.repository);

  Future<VehicleDetail> execute({
    required int vehicleId,
    required int registrationId,
    required DateTime registrationDate,
    required DateTime expiryDate,
    required int centerId,
    required List<int> notifyDays, // Changed from int to List<int>
    File? certificateImageFront,
    File? certificateImageBack,
  }) {
    return repository.updateVehicleRegistration(
      vehicleId,
      registrationId,
      registrationDate: registrationDate,
      expiryDate: expiryDate,
      centerId: centerId,
      notifyDays: notifyDays,
      certificateImageFront: certificateImageFront,
      certificateImageBack: certificateImageBack,
    );
  }
}

final updateVehicleRegistrationUsecaseProvider =
    Provider<UpdateVehicleRegistrationUsecase>((ref) {
      final repository = ref.watch(vehiclesRepositoryProvider);
      return UpdateVehicleRegistrationUsecase(repository);
    });
