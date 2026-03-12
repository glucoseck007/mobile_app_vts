import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/http_client.dart';
import '../../../../core/data/dtos/api_response_dto.dart';
import '../../../../core/error/api_error.dart';
import '../dtos/vehicle_response_dto.dart';
import '../dtos/vehicle_detail_response_dto.dart';
import '../dtos/vehicle_registration_response_dto.dart';
import '../dtos/vehicle_insurance_detail_response_dto.dart';
import '../dtos/vehicle_maintenance_detail_dto.dart';

class VehiclesApi {
  final HttpClient httpClient;

  VehiclesApi(this.httpClient);

  Future<List<VehicleResponseDto>> getVehicles() async {
    final response = await httpClient.get('/vehicles');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of VehicleResponseDto
    final vehiclesData = apiResponse.data ?? [];
    return vehiclesData
        .map(
          (vehicleJson) =>
              VehicleResponseDto.fromJson(vehicleJson as Map<String, dynamic>),
        )
        .toList();
  }

  Future<VehicleDetailResponseDto> getVehicleDetail(int vehicleId) async {
    final response = await httpClient.get('/vehicles/$vehicleId');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to VehicleDetailResponseDto
    return VehicleDetailResponseDto.fromJson(apiResponse.data ?? {});
  }

  Future<VehicleResponseDto> createVehicle(
    Map<String, dynamic> vehicleData,
  ) async {
    final response = await httpClient.post('/vehicles', body: vehicleData);

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to VehicleResponseDto
    return VehicleResponseDto.fromJson(apiResponse.data ?? {});
  }

  Future<VehicleDetailResponseDto> updateVehicleDetail(
    int vehicleId,
    Map<String, dynamic> detailData,
  ) async {
    final response = await httpClient.put(
      '/vehicles/$vehicleId/details',
      body: detailData,
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to VehicleDetailResponseDto
    return VehicleDetailResponseDto.fromJson(apiResponse.data ?? {});
  }

  Future<String> uploadVehicleImage(
    String filePath,
    int vehicleId,
    String imageType,
  ) async {
    final file = File(filePath);

    final response = await httpClient.postMultipart(
      '/vehicles/upload-image',
      {'vehicleId': vehicleId.toString(), 'imageType': imageType},
      files: {'file': file},
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the image URL from the response
    return apiResponse.data?['imageUrl'] ?? '';
  }

  Future<VehicleRegistrationResponseDto> updateVehicleRegistration(
    int vehicleId,
    int registrationId, {
    required DateTime registrationDate,
    required DateTime expiryDate,
    required int centerId,
    required List<int> notifyDays, // Changed from int to List<int>
    String? certificateImageFrontPath,
    String? certificateImageBackPath,
  }) async {
    final fields = {
      'registrationDate': registrationDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'centerId': centerId.toString(),
      'notifyDays': notifyDays.join(','), // Send as comma-separated string
    };

    final files = <String, File>{};

    // Add certificate images if provided
    if (certificateImageFrontPath != null) {
      files['certificateImageFront'] = File(certificateImageFrontPath);
    }

    if (certificateImageBackPath != null) {
      files['certificateImageBack'] = File(certificateImageBackPath);
    }

    final response = await httpClient.putMultipart(
      '/vehicles/$vehicleId/registration/$registrationId',
      fields,
      files: files.isNotEmpty ? files : null,
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to VehicleRegistrationResponseDto
    return VehicleRegistrationResponseDto.fromJson(apiResponse.data ?? {});
  }

  /// Create new vehicle registration
  Future<VehicleRegistrationResponseDto> createVehicleRegistration(
    int vehicleId, {
    required DateTime registrationDate,
    required DateTime expiryDate,
    required int centerId,
    required List<int> notifyDays, // Changed from int to List<int>
    String? certificateImageFrontPath,
    String? certificateImageBackPath,
  }) async {
    final fields = {
      'registrationDate': registrationDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'centerId': centerId.toString(),
      'notifyDays': notifyDays.join(','), // Send as comma-separated string
    };

    final files = <String, File>{};

    // Add certificate images if provided
    if (certificateImageFrontPath != null) {
      files['certificateImageFront'] = File(certificateImageFrontPath);
    }

    if (certificateImageBackPath != null) {
      files['certificateImageBack'] = File(certificateImageBackPath);
    }

    final response = await httpClient.postMultipart(
      '/vehicles/$vehicleId/registration',
      fields,
      files: files.isNotEmpty ? files : null,
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to VehicleRegistrationResponseDto
    return VehicleRegistrationResponseDto.fromJson(apiResponse.data ?? {});
  }

  Future<VehicleInsuranceDetailResponseDto> updateVehicleInsurance(
    int vehicleId,
    int insuranceId, {
    required DateTime issueDate,
    required DateTime expiryDate,
    required List<int> notifyDays, // Changed from int to List<int>
    String? insuranceImageFrontPath,
    String? insuranceImageBackPath,
  }) async {
    final fields = {
      'issueDate': issueDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'notifyDays': notifyDays.join(','), // Send as comma-separated string
    };

    final files = <String, File>{};
    if (insuranceImageFrontPath != null) {
      files['insuranceImageFront'] = File(insuranceImageFrontPath);
    }
    if (insuranceImageBackPath != null) {
      files['insuranceImageBack'] = File(insuranceImageBackPath);
    }

    final response = await httpClient.putMultipart(
      '/vehicles/$vehicleId/insurance/$insuranceId',
      fields,
      files: files,
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to VehicleInsuranceDetailResponseDto
    return VehicleInsuranceDetailResponseDto.fromJson(apiResponse.data ?? {});
  }

  Future<Map<String, dynamic>> createMaintenanceInfo(
    int vehicleId, {
    required DateTime serviceDate,
    required int odometerKm,
    required String note,
    DateTime? nextServiceDate,
  }) async {
    final requestData = {
      'serviceDate': serviceDate.toIso8601String(),
      'odometerKm': odometerKm,
      'serviceNotes': note,
      if (nextServiceDate != null)
        'nextServiceDate': nextServiceDate.toIso8601String(),
    };

    final response = await httpClient.post(
      '/vehicles/$vehicleId/maintenance',
      body: requestData,
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    return apiResponse.data ?? {};
  }

  Future<void> updateMaintenanceInfo(
    int vehicleId,
    int maintenanceId, {
    required DateTime serviceDate,
    required int odometerKm,
    required String note,
    DateTime? nextServiceDate,
  }) async {
    final requestData = {
      'serviceDate': serviceDate.toIso8601String(),
      'odometerKm': odometerKm,
      'serviceNotes': note,
      if (nextServiceDate != null)
        'nextServiceDate': nextServiceDate.toIso8601String(),
    };

    await httpClient.put(
      '/vehicles/$vehicleId/maintenance/$maintenanceId',
      body: requestData,
    );
  }

  Future<VehicleMaintenanceDetailDto> getMaintenanceDetail(
    int vehicleId,
    int maintenanceId,
  ) async {
    final response = await httpClient.get(
      '/vehicles/$vehicleId/maintenance/$maintenanceId',
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to VehicleMaintenanceDetailDto
    return VehicleMaintenanceDetailDto.fromJson(apiResponse.data ?? {});
  }

  Future<List<VehicleMaintenanceDetailDto>> getMaintenanceStatus(
    int vehicleId,
  ) async {
    final response = await httpClient.get('/vehicles/$vehicleId/maintenance');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Convert list of maintenance records
    return (apiResponse.data ?? [])
        .map(
          (maintenanceData) => VehicleMaintenanceDetailDto.fromJson(
            maintenanceData as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<void> deleteMaintenanceRecord(int vehicleId, int maintenanceId) async {
    await httpClient.delete('/vehicles/$vehicleId/maintenance/$maintenanceId');
  }

  Future<void> deleteVehicle(int vehicleId) async {
    await httpClient.delete('/vehicles/$vehicleId');
  }

  Future<VehicleResponseDto> addVehicleWithFiles({
    required String vehicleType,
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
    required List<String> registrationCertImagePaths,
    required List<String> insuranceCertImagePaths,
  }) async {
    // Add vehicle data as JSON
    final vehicleData = {
      'vehicleType': vehicleType,
      'plateNumber': plateNumber,
      'manufactureYear': manufactureYear,
      'chassisNumber': chassisNumber,
      'registrationIssueDate': registrationIssueDate.toIso8601String(),
      'registrationExpiryDate': registrationExpiryDate.toIso8601String(),
      'registrationNotifyDays': registrationNotifyDays,
      'registrationCenter': registrationCenter,
      'insuranceDate': insuranceDate.toIso8601String(),
      'insuranceExpiryDate': insuranceExpiryDate.toIso8601String(),
      'insuranceNotifyDays': insuranceNotifyDays,
      'lastMaintenanceDate': lastMaintenanceDate.toIso8601String(),
      'lastKilometerAtMaintenanceDate': lastKilometerAtMaintenanceDate,
    };

    final fields = {'vehicleData': jsonEncode(vehicleData)};
    final files = <String, File>{};

    // Add registration certificate images
    for (int i = 0; i < registrationCertImagePaths.length; i++) {
      files['registrationImages_$i'] = File(registrationCertImagePaths[i]);
    }

    // Add insurance certificate images
    for (int i = 0; i < insuranceCertImagePaths.length; i++) {
      files['insuranceImages_$i'] = File(insuranceCertImagePaths[i]);
    }

    final response = await httpClient.postMultipart(
      '/vehicles',
      fields,
      files: files,
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to VehicleResponseDto
    return VehicleResponseDto.fromJson(apiResponse.data ?? {});
  }

  Future<Map<String, dynamic>?> getVehicleRegistration(int vehicleId) async {
    try {
      final response = await httpClient.get(
        '/vehicles/$vehicleId/registration',
      );

      // Parse the wrapped API response - data is a list of registrations
      final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
        response,
        (json) => json as List<dynamic>,
      );

      final registrationList = apiResponse.data;

      // Return the most recent registration (last in the list) or null if empty
      if (registrationList != null && registrationList.isNotEmpty) {
        final lastItem = registrationList.last;
        if (lastItem is Map<String, dynamic>) {
          return lastItem;
        } else {
          throw Exception(
            'Expected Map<String, dynamic> but got ${lastItem.runtimeType}',
          );
        }
      }

      return null;
    } catch (e) {
      if (e is ServerError && e.statusCode == 404) {
        return null; // No registration data found
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getVehicleInsuranceDetail(int vehicleId) async {
    try {
      final response = await httpClient.get('/vehicles/$vehicleId/insurance');

      // Parse the wrapped API response - data is a list of insurance records
      final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
        response,
        (json) => json as List<dynamic>,
      );

      final insuranceList = apiResponse.data;

      // Return the most recent insurance (last in the list) or null if empty
      if (insuranceList != null && insuranceList.isNotEmpty) {
        final lastItem = insuranceList.last;
        if (lastItem is Map<String, dynamic>) {
          return lastItem;
        } else {
          throw Exception(
            'Expected Map<String, dynamic> but got ${lastItem.runtimeType}',
          );
        }
      }

      return null;
    } catch (e) {
      if (e is ServerError && e.statusCode == 404) {
        return null; // No insurance data found
      }
      rethrow;
    }
  }

  Future<List<VehicleResponseDto>> searchVehicles({
    String? plateNumber,
    String? chassisNumber,
    int? manufactureYear,
    String? vehicleType,
  }) async {
    // Build query parameters
    final queryParams = <String, String>{};

    if (plateNumber != null && plateNumber.isNotEmpty) {
      queryParams['plateNumber'] = plateNumber;
    }
    if (chassisNumber != null && chassisNumber.isNotEmpty) {
      queryParams['chassisNumber'] = chassisNumber;
    }
    if (manufactureYear != null) {
      queryParams['manufactureYear'] = manufactureYear.toString();
    }
    if (vehicleType != null && vehicleType.isNotEmpty) {
      queryParams['vehicleType'] = vehicleType;
    }

    final response = await httpClient.get(
      '/vehicles/search',
      queryParameters: queryParams,
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of VehicleResponseDto
    final vehiclesData = apiResponse.data ?? [];
    return vehiclesData
        .map(
          (vehicleJson) =>
              VehicleResponseDto.fromJson(vehicleJson as Map<String, dynamic>),
        )
        .toList();
  }
}

final vehiclesApiProvider = Provider<VehiclesApi>((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return VehiclesApi(httpClient);
});
