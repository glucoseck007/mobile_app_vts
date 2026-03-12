import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/api_error.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/dtos/driver_license_request_dto.dart';
import '../entities/profile.dart';

class UpdateProfileUsecase {
  final ProfileRepository repository;

  UpdateProfileUsecase(this.repository);

  Future<Either<ApiError, Profile>> execute({
    required String fullName,
    String? nickname,
    String? username,
    String? email,
    required String dob,
    String? phone,
    String? zalo,
  }) async {
    try {
      final profile = await repository.updateProfile(
        fullName: fullName,
        nickname: nickname,
        username: username,
        email: email,
        dob: dob,
        phone: phone,
        zalo: zalo,
      );
      return Right(profile);
    } catch (e) {
      // Handle errors similar to other usecases
      if (e is ApiError) {
        return Left(e);
      }
      return Left(ApiError.unknownError(message: e.toString()));
    }
  }

  Future<Either<ApiError, Profile>> updateDriverLicense({
    required int licenseId,
    required String licenseNumber,
    required String licenseClass,
    required String expiryDate,
    required String issueDate,
    required String issuedBy,
    String? frontImageUrl,
    String? backImageUrl,
  }) async {
    try {
      final profile = await repository.updateDriverLicense(
        licenseId: licenseId,
        licenseNumber: licenseNumber,
        licenseClass: licenseClass,
        expiryDate: expiryDate,
        issueDate: issueDate,
        issuedBy: issuedBy,
        frontImageUrl: frontImageUrl,
        backImageUrl: backImageUrl,
      );
      return Right(profile);
    } catch (e) {
      // Handle errors similar to other usecases
      if (e is ApiError) {
        return Left(e);
      }
      return Left(ApiError.unknownError(message: e.toString()));
    }
  }

  Future<Either<ApiError, Profile>> createOrUpdateDriverLicense(
    DriverLicenseRequestDto driverLicenseRequest, {
    bool isUpdate = false,
  }) async {
    try {
      final profile = await repository.createOrUpdateDriverLicense(
        driverLicenseRequest,
        isUpdate: isUpdate,
      );
      return Right(profile);
    } catch (e) {
      // Handle errors similar to other usecases
      if (e is ApiError) {
        return Left(e);
      }
      return Left(ApiError.unknownError(message: e.toString()));
    }
  }

  Future<Either<ApiError, String>> uploadLicenseImage(
    int licenseId,
    String filePath,
    String imageType,
  ) async {
    try {
      final imageUrl = await repository.uploadLicenseImage(
        licenseId,
        filePath,
        imageType,
      );
      return Right(imageUrl);
    } catch (e) {
      // Handle errors similar to other usecases
      if (e is ApiError) {
        return Left(e);
      }
      return Left(ApiError.unknownError(message: e.toString()));
    }
  }

  Future<Either<ApiError, Profile>> updateDriverLicenseWithImages(
    int licenseId,
    DriverLicenseRequestDto driverLicenseRequest,
  ) async {
    try {
      final profile = await repository.updateDriverLicenseWithImages(
        licenseId,
        driverLicenseRequest,
      );
      return Right(profile);
    } catch (e) {
      if (e is ApiError) {
        return Left(e);
      }
      return Left(ApiError.unknownError(message: e.toString()));
    }
  }

  Future<Either<ApiError, String>> uploadLicenseImageBytes(
    int licenseId,
    List<int> bytes,
    String imageType,
  ) async {
    try {
      final imageUrl = await repository.uploadLicenseImageBytes(
        licenseId,
        bytes,
        imageType,
      );
      return Right(imageUrl);
    } catch (e) {
      if (e is ApiError) {
        return Left(e);
      }
      return Left(ApiError.unknownError(message: e.toString()));
    }
  }
}

final updateProfileUsecaseProvider = Provider<UpdateProfileUsecase>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return UpdateProfileUsecase(repository);
});
