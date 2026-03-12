import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/entities/vehicle_detail.dart';
import '../../domain/entities/vehicle_registration.dart';
import '../../domain/entities/vehicle_insurance_detail.dart';
import '../../domain/entities/vehicle_maintenance_detail.dart';
import '../../domain/repositories/vehicles_repository.dart';
import '../datasources/vehicles_api.dart';
import '../dtos/vehicle_response_dto.dart';
import '../dtos/vehicle_detail_response_dto.dart';
import '../dtos/vehicle_registration_response_dto.dart';
import '../dtos/vehicle_insurance_detail_response_dto.dart';

class VehiclesRepositoryImpl implements VehiclesRepository {
  final VehiclesApi vehiclesApi;

  VehiclesRepositoryImpl(this.vehiclesApi);

  @override
  Future<List<Vehicle>> getVehicles() async {
    final vehicleDtos = await vehiclesApi.getVehicles();
    return vehicleDtos.map(_mapVehicleDtoToEntity).toList();
  }

  @override
  Future<VehicleDetail> getVehicleDetail(int vehicleId) async {
    final vehicleDetailDto = await vehiclesApi.getVehicleDetail(vehicleId);
    return _mapVehicleDetailDtoToEntity(vehicleDetailDto);
  }

  @override
  Future<VehicleRegistration?> getVehicleRegistration(int vehicleId) async {
    final registrationData = await vehiclesApi.getVehicleRegistration(
      vehicleId,
    );
    if (registrationData == null) return null;

    final registrationDto = VehicleRegistrationResponseDto.fromJson(
      registrationData,
    );
    return registrationDto.toEntity();
  }

  @override
  Future<VehicleInsuranceDetail?> getVehicleInsuranceDetail(
    int vehicleId,
  ) async {
    final insuranceData = await vehiclesApi.getVehicleInsuranceDetail(
      vehicleId,
    );
    if (insuranceData == null) return null;

    final insuranceDto = VehicleInsuranceDetailResponseDto.fromJson(
      insuranceData,
    );
    return insuranceDto.toEntity();
  }

  @override
  Future<Vehicle> createBasicVehicle({
    required String plateNumber,
    required VehicleType vehicleType,
    int? manufactureYear,
    String? chassisNumber,
    String? color,
  }) async {
    final vehicleData = <String, dynamic>{
      "plateNumber": plateNumber,
      "vehicleType": vehicleType.value,
    };

    // Add optional fields only if they are provided
    if (manufactureYear != null) {
      vehicleData["manufactureYear"] = manufactureYear;
    }
    if (chassisNumber != null && chassisNumber.isNotEmpty) {
      vehicleData["chassisNumber"] = chassisNumber;
    }
    if (color != null && color.isNotEmpty) {
      vehicleData["color"] = color;
    }

    final vehicleDto = await vehiclesApi.createVehicle(vehicleData);
    return _mapVehicleDtoToEntity(vehicleDto);
  }

  Future<Vehicle> createVehicle(Map<String, dynamic> vehicleData) async {
    final vehicleDto = await vehiclesApi.createVehicle(vehicleData);
    return _mapVehicleDtoToEntity(vehicleDto);
  }

  Future<VehicleDetail> updateVehicleDetail(
    int vehicleId,
    Map<String, dynamic> detailData,
  ) async {
    final vehicleDetailDto = await vehiclesApi.updateVehicleDetail(
      vehicleId,
      detailData,
    );
    return _mapVehicleDetailDtoToEntity(vehicleDetailDto);
  }

  Future<String> uploadVehicleImage(
    String filePath,
    int vehicleId,
    String imageType,
  ) async {
    return await vehiclesApi.uploadVehicleImage(filePath, vehicleId, imageType);
  }

  @override
  Future<VehicleDetail> updateVehicleRegistration(
    int vehicleId,
    int registrationId, {
    required DateTime registrationDate,
    required DateTime expiryDate,
    required int centerId,
    required List<int> notifyDays, // Changed from int to List<int>
    File? certificateImageFront,
    File? certificateImageBack,
  }) async {
    // Update the registration
    await vehiclesApi.updateVehicleRegistration(
      vehicleId,
      registrationId,
      registrationDate: registrationDate,
      expiryDate: expiryDate,
      centerId: centerId,
      notifyDays: notifyDays,
      certificateImageFrontPath: certificateImageFront?.path,
      certificateImageBackPath: certificateImageBack?.path,
    );

    // Fetch the updated vehicle detail
    final vehicleDetailDto = await vehiclesApi.getVehicleDetail(vehicleId);
    return _mapVehicleDetailDtoToEntity(vehicleDetailDto);
  }

  @override
  Future<VehicleDetail> createVehicleRegistration(
    int vehicleId, {
    required DateTime registrationDate,
    required DateTime expiryDate,
    required int centerId,
    required List<int> notifyDays, // Changed from int to List<int>
    File? certificateImageFront,
    File? certificateImageBack,
  }) async {
    // Create the registration
    await vehiclesApi.createVehicleRegistration(
      vehicleId,
      registrationDate: registrationDate,
      expiryDate: expiryDate,
      centerId: centerId,
      notifyDays: notifyDays,
      certificateImageFrontPath: certificateImageFront?.path,
      certificateImageBackPath: certificateImageBack?.path,
    );

    // Fetch the updated vehicle detail
    final vehicleDetailDto = await vehiclesApi.getVehicleDetail(vehicleId);
    return _mapVehicleDetailDtoToEntity(vehicleDetailDto);
  }

  @override
  Future<VehicleDetail> updateVehicleInsurance(
    int vehicleId,
    int insuranceId, {
    required DateTime issueDate,
    required DateTime expiryDate,
    required List<int> notifyDays, // Changed from int to List<int>
    File? insuranceImageFront,
    File? insuranceImageBack,
  }) async {
    // Update the insurance
    await vehiclesApi.updateVehicleInsurance(
      vehicleId,
      insuranceId,
      issueDate: issueDate,
      expiryDate: expiryDate,
      notifyDays: notifyDays,
      insuranceImageFrontPath: insuranceImageFront?.path,
      insuranceImageBackPath: insuranceImageBack?.path,
    );

    // Fetch the updated vehicle detail
    final vehicleDetailDto = await vehiclesApi.getVehicleDetail(vehicleId);
    return _mapVehicleDetailDtoToEntity(vehicleDetailDto);
  }

  @override
  Future<VehicleDetail> updateMaintenanceInfo({
    required int vehicleId,
    required int maintenanceId,
    required DateTime serviceDate,
    required int odometerKm,
    required String note,
    DateTime? nextServiceDate,
  }) async {
    // Update the maintenance info
    await vehiclesApi.updateMaintenanceInfo(
      vehicleId,
      maintenanceId,
      serviceDate: serviceDate,
      odometerKm: odometerKm,
      note: note,
      nextServiceDate: nextServiceDate,
    );

    // Fetch the updated vehicle detail
    final vehicleDetailDto = await vehiclesApi.getVehicleDetail(vehicleId);
    return _mapVehicleDetailDtoToEntity(vehicleDetailDto);
  }

  @override
  Future<VehicleDetail> createMaintenanceInfo({
    required int vehicleId,
    required DateTime serviceDate,
    required int odometerKm,
    required String note,
    DateTime? nextServiceDate,
  }) async {
    // Create the maintenance info
    await vehiclesApi.createMaintenanceInfo(
      vehicleId,
      serviceDate: serviceDate,
      odometerKm: odometerKm,
      note: note,
      nextServiceDate: nextServiceDate,
    );

    // Fetch the updated vehicle detail
    final vehicleDetailDto = await vehiclesApi.getVehicleDetail(vehicleId);
    return _mapVehicleDetailDtoToEntity(vehicleDetailDto);
  }

  @override
  Future<VehicleMaintenanceDetail?> getMaintenanceDetail(
    int vehicleId,
    int maintenanceId,
  ) async {
    try {
      final maintenanceDto = await vehiclesApi.getMaintenanceDetail(
        vehicleId,
        maintenanceId,
      );
      return maintenanceDto.toEntity();
    } catch (e) {
      // Return null if maintenance detail not found
      return null;
    }
  }

  @override
  Future<List<VehicleMaintenanceDetail>> getMaintenanceStatus(
    int vehicleId,
  ) async {
    try {
      final maintenanceDtos = await vehiclesApi.getMaintenanceStatus(vehicleId);
      return maintenanceDtos.map((dto) => dto.toEntity()).toList();
    } catch (e) {
      // Return empty list if maintenance status not found
      return [];
    }
  }

  @override
  Future<void> deleteMaintenanceRecord(int vehicleId, int maintenanceId) async {
    await vehiclesApi.deleteMaintenanceRecord(vehicleId, maintenanceId);
  }

  @override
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
  }) async {
    // Convert File objects to paths
    final registrationImagePaths = registrationCertImages
        .map((file) => file.path)
        .toList();
    final insuranceImagePaths = insuranceCertImages
        .map((file) => file.path)
        .toList();

    final vehicleDto = await vehiclesApi.addVehicleWithFiles(
      vehicleType: vehicleType.value,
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
      registrationCertImagePaths: registrationImagePaths,
      insuranceCertImagePaths: insuranceImagePaths,
    );

    return _mapVehicleDtoToEntity(vehicleDto);
  }

  // Helper methods to map DTOs to entities
  Vehicle _mapVehicleDtoToEntity(VehicleResponseDto dto) {
    return Vehicle(
      id: dto.id,
      plateNumber: dto.plateNumber,
      vehicleType: VehicleType.fromString(dto.vehicleType),
      manufactureYear: dto.manufactureYear,
      chassisNumber: dto.chassisNumber,
      engineNumber: dto.engineNumber,
      color: dto.color,
      createdAt: dto.createdAt,
      message: dto.message,
      // Related entity IDs
      registrationId: dto.registrationId,
      insuranceId: dto.insuranceId,
      maintenanceId: dto.maintenanceId,
      // Legacy detailed fields
      registrationIssueDate: dto.registrationIssueDate,
      registrationExpiryDate: dto.registrationExpiryDate,
      registrationNotifyDays: dto.registrationNotifyDays,
      registrationCenter: dto.registrationCenter,
      insuranceDate: dto.insuranceDate,
      insuranceExpiryDate: dto.insuranceExpiryDate,
      insuranceNotifyDays: dto.insuranceNotifyDays,
      lastMaintenanceDate: dto.lastMaintenanceDate,
      lastKilometerAtMaintenanceDate: dto.lastKilometerAtMaintenanceDate,
    );
  }

  VehicleDetail _mapVehicleDetailDtoToEntity(VehicleDetailResponseDto dto) {
    return VehicleDetail(
      id: dto.id,
      plateNumber: dto.plateNumber,
      vehicleType: VehicleType.fromString(dto.vehicleType),
      manufactureYear: dto.manufactureYear,
      color: dto.color,
      chassisNumber: dto.chassisNumber,
      engineNumber: dto.engineNumber,
      createdAt: dto.createdAt,
      inspection: dto.inspection != null
          ? _mapInspectionDtoToEntity(dto.inspection!)
          : null,
      maintenance: dto.maintenance != null
          ? _mapMaintenanceDtoToEntity(dto.maintenance!)
          : null,
      insurance: dto.insurance != null
          ? _mapInsuranceDtoToEntity(dto.insurance!)
          : null,
    );
  }

  VehicleInspection _mapInspectionDtoToEntity(VehicleInspectionDto dto) {
    return VehicleInspection(
      inspectionDate: dto.inspectionDate,
      expiryDate: dto.expiryDate,
      inspectionLocation: dto.inspectionLocation,
      certificateImageUrls: dto.certificateImageUrls,
      reminderDays: dto.reminderDays,
    );
  }

  VehicleMaintenance _mapMaintenanceDtoToEntity(VehicleMaintenanceDto dto) {
    return VehicleMaintenance(
      id: dto.id,
      mostRecentMaintenanceDate: dto.mostRecentMaintenanceDate,
      odometer: dto.odometer,
    );
  }

  VehicleInsurance _mapInsuranceDtoToEntity(VehicleInsuranceDto dto) {
    return VehicleInsurance(
      purchaseDate: dto.purchaseDate,
      expiryDate: dto.expiryDate,
      certificateImageUrls: dto.certificateImageUrls,
      reminderDays: dto.reminderDays,
    );
  }

  @override
  Future<List<Vehicle>> searchVehicles({
    String? plateNumber,
    String? chassisNumber,
    int? manufactureYear,
    String? vehicleType,
  }) async {
    final vehicleDtos = await vehiclesApi.searchVehicles(
      plateNumber: plateNumber,
      chassisNumber: chassisNumber,
      manufactureYear: manufactureYear,
      vehicleType: vehicleType,
    );
    return vehicleDtos.map(_mapVehicleDtoToEntity).toList();
  }

  @override
  Future<void> deleteVehicle(int vehicleId) async {
    await vehiclesApi.deleteVehicle(vehicleId);
  }

  @override
  Future<VehicleDetail> updateVehicleBasicInfo({
    required int vehicleId,
    required String plateNumber,
    int? manufactureYear,
    String? chassisNumber,
    String? engineNumber,
    String? color,
  }) async {
    final detailData = <String, dynamic>{'plateNumber': plateNumber};

    if (manufactureYear != null) {
      detailData['manufactureYear'] = manufactureYear;
    }
    if (chassisNumber != null) {
      detailData['chassisNumber'] = chassisNumber;
    }
    if (engineNumber != null) {
      detailData['engineNumber'] = engineNumber;
    }
    if (color != null) {
      detailData['color'] = color;
    }

    return await updateVehicleDetail(vehicleId, detailData);
  }
}

final vehiclesRepositoryProvider = Provider<VehiclesRepository>((ref) {
  final vehiclesApi = ref.watch(vehiclesApiProvider);
  return VehiclesRepositoryImpl(vehiclesApi);
});
