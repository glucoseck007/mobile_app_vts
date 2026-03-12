package vn.dktn.vts.service;

import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.dto.user.DriverLicenseRequest;
import vn.dktn.vts.dto.user.DriverLicenseResponse;
import vn.dktn.vts.dto.user.UserProfileDetailResponse;
import vn.dktn.vts.dto.user.UserProfileRequest;
import vn.dktn.vts.dto.vehicle.VehicleResponse;
import vn.dktn.vts.entity.DriverLicense;
import vn.dktn.vts.entity.Role;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.UserProfile;
import vn.dktn.vts.entity.Vehicle;
import vn.dktn.vts.enums.ImageType;
import vn.dktn.vts.exception.ResourceNotFoundException;
import vn.dktn.vts.repository.DriverLicenseRepository;
import vn.dktn.vts.repository.UserProfileRepository;
import vn.dktn.vts.repository.UserRepository;
import vn.dktn.vts.repository.VehicleRepository;
import vn.dktn.vts.repository.RegistrationCenterRepository;

import java.io.IOException;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class UserProfileService {
    private final UserProfileRepository userProfileRepository;
    private final UserRepository userRepository;
    private final DriverLicenseRepository driverLicenseRepository;
    private final S3FileStorageService fileStorageService;
    private final VehicleRepository vehicleRepository;
    private final VehicleService vehicleService;
    private final RegistrationCenterRepository registrationCenterRepository;

    /**
     * Helper method to get current user from SecurityContext
     * Supports both userId (new approach) and email (backward compatibility)
     */
    private User getCurrentUser() {
        String principal = SecurityContextHolder.getContext().getAuthentication().getName();

        // Try to parse as userId first (new approach)
        try {
            Long userId = Long.parseLong(principal);
            return userRepository.findById(userId)
                    .orElseThrow(
                            () -> new ResourceNotFoundException("Không tìm thấy người dùng với userId: " + userId));
        } catch (NumberFormatException e) {
            // If not a number, treat as email (backward compatibility)
            return userRepository.findByEmail(principal)
                    .orElseThrow(
                            () -> new ResourceNotFoundException("Không tìm thấy người dùng với email: " + principal));
        }
    }

    public UserProfileDetailResponse getUserProfile() {
        User user = getCurrentUser();

        final User finalUser = user;
        final Long userId = user.getId();

        UserProfile userProfile = userProfileRepository.findByUserId(userId)
                .orElseGet(() -> {
                    // Auto-create UserProfile if it doesn't exist
                    UserProfile newProfile = UserProfile.builder()
                            .user(finalUser)
                            .build();
                    return userProfileRepository.save(newProfile);
                });

        return mapToUserProfileDetailResponse(userProfile);
    }

    @Transactional
    public UserProfileDetailResponse updateUserProfile(UserProfileRequest request) {
        User user = getCurrentUser();

        Long userId = user.getId();

        UserProfile userProfile = userProfileRepository.findByUserId(userId)
                .orElse(UserProfile.builder()
                        .user(user)
                        .build());

        // Update fields
        userProfile.setFullName(request.getFullName());
        userProfile.setDob(request.getDob());
        userProfile.setPhone(request.getPhone());
        userProfile.setZalo(request.getZalo());

        // Update email in User entity if provided
        if (request.getEmail() != null && !request.getEmail().isEmpty()) {
            // Check if email is different from current email
            if (!request.getEmail().equals(user.getEmail())) {
                // Check if email already exists for another user
                if (userRepository.existsByEmail(request.getEmail())) {
                    throw new IllegalArgumentException("Email đã được sử dụng bởi người dùng khác");
                }
                user.setEmail(request.getEmail());
                userRepository.save(user);
            }
        }

        UserProfile savedUserProfile = userProfileRepository.save(userProfile);
        return mapToUserProfileDetailResponse(savedUserProfile);
    }

    @Transactional
    public DriverLicenseResponse updateDriverLicense(Long licenseId, DriverLicenseRequest request) {
        User user = getCurrentUser();

        Long userId = user.getId();

        UserProfile userProfile = userProfileRepository.findByUserId(userId)
                .orElseThrow(
                        () -> new ResourceNotFoundException("Không tìm thấy thông tin cá nhân với userId: " + userId));

        // Find the specific driver license by ID
        DriverLicense driverLicense = driverLicenseRepository.findById(licenseId)
                .orElseThrow(
                        () -> new ResourceNotFoundException("Không tìm thấy giấy phép lái xe với id: " + licenseId));

        // Verify ownership - the license must belong to this user's profile
        if (!driverLicense.getUserProfile().getId().equals(userProfile.getId())) {
            throw new IllegalArgumentException("Giấy phép lái xe không thuộc về người dùng này");
        }

        // Validate license number uniqueness (exclude current license)
        if (!driverLicense.getLicenseNumber().equals(request.getLicenseNumber())) {
            if (driverLicenseRepository.existsByLicenseNumberAndIdNot(request.getLicenseNumber(), licenseId)) {
                throw new IllegalArgumentException(
                        "Số giấy phép lái xe " + request.getLicenseNumber() + " đã tồn tại trong hệ thống.");
            }
        }

        // Validate expiry date based on license type and class
        validateExpiryDateForLicenseType(request);

        // Check if changing to a type that already exists (excluding current license)
        if (request.getType() != null && !request.getType().equals(driverLicense.getType())) {
            Optional<DriverLicense> existingWithType = driverLicenseRepository
                    .findByUserProfileIdAndType(userProfile.getId(), request.getType());
            if (existingWithType.isPresent() && !existingWithType.get().getId().equals(licenseId)) {
                throw new IllegalArgumentException(
                        "Người dùng đã có giấy phép lái xe loại " + request.getType() + ". Không thể thay đổi loại.");
            }
        }

        driverLicense.setLicenseNumber(request.getLicenseNumber());
        driverLicense.setLicenseClass(request.getLicenseClass());
        driverLicense.setExpiryDate(request.getExpiryDate());
        driverLicense.setIssueDate(request.getIssueDate());
        driverLicense.setIssuedBy(request.getIssuedBy());
        driverLicense.setType(request.getType());

        if (request.getNotifyDays() != null && !request.getNotifyDays().isEmpty()) {
            String notifyDaysStr = request.getNotifyDays().stream()
                    .map(String::valueOf)
                    .collect(Collectors.joining(","));
            driverLicense.setNotifyDays(notifyDaysStr);
        }

        DriverLicense savedDriverLicense = driverLicenseRepository.save(driverLicense);

        return mapToDriverLicenseResponse(savedDriverLicense);
    }

    @Transactional
    public DriverLicenseResponse createDriverLicense(DriverLicenseRequest request) {
        User user = getCurrentUser();

        final User finalUser = user;
        Long userId = user.getId();

        UserProfile userProfile = userProfileRepository.findByUserId(userId)
                .orElseGet(() -> {
                    // Auto-create UserProfile if it doesn't exist
                    UserProfile newProfile = UserProfile.builder()
                            .user(finalUser)
                            .build();
                    return userProfileRepository.save(newProfile);
                });

        // Validate license number uniqueness (must be unique across entire system)
        if (driverLicenseRepository.existsByLicenseNumber(request.getLicenseNumber())) {
            throw new IllegalArgumentException(
                    "Số giấy phép lái xe " + request.getLicenseNumber() + " đã tồn tại trong hệ thống.");
        }

        // Validate expiry date based on license type and class
        validateExpiryDateForLicenseType(request);

        // Check if user already has a license of this type
        Optional<DriverLicense> existingLicense = driverLicenseRepository
                .findByUserProfileIdAndType(userProfile.getId(), request.getType());
        if (existingLicense.isPresent()) {
            throw new IllegalArgumentException(
                    "Người dùng đã có giấy phép lái xe loại " + request.getType()
                            + ". Vui lòng sử dụng chức năng cập nhật.");
        }

        DriverLicense driverLicense = DriverLicense.builder()
                .userProfile(userProfile)
                .licenseNumber(request.getLicenseNumber())
                .licenseClass(request.getLicenseClass())
                .expiryDate(request.getExpiryDate())
                .issueDate(request.getIssueDate())
                .issuedBy(request.getIssuedBy())
                .type(request.getType())
                .build();

        if (request.getNotifyDays() != null && !request.getNotifyDays().isEmpty()) {
            String notifyDaysStr = request.getNotifyDays().stream()
                    .map(String::valueOf)
                    .collect(Collectors.joining(","));
            driverLicense.setNotifyDays(notifyDaysStr);
        }

        DriverLicense savedDriverLicense = driverLicenseRepository.save(driverLicense);
        userProfile.getDriverLicenses().add(savedDriverLicense);

        return mapToDriverLicenseResponse(savedDriverLicense);
    }

    /**
     * Validate expiry date based on license type and class.
     * Business rule:
     * - Motorbike licenses (A1, A, A2) are valid forever → expiryDate can be NULL
     * - Other licenses require expiryDate
     */
    private void validateExpiryDateForLicenseType(DriverLicenseRequest request) {
        // Motorbike license classes that are valid forever
        final List<String> MOTORBIKE_FOREVER_CLASSES = Arrays.asList("A1", "A", "A2");

        boolean isMotorbikeLicense = request.getType() == vn.dktn.vts.enums.LicenseType.MOTORBIKE;
        boolean isForeverClass = request.getLicenseClass() != null &&
                MOTORBIKE_FOREVER_CLASSES.contains(request.getLicenseClass().toUpperCase());

        // If it's NOT a motorbike forever-valid license, expiryDate is required
        if (!isMotorbikeLicense || !isForeverClass) {
            if (request.getExpiryDate() == null) {
                throw new IllegalArgumentException(
                        "Ngày hết hạn là bắt buộc cho loại giấy phép lái xe này (" +
                                request.getType() + " - " + request.getLicenseClass() + ")");
            }
        }
        // For motorbike A1/A/A2, expiryDate can be null (valid forever)
    }

    @Transactional
    public void deleteDriverLicense(Long licenseId) {
        User user = getCurrentUser();

        Long userId = user.getId();

        UserProfile userProfile = userProfileRepository.findByUserId(userId)
                .orElseThrow(
                        () -> new ResourceNotFoundException("Không tìm thấy thông tin cá nhân với userId: " + userId));

        DriverLicense driverLicense = driverLicenseRepository.findById(licenseId)
                .orElseThrow(
                        () -> new ResourceNotFoundException("Không tìm thấy giấy phép lái xe với id: " + licenseId));

        // Verify ownership
        if (!driverLicense.getUserProfile().getId().equals(userProfile.getId())) {
            throw new IllegalArgumentException("Giấy phép lái xe không thuộc về người dùng này");
        }

        // Delete images from S3 if they exist
        if (driverLicense.getFrontImageUrl() != null && !driverLicense.getFrontImageUrl().isEmpty()) {
            try {
                fileStorageService.deleteFile(driverLicense.getFrontImageUrl());
            } catch (Exception e) {
                System.err.println("Không thể xóa ảnh mặt trước: " + e.getMessage());
            }
        }
        if (driverLicense.getBackImageUrl() != null && !driverLicense.getBackImageUrl().isEmpty()) {
            try {
                fileStorageService.deleteFile(driverLicense.getBackImageUrl());
            } catch (Exception e) {
                System.err.println("Không thể xóa ảnh mặt sau: " + e.getMessage());
            }
        }

        driverLicenseRepository.delete(driverLicense);
    }

    @Transactional
    public DriverLicenseResponse uploadDriverLicenseImage(Long licenseId, MultipartFile file, ImageType imageType)
            throws IOException {
        User user = getCurrentUser();

        Long userId = user.getId();

        UserProfile userProfile = userProfileRepository.findByUserId(userId)
                .orElseThrow(
                        () -> new ResourceNotFoundException("Không tìm thấy thông tin cá nhân với userId: " + userId));

        DriverLicense driverLicense = driverLicenseRepository.findById(licenseId)
                .orElseThrow(
                        () -> new ResourceNotFoundException("Không tìm thấy giấy phép lái xe với id: " + licenseId));

        // Verify ownership
        if (!driverLicense.getUserProfile().getId().equals(userProfile.getId())) {
            throw new IllegalArgumentException("Giấy phép lái xe không thuộc về người dùng này");
        }

        // Handle based on image type
        if (imageType == ImageType.FRONT) {
            // Delete old front image if exists
            if (driverLicense.getFrontImageUrl() != null && !driverLicense.getFrontImageUrl().isEmpty()) {
                try {
                    fileStorageService.deleteFile(driverLicense.getFrontImageUrl());
                } catch (Exception e) {
                    System.err.println("Không thể xóa ảnh cũ: " + e.getMessage());
                }
            }
            String fileUrl = fileStorageService.uploadFile(file, "driver-license/front", "vantaiso");
            driverLicense.setFrontImageUrl(fileUrl);
        } else {
            // Delete old back image if exists
            if (driverLicense.getBackImageUrl() != null && !driverLicense.getBackImageUrl().isEmpty()) {
                try {
                    fileStorageService.deleteFile(driverLicense.getBackImageUrl());
                } catch (Exception e) {
                    System.err.println("Không thể xóa ảnh cũ: " + e.getMessage());
                }
            }
            String fileUrl = fileStorageService.uploadFile(file, "driver-license/back", "vantaiso");
            driverLicense.setBackImageUrl(fileUrl);
        }

        DriverLicense savedDriverLicense = driverLicenseRepository.save(driverLicense);
        return mapToDriverLicenseResponse(savedDriverLicense);
    }

    private UserProfileDetailResponse mapToUserProfileDetailResponse(UserProfile userProfile) {
        User user = userProfile.getUser();

        // Get vehicles based on role
        List<VehicleResponse> vehicles = getVehiclesForUser(user);

        // Get role display name
        String roleDisplayName = getRoleDisplayName(user.getRole().getName());

        // Map driver licenses to responses
        List<DriverLicenseResponse> driverLicenseResponses = userProfile.getDriverLicenses().stream()
                .map(this::mapToDriverLicenseResponse)
                .collect(Collectors.toList());

        UserProfileDetailResponse.UserProfileDetailResponseBuilder builder = UserProfileDetailResponse.builder()
                .id(userProfile.getId())
                .fullName(userProfile.getFullName())
                .nickname(userProfile.getUsername())
                .dob(userProfile.getDob())
                .phone(userProfile.getPhone())
                .email(user.getEmail())
                .zalo(userProfile.getZalo())
                // Driver licenses
                .driverLicenses(driverLicenseResponses)
                // Premium subscription information
                .isPremium(user.isPremium())
                .premiumExpiryDate(user.getPremiumExpiryDate())
                .remainingPremiumDays(calculateRemainingPremiumDays(user))
                // Role information
                .role(user.getRole().getName().name())
                .roleDisplayName(roleDisplayName)
                // Vehicles
                .vehicles(vehicles);

        // Add registration center info if staff
        if (user.getRole().getName() == Role.RoleName.ROLE_REGISTRATION_STAFF
                && userProfile.getRegistrationCenter() != null) {
            builder.centerId(userProfile.getRegistrationCenter().getId())
                    .centerName(userProfile.getRegistrationCenter().getName());
        }

        return builder.build();
    }

    /**
     * Get vehicles for user based on their role
     * - Admin: all vehicles
     * - Registration Staff: all vehicles from their center
     * - Regular users: their own vehicles
     */
    private List<VehicleResponse> getVehiclesForUser(User user) {
        Role.RoleName roleName = user.getRole().getName();

        if (roleName == Role.RoleName.ROLE_ADMIN) {
            // Admin can see all vehicles
            return vehicleRepository.findAll().stream()
                    .map(vehicleService::mapToVehicleResponseWithRelatedIds)
                    .collect(Collectors.toList());
        } else if (roleName == Role.RoleName.ROLE_REGISTRATION_STAFF) {
            // Registration staff can see all vehicles from their center
            UserProfile profile = userProfileRepository.findByUser(user).orElse(null);
            if (profile != null && profile.getRegistrationCenter() != null) {
                // Get all vehicles registered at this center
                return vehicleRepository.findByRegistrationCenterId(profile.getRegistrationCenter().getId())
                        .stream()
                        .map(vehicleService::mapToVehicleResponseWithRelatedIds)
                        .collect(Collectors.toList());
            }
            return List.of();
        } else {
            // Regular users see their own vehicles
            return vehicleRepository.findByUserOrderByCreatedAtDesc(user).stream()
                    .map(vehicleService::mapToVehicleResponseWithRelatedIds)
                    .collect(Collectors.toList());
        }
    }

    /**
     * Get display name for role
     */
    private String getRoleDisplayName(Role.RoleName roleName) {
        switch (roleName) {
            case ROLE_USER:
                return "Người dùng";
            case ROLE_ADMIN:
                return "Quản trị viên";
            case ROLE_MODERATOR:
                return "Điều hành viên";
            case ROLE_REGISTRATION_STAFF:
                return "Nhân viên đăng kiểm";
            case ROLE_ENTERPRISE_USER:
                return "Doanh nghiệp";
            default:
                return roleName.name();
        }
    }

    private Long calculateRemainingPremiumDays(User user) {
        if (!user.isPremium() || user.getPremiumExpiryDate() == null) {
            return 0L;
        }
        long days = java.time.temporal.ChronoUnit.DAYS.between(
                java.time.LocalDateTime.now(), user.getPremiumExpiryDate());
        return Math.max(0, days);
    }

    /**
     * Update FCM token for push notifications
     */
    @Transactional
    public void updateFcmToken(String fcmToken) {
        User user = getCurrentUser();
        log.info(">>> FCM TOKEN: Updating token for user ID: {}", user.getId());
        log.info(">>> FCM TOKEN: Old token: {}", user.getFcmToken() != null ? user.getFcmToken().substring(0, Math.min(30, user.getFcmToken().length())) + "..." : "NULL");
        user.setFcmToken(fcmToken);
        userRepository.save(user);
        log.info(">>> FCM TOKEN: New token saved successfully for user ID: {}", user.getId());
    }

    private DriverLicenseResponse mapToDriverLicenseResponse(DriverLicense driverLicense) {
        List<Integer> notifyDays = null;
        if (driverLicense.getNotifyDays() != null && !driverLicense.getNotifyDays().isEmpty()) {
            notifyDays = Arrays.stream(driverLicense.getNotifyDays().split(","))
                    .map(Integer::parseInt)
                    .collect(Collectors.toList());
        }

        return DriverLicenseResponse.builder()
                .id(driverLicense.getId())
                .licenseNumber(driverLicense.getLicenseNumber())
                .licenseClass(driverLicense.getLicenseClass())
                .expiryDate(driverLicense.getExpiryDate())
                .issueDate(driverLicense.getIssueDate())
                .issuedBy(driverLicense.getIssuedBy())
                .frontImageUrl(driverLicense.getFrontImageUrl())
                .backImageUrl(driverLicense.getBackImageUrl())
                .notifyDays(notifyDays)
                .type(driverLicense.getType())
                .build();
    }
}
