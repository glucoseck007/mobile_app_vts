import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/error/api_error.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/usecases/get_profile.dart';
import '../../domain/usecases/update_profile.dart';
import '../../domain/entities/profile.dart';
import '../../data/dtos/driver_license_request_dto.dart';
import '../../../notifications/data/services/notification_integration_service.dart';

class ProfileState {
  final Profile? profile;
  final bool isLoading;
  final bool isUpdating;
  final String? errorMessage;
  final bool hasError;

  const ProfileState({
    this.profile,
    this.isLoading = false,
    this.isUpdating = false,
    this.errorMessage,
    this.hasError = false,
  });

  ProfileState copyWith({
    Profile? profile,
    bool? isLoading,
    bool? isUpdating,
    String? errorMessage,
    bool? hasError,
    bool clearError = false,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasError: clearError ? false : (hasError ?? this.hasError),
    );
  }
}

class ProfileController extends StateNotifier<ProfileState> {
  final GetProfileUsecase getProfileUsecase;
  final UpdateProfileUsecase updateProfileUsecase;

  ProfileController(this.getProfileUsecase, this.updateProfileUsecase)
    : super(const ProfileState());

  Future<void> loadProfile() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await getProfileUsecase.execute();

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          hasError: true,
          errorMessage: failure.toString(),
        );
      },
      (profile) {
        state = state.copyWith(isLoading: false, profile: profile);
      },
    );
  }

  /// Silently refreshes profile data in the background.
  /// Returns `true` on success, `false` on failure.
  Future<bool> refreshProfile() async {
    // Show a subtle loading signal without a full-screen loader
    state = state.copyWith(isLoading: true);

    final result = await getProfileUsecase.execute();

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          hasError: true,
          errorMessage: failure.toString(),
        );
        return false;
      },
      (profile) {
        state = state.copyWith(isLoading: false, profile: profile);
        return true;
      },
    );
  }

  Future<bool> updateProfile({
    required String fullName,
    String? nickname,
    String? username,
    String? email,
    required String dob,
    String? phone,
    String? zalo,
  }) async {
    state = state.copyWith(isUpdating: true, clearError: true);

    final result = await updateProfileUsecase.execute(
      fullName: fullName,
      nickname: nickname,
      username: username,
      email: email,
      dob: dob,
      phone: phone,
      zalo: zalo,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isUpdating: false,
          hasError: true,
          errorMessage: failure.toString(),
        );
        return false;
      },
      (profile) {
        state = state.copyWith(isUpdating: false, profile: profile);
        return true;
      },
    );
  }

  Future<bool> updateDriverLicense({
    required int licenseId,
    required String licenseNumber,
    required String licenseClass,
    required String expiryDate,
    required String issueDate,
    required String issuedBy,
    String? frontImageUrl,
    String? backImageUrl,
  }) async {
    state = state.copyWith(isUpdating: true, clearError: true);

    final result = await updateProfileUsecase.updateDriverLicense(
      licenseId: licenseId,
      licenseNumber: licenseNumber,
      licenseClass: licenseClass,
      expiryDate: expiryDate,
      issueDate: issueDate,
      issuedBy: issuedBy,
      frontImageUrl: frontImageUrl,
      backImageUrl: backImageUrl,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isUpdating: false,
          hasError: true,
          errorMessage: failure.toString(),
        );
        return false;
      },
      (profile) {
        state = state.copyWith(isUpdating: false, profile: profile);
        return true;
      },
    );
  }

  /// Create or update a driver license.
  ///
  /// [isUpdate]:
  ///   - `true`  → force update (PUT) the existing license
  ///   - `false` → force create (POST) a new license
  ///   - `null`  → auto-detect: update if a license already exists, otherwise create
  Future<bool> createOrUpdateDriverLicense(
    DriverLicenseRequestDto driverLicenseRequest, {
    bool? isUpdate,
  }) async {
    state = state.copyWith(isUpdating: true, clearError: true);

    // Backend endpoint `/profile/driver-license` only supports POST (create) and enforces 1 license/profile.
    // For updates we must use `/profile/driver-license/{id}` and upload images separately.
    if (state.profile == null) {
      await refreshProfile();
    }

    final existing = state.profile?.driverLicenses.isNotEmpty == true
        ? state.profile!.driverLicenses.last
        : null;

    // When isUpdate is explicitly false, always create (POST).
    // When isUpdate is explicitly true, always update (PUT).
    // When isUpdate is null, auto-detect based on existing license.
    final shouldUpdate = isUpdate ?? (existing != null);

    final result = shouldUpdate && existing != null
        ? await _updateDriverLicenseFromRequest(
            existing.id,
            driverLicenseRequest,
          )
        : await updateProfileUsecase.createOrUpdateDriverLicense(
            driverLicenseRequest,
            isUpdate: false,
          );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isUpdating: false,
          hasError: true,
          errorMessage: failure.toString(),
        );
        return false;
      },
      (profile) {
        state = state.copyWith(isUpdating: false, profile: profile);

        // Schedule notifications for all updated licenses
        try {
          if (profile.driverLicenses.isNotEmpty) {
            final integrationService = NotificationIntegrationService();
            // Schedule notification for the most recently updated license (last in list)
            final latestLicense = profile.driverLicenses.last;
            integrationService.onLicenseUpdated(
              licenseId: latestLicense.id,
              licenseNumber: latestLicense.licenseNumber,
              expiryDate: latestLicense.expiryDate,
              notifyDays: latestLicense.notifyDays,
            );
          }
        } catch (notificationError) {
          // Log notification error but don't fail the license update
          AppLogger.w(
            'Failed to schedule notifications for driver license: $notificationError',
          );
        }

        return true;
      },
    );
  }

  Future<Either<ApiError, Profile>> _updateDriverLicenseFromRequest(
    int licenseId,
    DriverLicenseRequestDto req,
  ) async {
    return await updateProfileUsecase.updateDriverLicenseWithImages(
      licenseId,
      req,
    );
  }

  Future<String?> uploadLicenseImage(
    int licenseId,
    String filePath,
    String imageType,
  ) async {
    final result = await updateProfileUsecase.uploadLicenseImage(
      licenseId,
      filePath,
      imageType,
    );

    return result.fold((failure) {
      state = state.copyWith(hasError: true, errorMessage: failure.toString());
      return null;
    }, (imageUrl) => imageUrl);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final profileControllerProvider =
    StateNotifierProvider<ProfileController, ProfileState>((ref) {
      final getProfileUsecase = ref.watch(getProfileUsecaseProvider);
      final updateProfileUsecase = ref.watch(updateProfileUsecaseProvider);
      return ProfileController(getProfileUsecase, updateProfileUsecase);
    });
