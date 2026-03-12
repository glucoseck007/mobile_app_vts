import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/http_client.dart';
import '../../../../core/data/dtos/api_response_dto.dart';
import '../dtos/registration_center_dto.dart';
import '../dtos/province_dto.dart';

class RegistrationCentersApi {
  final HttpClient httpClient;

  RegistrationCentersApi(this.httpClient);

  Future<List<RegistrationCenterDto>> getRegistrationCenters({
    int page = 0,
    int size = 1000, // Large size to get all centers
  }) async {
    final queryParams = {'page': page.toString(), 'size': size.toString()};

    final response = await httpClient.get(
      '/registration-centers',
      queryParameters: queryParams,
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of RegistrationCenterDto
    final centersData = apiResponse.data ?? [];
    return centersData
        .map(
          (centerJson) => RegistrationCenterDto.fromJson(
            centerJson as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  /// Get registration center by ID
  Future<RegistrationCenterDto> getRegistrationCenterById(int id) async {
    final response = await httpClient.get('/registration-centers/$id');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to RegistrationCenterDto
    return RegistrationCenterDto.fromJson(apiResponse.data!);
  }

  /// Get list of provinces for registration centers
  Future<List<ProvinceDto>> getProvinces() async {
    final response = await httpClient.get('/registration-centers/provinces');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of ProvinceDto
    final provincesData = apiResponse.data ?? [];
    return provincesData
        .map((provinceName) => ProvinceDto.fromString(provinceName as String))
        .toList();
  }

  /// Search provinces by keyword
  Future<List<ProvinceDto>> searchProvinces(String keyword) async {
    final response = await httpClient.get(
      '/registration-centers/provinces/search',
      queryParameters: {'q': keyword},
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of ProvinceDto
    final provincesData = apiResponse.data ?? [];
    return provincesData
        .map((provinceName) => ProvinceDto.fromString(provinceName as String))
        .toList();
  }

  /// Search registration centers with optional filters
  Future<List<RegistrationCenterDto>> searchRegistrationCenters({
    String? query,
    String? province,
  }) async {
    final queryParams = <String, dynamic>{};

    if (query != null && query.isNotEmpty) {
      queryParams['q'] = query;
    }

    if (province != null && province.isNotEmpty) {
      queryParams['province'] = province;
    }

    final response = await httpClient.get(
      '/registration-centers/search',
      queryParameters: queryParams,
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of RegistrationCenterDto
    final centersData = apiResponse.data ?? [];
    return centersData
        .map(
          (centerJson) => RegistrationCenterDto.fromJson(
            centerJson as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}

// Provider for RegistrationCentersApi
final registrationCentersApiProvider = Provider<RegistrationCentersApi>((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return RegistrationCentersApi(httpClient);
});
