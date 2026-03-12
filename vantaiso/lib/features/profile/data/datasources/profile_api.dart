import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/http_client.dart';
import '../../../../core/data/dtos/api_response_dto.dart';
import '../dtos/profile_response_dto.dart';
import '../dtos/driver_license_request_dto.dart';

class ProfileApi {
  final HttpClient httpClient;

  ProfileApi(this.httpClient);

  Future<ProfileResponseDto> getProfile() async {
    final response = await httpClient.get('/profile');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to ProfileResponseDto
    return ProfileResponseDto.fromJson(apiResponse.data ?? {});
  }

  Future<ProfileResponseDto> updateProfile(
    Map<String, dynamic> profileData,
  ) async {
    final response = await httpClient.put('/profile', body: profileData);

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to ProfileResponseDto
    return ProfileResponseDto.fromJson(apiResponse.data ?? {});
  }

  Future<ProfileResponseDto> updateDriverLicense(
    int licenseId,
    Map<String, dynamic> licenseData,
  ) async {
    final response = await httpClient.put(
      '/profile/driver-license/$licenseId',
      body: licenseData,
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to ProfileResponseDto
    return ProfileResponseDto.fromJson(apiResponse.data ?? {});
  }

  Future<ProfileResponseDto> createOrUpdateDriverLicense(
    DriverLicenseRequestDto driverLicenseData, {
    bool isUpdate = false,
  }) async {
    print(
      '🔵 ProfileApi.createOrUpdateDriverLicense called (isUpdate: $isUpdate)',
    );

    // Create the request object as expected by the API
    final requestData = {
      'licenseNumber': driverLicenseData.licenseNumber,
      'licenseClass': driverLicenseData.licenseClass,
      'type': driverLicenseData.type,
      'issueDate': driverLicenseData.issueDate,
      'expiryDate': driverLicenseData.expiryDate,
      'issuedBy': driverLicenseData.issuedBy,
      'notifyDays': driverLicenseData.notifyDays,
    };

    print('📦 Request data: ${jsonEncode(requestData)}');

    final fields = {'request': jsonEncode(requestData)};
    final filesBytes = <String, List<int>>{};

    // Add images as bytes if provided
    if (driverLicenseData.front != null) {
      print('🖼️ Decoding front image from base64...');
      final frontBytes = base64Decode(driverLicenseData.front!);
      filesBytes['front'] = frontBytes;
      print('✅ Front image decoded (${frontBytes.length} bytes)');
    } else {
      print('⚠️ Warning: No front image provided');
    }

    if (driverLicenseData.back != null) {
      print('🖼️ Decoding back image from base64...');
      final backBytes = base64Decode(driverLicenseData.back!);
      filesBytes['back'] = backBytes;
      print('✅ Back image decoded (${backBytes.length} bytes)');
    } else {
      print('ℹ️ Info: No back image provided');
    }

    print('📤 Sending multipart request with ${filesBytes.length} file(s)...');
    print('📝 Files to send: ${filesBytes.keys.join(', ')}');

    // Backend only supports POST for `/profile/driver-license` (create).
    // Updates must use `/profile/driver-license/{id}`.
    final response = await httpClient.postMultipartWithBytes(
      '/profile/driver-license',
      fields,
      filesBytes: filesBytes,
    );

    print('📥 Response received');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Extract the data and convert to ProfileResponseDto
    return ProfileResponseDto.fromJson(apiResponse.data ?? {});
  }

  Future<ProfileResponseDto> updateDriverLicenseWithImages(
    int licenseId,
    DriverLicenseRequestDto driverLicenseData,
  ) async {
    // Mirror create payload, but send it to `/profile/driver-license/{id}` via PUT.
    final requestData = {
      'licenseNumber': driverLicenseData.licenseNumber,
      'licenseClass': driverLicenseData.licenseClass,
      'type': driverLicenseData.type,
      'issueDate': driverLicenseData.issueDate,
      'expiryDate': driverLicenseData.expiryDate,
      'issuedBy': driverLicenseData.issuedBy,
      'notifyDays': driverLicenseData.notifyDays,
    };

    final fields = {'request': jsonEncode(requestData)};
    final filesBytes = <String, List<int>>{};

    if (driverLicenseData.front != null) {
      filesBytes['front'] = base64Decode(driverLicenseData.front!);
    }
    if (driverLicenseData.back != null) {
      filesBytes['back'] = base64Decode(driverLicenseData.back!);
    }

    final response = await httpClient.putMultipartWithBytes(
      '/profile/driver-license/$licenseId',
      fields,
      filesBytes: filesBytes,
    );

    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    return ProfileResponseDto.fromJson(apiResponse.data ?? {});
  }

  Future<String> uploadLicenseImage(
    int licenseId,
    String filePath,
    String imageType,
  ) async {
    final file = File(filePath);

    final response = await httpClient.putMultipart(
      '/profile/driver-license/$licenseId/upload-image',
      {'type': imageType}, // 'front' or 'back'
      files: {'image': file},
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    // Return the image URL
    return apiResponse.data?['imageUrl'] as String? ?? '';
  }

  Future<String> uploadLicenseImageBytes(
    int licenseId,
    List<int> bytes,
    String imageType,
  ) async {
    final response = await httpClient.putMultipartWithBytes(
      '/profile/driver-license/$licenseId/upload-image',
      {'type': imageType},
      filesBytes: {'image': bytes},
    );

    final apiResponse = ApiResponseDto<Map<String, dynamic>>.fromJson(
      response,
      (json) => json as Map<String, dynamic>,
    );

    return apiResponse.data?['imageUrl'] as String? ?? '';
  }
}

final profileApiProvider = Provider<ProfileApi>((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return ProfileApi(httpClient);
});
