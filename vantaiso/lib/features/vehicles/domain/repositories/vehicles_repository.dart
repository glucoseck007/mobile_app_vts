import 'dart:io';
import '../entities/vehicle.dart';
import '../entities/vehicle_detail.dart';
import '../entities/vehicle_registration.dart';
import '../entities/vehicle_insurance_detail.dart';
import '../entities/vehicle_maintenance_detail.dart';

abstract class VehiclesRepository {
  Future<List<Vehicle>> getVehicles();
  Future<VehicleDetail> getVehicleDetail(int vehicleId);
  Future<VehicleRegistration?> getVehicleRegistration(int vehicleId);
  Future<VehicleInsuranceDetail?> getVehicleInsuranceDetail(int vehicleId);
  Future<List<Vehicle>> searchVehicles({
    String? plateNumber,
    String? chassisNumber,
    int? manufactureYear,
    String? vehicleType,
  });
  Future<Vehicle> createBasicVehicle({
    required String plateNumber,
    required VehicleType vehicleType,
    int? manufactureYear,
    String? chassisNumber,
    String? color,
  });
  Future<Vehicle> addVehicle({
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
  });
  Future<VehicleDetail> updateVehicleRegistration(
    int vehicleId,
    int registrationId, {
    required DateTime registrationDate,
    required DateTime expiryDate,
    required int centerId,
    required List<int> notifyDays, // Changed from int to List<int>
    File? certificateImageFront,
    File? certificateImageBack,
  });

  Future<VehicleDetail> createVehicleRegistration(
    int vehicleId, {
    required DateTime registrationDate,
    required DateTime expiryDate,
    required int centerId,
    required List<int> notifyDays, // Changed from int to List<int>
    File? certificateImageFront,
    File? certificateImageBack,
  });

  Future<VehicleDetail> updateVehicleInsurance(
    int vehicleId,
    int insuranceId, {
    required DateTime issueDate,
    required DateTime expiryDate,
    required List<int> notifyDays, // Changed from int to List<int>
    File? insuranceImageFront,
    File? insuranceImageBack,
  });

  Future<VehicleDetail> updateMaintenanceInfo({
    required int vehicleId,
    required int maintenanceId,
    required DateTime serviceDate,
    required int odometerKm,
    required String note,
    DateTime? nextServiceDate,
  });

  Future<VehicleDetail> createMaintenanceInfo({
    required int vehicleId,
    required DateTime serviceDate,
    required int odometerKm,
    required String note,
    DateTime? nextServiceDate,
  });

  Future<VehicleMaintenanceDetail?> getMaintenanceDetail(
    int vehicleId,
    int maintenanceId,
  );

  Future<List<VehicleMaintenanceDetail>> getMaintenanceStatus(int vehicleId);

  Future<void> deleteMaintenanceRecord(int vehicleId, int maintenanceId);

  Future<void> deleteVehicle(int vehicleId);

  Future<VehicleDetail> updateVehicleBasicInfo({
    required int vehicleId,
    required String plateNumber,
    int? manufactureYear,
    String? chassisNumber,
    String? engineNumber,
    String? color,
  });
}
