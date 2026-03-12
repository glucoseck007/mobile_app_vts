import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/vehicles_repository.dart';
import '../entities/vehicle.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class AddVehicleUsecase {
  final VehiclesRepository repository;

  AddVehicleUsecase(this.repository);

  Future<Vehicle> execute({
    required VehicleType vehicleType,
    required String plateNumber,
    required int manufactureYear,
    required String chassisNumber,
    required DateTime registrationIssueDate,
    required DateTime registrationExpiryDate,
    required int registrationNotifyDays,
    required String registrationCenter,
    required DateTime insuranceDate,
    required DateTime insuranceExpiryDate,
    required int insuranceNotifyDays,
    required DateTime lastMaintenanceDate,
    required int lastKilometerAtMaintenanceDate,
    required List<File> registrationCertImages,
    required List<File> insuranceCertImages,
  }) {
    return repository.addVehicle(
      vehicleType: vehicleType,
      plateNumber: plateNumber,
      manufactureYear: manufactureYear,
      chassisNumber: chassisNumber,
      registrationIssueDate: registrationIssueDate,
      registrationExpiryDate: registrationExpiryDate,
      registrationNotifyDays: registrationNotifyDays,
      registrationCenter: registrationCenter,
      insuranceDate: insuranceDate,
      insuranceExpiryDate: insuranceExpiryDate,
      insuranceNotifyDays: insuranceNotifyDays,
      lastMaintenanceDate: lastMaintenanceDate,
      lastKilometerAtMaintenanceDate: lastKilometerAtMaintenanceDate,
      registrationCertImages: registrationCertImages,
      insuranceCertImages: insuranceCertImages,
    );
  }
}

final addVehicleUsecaseProvider = Provider<AddVehicleUsecase>((ref) {
  final repository = ref.watch(vehiclesRepositoryProvider);
  return AddVehicleUsecase(repository);
});
