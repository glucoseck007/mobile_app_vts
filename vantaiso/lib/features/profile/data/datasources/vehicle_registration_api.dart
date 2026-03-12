import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/http_client.dart';
import '../../../../core/data/dtos/api_response_dto.dart';
import '../dtos/my_vehicle_registration_dto.dart';

class VehicleRegistrationApi {
  final HttpClient httpClient;

  VehicleRegistrationApi(this.httpClient);

  Future<List<MyVehicleRegistrationDto>> getMyVehicleRegistrations() async {
    final response = await httpClient.get(
      '/vehicle-registrations/my-registrations',
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of MyVehicleRegistrationDto
    final registrationsData = apiResponse.data ?? [];
    return registrationsData
        .map(
          (regJson) => MyVehicleRegistrationDto.fromJson(
            regJson as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<MyVehicleRegistrationDto> createVehicleRegistration({
    required int vehicleId,
    required String plateNumber,
    required String vehicleType,
    required String engineNumber,
    required String vinNumber,
    required String brand,
    required String model,
    required String color,
    required int manufactureYear,
    required String manufactureCountry,
    required String notes,
    required File registrationImageFront,
    required File registrationImageBack,
  }) async {
    final fields = {
      'vehicleId': vehicleId.toString(),
      'plateNumber': plateNumber,
      'vehicleType': vehicleType,
      'engineNumber': engineNumber,
      'vinNumber': vinNumber,
      'brand': brand,
      'model': model,
      'color': color,
      'manufactureYear': manufactureYear.toString(),
      'manufactureCountry': manufactureCountry,
      'notes': notes,
    };

    final files = {
      'registrationImageFront': registrationImageFront,
      'registrationImageBack': registrationImageBack,
    };

    final response = await httpClient.postMultipart(
      '/vehicle-registrations',
      fields,
      files: files,
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to MyVehicleRegistrationDto
    return MyVehicleRegistrationDto.fromJson(apiResponse.data ?? {});
  }

  Future<MyVehicleRegistrationDto> updateVehicleRegistration({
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
    final fields = {
      'plateNumber': plateNumber,
      'vehicleType': vehicleType,
      if (engineNumber != null) 'engineNumber': engineNumber,
      if (vinNumber != null) 'vinNumber': vinNumber,
      if (brand != null) 'brand': brand,
      if (model != null) 'model': model,
      if (color != null) 'color': color,
      'manufactureYear': manufactureYear.toString(),
      'manufactureCountry': manufactureCountry,
    };

    final files = <String, File>{};

    if (registrationImageFront != null) {
      files['registrationImageFront'] = registrationImageFront;
    }

    if (registrationImageBack != null) {
      files['registrationImageBack'] = registrationImageBack;
    }

    final response = await httpClient.putMultipart(
      '/vehicle-registrations/$id/update',
      fields,
      files: files,
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to MyVehicleRegistrationDto
    return MyVehicleRegistrationDto.fromJson(apiResponse.data ?? {});
  }
}

// Provider for VehicleRegistrationApi
final vehicleRegistrationApiProvider = Provider<VehicleRegistrationApi>((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return VehicleRegistrationApi(httpClient);
});
