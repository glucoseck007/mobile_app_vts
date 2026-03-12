import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/vehicle_detail.dart';
import '../repositories/vehicles_repository.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class CreateVehicleRegistration {
  final VehiclesRepository repository;

  CreateVehicleRegistration(this.repository);

  Future<VehicleDetail> call({
    required int vehicleId,
    required DateTime registrationDate,
    required DateTime expiryDate,
    required int centerId,
    required List<int> notifyDays, // Changed from int to List<int>
    File? certificateImageFront,
    File? certificateImageBack,
  }) {
    return repository.createVehicleRegistration(
      vehicleId,
      registrationDate: registrationDate,
      expiryDate: expiryDate,
      centerId: centerId,
      notifyDays: notifyDays,
      certificateImageFront: certificateImageFront,
      certificateImageBack: certificateImageBack,
    );
  }
}

final createVehicleRegistrationUsecaseProvider =
    Provider<CreateVehicleRegistration>((ref) {
      final repository = ref.watch(vehiclesRepositoryProvider);
      return CreateVehicleRegistration(repository);
    });
