import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/api_error.dart';
import '../dtos/province_dto.dart';
import '../dtos/district_dto.dart';
import '../dtos/ward_dto.dart';
import '../dtos/search_result_dto.dart';

class AdministrativeUnitsApi {
  final String baseUrl;

  // Cache to store province name -> code mapping
  final Map<String, String> _provinceCodeCache = {};

  AdministrativeUnitsApi(this.baseUrl);

  /// Get all provinces
  /// Endpoint: GET /provinces
  Future<List<ProvinceDto>> getProvinces() async {
    try {
      final url = Uri.parse('$baseUrl/provinces');
      print('🌐 HTTP GET: $url');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('🌐 HTTP Response Status: ${response.statusCode}');
      print('🌐 HTTP Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        print('Provinces API Response: $data'); // Debug log

        // Extract provinces array from the response
        final provincesList = data['provinces'] as List<dynamic>? ?? [];

        // Clear and populate the cache
        _provinceCodeCache.clear();

        final provinces = provincesList.whereType<Map<String, dynamic>>().map((
          json,
        ) {
          final dto = ProvinceDto.fromJson(json);
          // Cache the province name -> code mapping
          _provinceCodeCache[dto.name] = dto.code;
          return dto;
        }).toList();

        return provinces;
      } else {
        throw ApiError.serverError(
          message: 'Failed to fetch provinces: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      print('Error fetching provinces: $e');
      if (e is ApiError) rethrow;
      throw ApiError.unknownError(message: 'Error fetching provinces: $e');
    }
  }

  /// Get districts by province
  /// Note: The new API doesn't have districts endpoint
  /// This method now returns an empty list for backward compatibility
  /// Endpoint: N/A (deprecated)
  Future<List<DistrictDto>> getDistricts(String province) async {
    try {
      // The new API structure goes directly from provinces to communes
      // Returning empty list to maintain backward compatibility
      // You may need to refactor the UI to remove district selection
      print('Districts endpoint is not available in the new API');
      return [];
    } catch (e) {
      print('Error fetching districts: $e');
      rethrow;
    }
  }

  /// Get communes (wards) by province
  /// Endpoint: GET /provinces/{provinceCode}/communes
  /// Note: The new API uses communes instead of wards and doesn't have district parameter
  Future<List<WardDto>> getWards(String provinceName, String district) async {
    try {
      // Get province code from cache or use provinceName as fallback
      String provinceCode = _provinceCodeCache[provinceName] ?? provinceName;

      // If cache is empty, try to fetch provinces first
      if (_provinceCodeCache.isEmpty) {
        await getProvinces();
        provinceCode = _provinceCodeCache[provinceName] ?? provinceName;
      }

      // Note: district parameter is ignored in the new API
      final url = Uri.parse('$baseUrl/provinces/$provinceCode/communes');
      print('🌐 HTTP GET: $url');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('🌐 HTTP Response Status: ${response.statusCode}');
      print('🌐 HTTP Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        print('Communes API Response: $data'); // Debug log

        // Extract communes array from the response
        final communesList = data['communes'] as List<dynamic>? ?? [];
        final actualProvinceName =
            communesList.isNotEmpty && communesList[0] is Map<String, dynamic>
            ? (communesList[0]['provinceName'] as String? ?? provinceName)
            : provinceName;

        return communesList.whereType<Map<String, dynamic>>().map((json) {
          final Map<String, dynamic> communeJson = json;
          return WardDto(
            name: communeJson['name'] as String? ?? '',
            code: communeJson['code'] as String? ?? '',
            province:
                communeJson['provinceName'] as String? ?? actualProvinceName,
            district: district, // Keep for backward compatibility
          );
        }).toList();
      } else {
        throw ApiError.serverError(
          message: 'Failed to fetch communes: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      print('Error fetching communes: $e');
      if (e is ApiError) rethrow;
      throw ApiError.unknownError(message: 'Error fetching communes: $e');
    }
  }

  /// Search by old administrative information
  /// Note: This endpoint is not available in the new API
  /// Endpoint: N/A (deprecated)
  @deprecated
  Future<List<SearchResultDto>> searchByOldInfo({
    String? oldProvince,
    String? oldDistrict,
    String? oldWard,
  }) async {
    try {
      // This functionality is not available in the new API
      // Returning empty list to maintain backward compatibility
      print('Search endpoint is not available in the new API');
      return [];
    } catch (e) {
      print('Error searching: $e');
      rethrow;
    }
  }

  /// Get all administrative units (optional endpoint)
  /// Note: This endpoint is not available in the new API
  /// Endpoint: N/A (deprecated)
  @deprecated
  Future<List<dynamic>> getAllAdministrativeUnits() async {
    // This functionality is not available in the new API
    // Returning empty list to maintain backward compatibility
    print(
      'Get all administrative units endpoint is not available in the new API',
    );
    return [];
  }
}

/// Provider for AdministrativeUnitsApi
final administrativeUnitsApiProvider = Provider<AdministrativeUnitsApi>((ref) {
  // Using a specific base URL for this API
  const baseUrl = 'https://production.cas.so/address-kit/2025-07-01';
  return AdministrativeUnitsApi(baseUrl);
});
