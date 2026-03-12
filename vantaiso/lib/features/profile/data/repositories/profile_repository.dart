import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../datasources/profile_api.dart';
import '../dtos/profile_response_dto.dart';
import '../dtos/driver_license_request_dto.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/driver_license.dart';

class ProfileRepository {
  final ProfileApi api;

  ProfileRepository(this.api);

  Future<Profile> getProfile() async {
    final profileDto = await api.getProfile();
    return _mapDtoToDomain(profileDto);
  }

  Future<Profile> updateProfile({
    required String fullName,
    String? nickname,
    String? username,
    String? email,
    required String dob,
    String? phone,
    String? zalo,
  }) async {
    final profileData = {
      'fullName': fullName,
      'nickname': nickname,
      'username': username,
      'email': email,
      'dob': dob,
      'phone': phone,
      'zalo': zalo,
    };

    // Remove null values from the request
    profileData.removeWhere((key, value) => value == null);

    final profileDto = await api.updateProfile(profileData);
    return _mapDtoToDomain(profileDto);
  }

  Future<Profile> updateDriverLicense({
    required int licenseId,
    required String licenseNumber,
    required String licenseClass,
    required String expiryDate,
    required String issueDate,
    required String issuedBy,
    String? frontImageUrl,
    String? backImageUrl,
  }) async {
    final licenseData = <String, dynamic>{
      'licenseNumber': licenseNumber,
      'licenseClass': licenseClass,
      'expiryDate': expiryDate,
      'issueDate': issueDate,
      'issuedBy': issuedBy,
    };

    if (frontImageUrl != null) {
      licenseData['frontImageUrl'] = frontImageUrl;
    }
    if (backImageUrl != null) {
      licenseData['backImageUrl'] = backImageUrl;
    }

    final profileDto = await api.updateDriverLicense(licenseId, licenseData);
    return _mapDtoToDomain(profileDto);
  }

  Future<Profile> createOrUpdateDriverLicense(
    DriverLicenseRequestDto driverLicenseRequest, {
    bool isUpdate = false,
  }) async {
    final profileDto = await api.createOrUpdateDriverLicense(
      driverLicenseRequest,
      isUpdate: isUpdate,
    );
    return _mapDtoToDomain(profileDto);
  }

  Future<Profile> updateDriverLicenseWithImages(
    int licenseId,
    DriverLicenseRequestDto driverLicenseRequest,
  ) async {
    final profileDto = await api.updateDriverLicenseWithImages(
      licenseId,
      driverLicenseRequest,
    );
    return _mapDtoToDomain(profileDto);
  }

  Future<String> uploadLicenseImage(
    int licenseId,
    String filePath,
    String imageType,
  ) async {
    return await api.uploadLicenseImage(licenseId, filePath, imageType);
  }

  Future<String> uploadLicenseImageBytes(
    int licenseId,
    List<int> bytes,
    String imageType,
  ) async {
    return await api.uploadLicenseImageBytes(licenseId, bytes, imageType);
  }

  Profile _mapDtoToDomain(ProfileResponseDto dto) {
    return Profile(
      id: dto.id,
      fullName: dto.fullName,
      nickname: dto.nickname,
      dob: dto.dob, // Keep as string to match the entity
      phone: dto.phone,
      email: dto.email,
      zalo: dto.zalo,
      driverLicenses: dto.driverLicenses
          .map((dto) => _mapDriverLicenseDtoToDomain(dto))
          .toList(),
    );
  }

  DriverLicense _mapDriverLicenseDtoToDomain(DriverLicenseDto dto) {
    return DriverLicense(
      id: dto.id,
      licenseNumber: dto.licenseNumber,
      licenseClass: dto.licenseClass,
      expiryDate: DateTime.tryParse(dto.expiryDate) ?? DateTime.now(),
      issueDate: DateTime.tryParse(dto.issueDate) ?? DateTime.now(),
      issuedBy: dto.issuedBy,
      frontImageUrl: dto.frontImageUrl,
      backImageUrl: dto.backImageUrl,
      notifyDays: dto.notifyDays,
      type: dto.type,
    );
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final api = ref.watch(profileApiProvider);
  return ProfileRepository(api);
});
