package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.dto.user.DriverLicenseResponse;
import vn.dktn.vts.dto.user.UserCreateRequest;
import vn.dktn.vts.dto.user.UserResponse;
import vn.dktn.vts.dto.user.UserUpdateRequest;
import vn.dktn.vts.entity.DriverLicense;
import vn.dktn.vts.entity.Role;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.UserProfile;
import vn.dktn.vts.exception.ResourceNotFoundException;
import vn.dktn.vts.exception.BadRequestException;
import vn.dktn.vts.repository.DriverLicenseRepository;
import vn.dktn.vts.repository.RoleRepository;
import vn.dktn.vts.repository.UserProfileRepository;
import vn.dktn.vts.repository.UserRepository;
import vn.dktn.vts.repository.RegistrationCenterRepository;
import vn.dktn.vts.entity.RegistrationCenter;

import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class UserManagementService {

    private final UserRepository userRepository;
    private final UserProfileRepository userProfileRepository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;
    private final RegistrationCenterRepository registrationCenterRepository;
    private final DriverLicenseRepository driverLicenseRepository;

    /**
     * Lấy danh sách tất cả người dùng
     */
    public List<UserResponse> getAllUsers() {
        return getAllUsers(null, null, null);
    }

    /**
     * Lấy danh sách tất cả người dùng với bộ lọc
     */
    public List<UserResponse> getAllUsers(String search, String role, Boolean isActive) {
        log.info("Fetching all users with filters - search: {}, role: {}, isActive: {}", search, role, isActive);
        List<User> users = userRepository.findAll();

        return users.stream()
                .filter(user -> matchesFilters(user, search, role, isActive))
                .map(this::convertToUserResponse)
                .collect(Collectors.toList());
    }

    /**
     * Lấy danh sách người dùng với phân trang
     */
    public Page<UserResponse> getAllUsers(Pageable pageable) {
        return getAllUsers(pageable, null, null, null);
    }

    /**
     * Lấy danh sách người dùng với phân trang và bộ lọc
     */
    public Page<UserResponse> getAllUsers(Pageable pageable, String search, String role, Boolean isActive) {
        log.info("Fetching users with pagination and filters: {}, search: {}, role: {}, isActive: {}",
                pageable, search, role, isActive);

        // If no filters, use simple pagination
        if (search == null && role == null && isActive == null) {
            Page<User> users = userRepository.findAll(pageable);
            return users.map(this::convertToUserResponse);
        }

        // With filters, fetch all and filter in memory (could be optimized with custom
        // query)
        List<User> allUsers = userRepository.findAll();
        List<UserResponse> filteredUsers = allUsers.stream()
                .filter(user -> matchesFilters(user, search, role, isActive))
                .map(this::convertToUserResponse)
                .collect(Collectors.toList());

        // Manual pagination
        int start = (int) pageable.getOffset();
        int end = Math.min(start + pageable.getPageSize(), filteredUsers.size());

        if (start > filteredUsers.size()) {
            return new org.springframework.data.domain.PageImpl<>(
                    List.of(), pageable, filteredUsers.size());
        }

        List<UserResponse> pageContent = filteredUsers.subList(start, end);
        return new org.springframework.data.domain.PageImpl<>(pageContent, pageable, filteredUsers.size());
    }

    /**
     * Helper method to check if user matches filter criteria
     */
    private boolean matchesFilters(User user, String search, String role, Boolean isActive) {
        // Check isActive filter
        if (isActive != null && user.isActive() != isActive) {
            return false;
        }

        // Check role filter
        if (role != null && !role.isEmpty()) {
            if (!user.getRole().getName().name().equalsIgnoreCase(role)) {
                return false;
            }
        }

        // Check search filter (email, fullName, phone)
        if (search != null && !search.isEmpty()) {
            String searchLower = search.toLowerCase();
            UserProfile profile = userProfileRepository.findByUser(user).orElse(null);

            boolean emailMatch = user.getEmail() != null &&
                    user.getEmail().toLowerCase().contains(searchLower);
            boolean fullNameMatch = profile != null && profile.getFullName() != null &&
                    profile.getFullName().toLowerCase().contains(searchLower);
            boolean phoneMatch = profile != null && profile.getPhone() != null &&
                    profile.getPhone().toLowerCase().contains(searchLower);

            if (!emailMatch && !fullNameMatch && !phoneMatch) {
                return false;
            }
        }

        return true;
    }

    /**
     * Lấy thông tin người dùng theo ID
     */
    public UserResponse getUserById(Long userId) {
        log.info("Fetching user by ID: {}", userId);
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng với ID: " + userId));
        return convertToUserResponse(user);
    }

    /**
     * Tạo người dùng mới
     */
    @Transactional
    public UserResponse createUser(UserCreateRequest request) {
        log.info("Creating new user with email: {}, username: {}, phone: {}",
                request.getEmail(), request.getUsername(), request.getPhone());

        // Validate cross-field uniqueness for all provided identifiers
        // Email must not match any existing email, username, or phone
        if (isNotEmpty(request.getEmail())) {
            String email = request.getEmail().trim();
            if (userRepository.existsByEmail(email)) {
                throw new BadRequestException("Email đã tồn tại: " + email);
            }
            if (userRepository.existsByUsername(email)) {
                throw new BadRequestException("Email này đã được sử dụng làm tên đăng nhập: " + email);
            }
            if (userRepository.existsByPhone(email)) {
                throw new BadRequestException("Email này đã được sử dụng làm số điện thoại: " + email);
            }
        }

        // Username must not match any existing email, username, or phone
        if (isNotEmpty(request.getUsername())) {
            String username = request.getUsername().trim();
            if (userRepository.existsByEmail(username)) {
                throw new BadRequestException("Tên đăng nhập này đã được sử dụng làm email: " + username);
            }
            if (userRepository.existsByUsername(username)) {
                throw new BadRequestException("Tên đăng nhập đã tồn tại: " + username);
            }
            if (userRepository.existsByPhone(username)) {
                throw new BadRequestException("Tên đăng nhập này đã được sử dụng làm số điện thoại: " + username);
            }
        }

        // Phone must not match any existing email, username, or phone
        if (isNotEmpty(request.getPhone())) {
            String phone = request.getPhone().trim();
            if (userRepository.existsByEmail(phone)) {
                throw new BadRequestException("Số điện thoại này đã được sử dụng làm email: " + phone);
            }
            if (userRepository.existsByUsername(phone)) {
                throw new BadRequestException("Số điện thoại này đã được sử dụng làm tên đăng nhập: " + phone);
            }
            if (userRepository.existsByPhone(phone)) {
                throw new BadRequestException("Số điện thoại đã tồn tại: " + phone);
            }
        }

        // Kiểm tra role có tồn tại
        Role role = roleRepository.findById(request.getRoleId())
                .orElseThrow(() -> new ResourceNotFoundException("Role không tồn tại với ID: " + request.getRoleId()));

        // Validate centerId based on role
        if (role.getName().equals(vn.dktn.vts.entity.Role.RoleName.ROLE_REGISTRATION_STAFF)) {
            // centerId is required for REGISTRATION_STAFF
            if (request.getCenterId() == null) {
                throw new BadRequestException("Nhân viên đăng kiểm phải được gán vào một trung tâm đăng kiểm (centerId là bắt buộc)");
            }
            // Validate center exists
            if (!registrationCenterRepository.existsById(request.getCenterId())) {
                throw new ResourceNotFoundException("Trung tâm đăng kiểm không tồn tại với ID: " + request.getCenterId());
            }
        } else {
            // centerId is not allowed for other roles
            if (request.getCenterId() != null) {
                throw new BadRequestException("Chỉ nhân viên đăng kiểm (ROLE_REGISTRATION_STAFF) mới được gán vào trung tâm đăng kiểm");
            }
        }

        // Validate and fetch manager if provided (for managed users by enterprise)
        User manager = null;
        if (request.getManagerId() != null) {
            manager = userRepository.findById(request.getManagerId())
                    .orElseThrow(() -> new ResourceNotFoundException(
                            "Manager không tồn tại với ID: " + request.getManagerId()));
            // Validate manager has ENTERPRISE_USER role
            if (!manager.getRole().getName().equals(vn.dktn.vts.entity.Role.RoleName.ROLE_ENTERPRISE_USER)
                    && !manager.getRole().getName().equals(vn.dktn.vts.entity.Role.RoleName.ROLE_ADMIN)) {
                throw new BadRequestException("Manager phải có vai trò ROLE_ENTERPRISE_USER hoặc ROLE_ADMIN");
            }
        }

        // Tạo User entity
        User user = User.builder()
                .email(request.getEmail())
                .passwordHash(passwordEncoder.encode(request.getPassword()))
                .active(request.getActive() != null ? request.getActive() : true)
                .role(role)
                .managedBy(manager)
                .premiumExpiryDate(request.getPremiumExpiryDate())
                .build();

        User savedUser = userRepository.save(user);
        log.info("User created successfully with ID: {}", savedUser.getId());

        // Tạo UserProfile nếu có thông tin
        UserProfile userProfile = null;
        if (hasProfileData(request) || request.getCenterId() != null) {
            UserProfile.UserProfileBuilder profileBuilder = UserProfile.builder()
                    .user(savedUser)
                    .username(request.getUsername())
                    .phone(request.getPhone())
                    .fullName(request.getFullName())
                    .dob(request.getDob())
                    .zalo(request.getZalo());

            // Set center for REGISTRATION_STAFF
            if (request.getCenterId() != null) {
                RegistrationCenter center = registrationCenterRepository.findById(request.getCenterId())
                        .orElseThrow(() -> new ResourceNotFoundException(
                                "Trung tâm đăng kiểm không tồn tại với ID: " + request.getCenterId()));
                profileBuilder.registrationCenter(center);
            }

            userProfile = profileBuilder.build();
            userProfile = userProfileRepository.save(userProfile);
            log.info("UserProfile created successfully with ID: {}", userProfile.getId());
        }

        return convertToUserResponse(savedUser, userProfile);
    }

    /**
     * Cập nhật thông tin người dùng
     */
    @Transactional
    public UserResponse updateUser(Long userId, UserUpdateRequest request) {
        log.info("Updating user with ID: {}", userId);

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng với ID: " + userId));

        // Cập nhật thông tin User
        if (request.getEmail() != null && !request.getEmail().equals(user.getEmail())) {
            String newEmail = request.getEmail().trim();
            // Check across all identifier fields
            if (userRepository.existsByEmail(newEmail)) {
                throw new BadRequestException("Email đã tồn tại: " + newEmail);
            }
            if (userRepository.existsByUsername(newEmail)) {
                throw new BadRequestException("Email này đã được sử dụng làm tên đăng nhập: " + newEmail);
            }
            if (userRepository.existsByPhone(newEmail)) {
                throw new BadRequestException("Email này đã được sử dụng làm số điện thoại: " + newEmail);
            }
            user.setEmail(newEmail);
        }

        if (request.getPassword() != null && !request.getPassword().isEmpty()) {
            user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        }

        if (request.getActive() != null) {
            user.setActive(request.getActive());
        }

        if (request.getRoleId() != null) {
            Role role = roleRepository.findById(request.getRoleId())
                    .orElseThrow(
                            () -> new ResourceNotFoundException("Role không tồn tại với ID: " + request.getRoleId()));

            // Clear role-specific dependencies when role changes
            Role.RoleName newRoleName = role.getName();
            Role.RoleName oldRoleName = user.getRole().getName();

            // Validate centerId when changing to REGISTRATION_STAFF
            if (newRoleName == Role.RoleName.ROLE_REGISTRATION_STAFF && oldRoleName != Role.RoleName.ROLE_REGISTRATION_STAFF) {
                if (request.getCenterId() == null) {
                    UserProfile currentProfile = userProfileRepository.findByUser(user).orElse(null);
                    if (currentProfile == null || currentProfile.getRegistrationCenter() == null) {
                        throw new BadRequestException("Khi chuyển sang vai trò nhân viên đăng kiểm, phải cung cấp centerId");
                    }
                }
            }

            // Clear managedBy if new role is not ROLE_USER (only users can have a manager)
            if (newRoleName != Role.RoleName.ROLE_USER && user.getManagedBy() != null) {
                log.info("Clearing managedBy for user {} as new role {} does not support manager",
                        userId, newRoleName);
                user.setManagedBy(null);
            }

            user.setRole(role);

            // Clear registrationCenter if new role is not ROLE_REGISTRATION_STAFF
            UserProfile currentProfile = userProfileRepository.findByUser(user).orElse(null);
            if (currentProfile != null &&
                    newRoleName != Role.RoleName.ROLE_REGISTRATION_STAFF &&
                    currentProfile.getRegistrationCenter() != null) {
                log.info("Clearing registrationCenter for user {} as new role {} does not support center",
                        userId, newRoleName);
                currentProfile.setRegistrationCenter(null);
                userProfileRepository.save(currentProfile);
            }
        }

        // Handle manager update (only for ROLE_USER)
        if (request.getManagerId() != null) {
            // Check if current role allows manager (must be ROLE_USER)
            if (user.getRole().getName() == Role.RoleName.ROLE_USER) {
                User manager = userRepository.findById(request.getManagerId())
                        .orElseThrow(() -> new ResourceNotFoundException(
                                "Manager not found with ID: " + request.getManagerId()));

                // Verify manager role
                if (manager.getRole().getName() != Role.RoleName.ROLE_ENTERPRISE_USER &&
                        manager.getRole().getName() != Role.RoleName.ROLE_ADMIN) {
                    throw new BadRequestException("Selected user is not an enterprise user or admin");
                }
                user.setManagedBy(manager);
            }
        } else if (user.getRole().getName() == Role.RoleName.ROLE_USER && user.getManagedBy() != null) {
            // If managerId is explicitly null in request (we can't check null here easily
            // if DTO partial update style,
            // but assuming null in request doesn't mean clear unless intended.
            // However, `request.getManagerId()` being null usually means "no change" in
            // typical PATCH,
            // but this is PUT/update logic.
            // Ideally we should clarify if null means 'clear' or 'ignore'.
            // For now, let's assume we only update if not null, OR if we want to clear we
            // need a way.
            // Given the UI sends undefined/null for empty, we might need a way to clear.
            // But usually DTOs with null fields in partial update mean 'no change'.
            // If this is a full update validation, missing field clears it?
            // Let's stick to "if provided, update". To clear, validation might be tricky
            // without Explicit Null.
            // For now, let's just handle setting if provided.
            // If the user wants to remove manager, we might need a specific flag or ID -1
            // or something,
            // or check if the UI sends null explicitly.
            // Since Java Long can be null, we don't know if it was sent as null or just
            // missing if using Jackson default.
            // But assuming simple case: if provided, set.
        }

        // Handle premium expiry
        if (request.getPremiumExpiryDate() != null) {
            user.setPremiumExpiryDate(request.getPremiumExpiryDate());
        }

        User updatedUser = userRepository.save(user);

        // Cập nhật UserProfile
        UserProfile userProfile = userProfileRepository.findByUser(user).orElse(null);

        if (hasProfileData(request) || request.getCenterId() != null) {
            if (userProfile == null) {
                // Tạo mới UserProfile nếu chưa có
                userProfile = UserProfile.builder()
                        .user(updatedUser)
                        .build();
            }

            // Check username uniqueness before updating (only if provided and different)
            if (isNotEmpty(request.getUsername())) {
                String currentUsername = userProfile.getUsername();
                String newUsername = request.getUsername().trim();
                if (!newUsername.equals(currentUsername)) {
                    // Check across all identifier fields
                    if (userRepository.existsByEmail(newUsername)) {
                        throw new BadRequestException("Tên đăng nhập này đã được sử dụng làm email: " + newUsername);
                    }
                    if (userRepository.existsByUsername(newUsername)) {
                        throw new BadRequestException("Tên đăng nhập đã tồn tại: " + newUsername);
                    }
                    if (userRepository.existsByPhone(newUsername)) {
                        throw new BadRequestException(
                                "Tên đăng nhập này đã được sử dụng làm số điện thoại: " + newUsername);
                    }
                }
                userProfile.setUsername(newUsername);
            }

            // Check phone uniqueness before updating (only if provided and different)
            if (isNotEmpty(request.getPhone())) {
                String currentPhone = userProfile.getPhone();
                String newPhone = request.getPhone().trim();
                if (!newPhone.equals(currentPhone)) {
                    // Check across all identifier fields
                    if (userRepository.existsByEmail(newPhone)) {
                        throw new BadRequestException("Số điện thoại này đã được sử dụng làm email: " + newPhone);
                    }
                    if (userRepository.existsByUsername(newPhone)) {
                        throw new BadRequestException(
                                "Số điện thoại này đã được sử dụng làm tên đăng nhập: " + newPhone);
                    }
                    if (userRepository.existsByPhone(newPhone)) {
                        throw new BadRequestException("Số điện thoại đã tồn tại: " + newPhone);
                    }
                }
                userProfile.setPhone(newPhone);
            }

            if (request.getFullName() != null)
                userProfile.setFullName(request.getFullName());
            if (request.getDob() != null)
                userProfile.setDob(request.getDob());
            if (request.getZalo() != null)
                userProfile.setZalo(request.getZalo());

            // Handle registration center update
            if (request.getCenterId() != null) {
                // Verify user role is REGISTRATION_STAFF
                if (updatedUser.getRole().getName() == Role.RoleName.ROLE_REGISTRATION_STAFF) {
                    RegistrationCenter center = registrationCenterRepository.findById(request.getCenterId())
                            .orElseThrow(() -> new ResourceNotFoundException(
                                    "Trung tâm đăng kiểm không tồn tại với ID: " + request.getCenterId()));
                    userProfile.setRegistrationCenter(center);
                } else {
                    throw new BadRequestException("Chỉ nhân viên đăng kiểm (ROLE_REGISTRATION_STAFF) mới được gán vào trung tâm đăng kiểm");
                }
            }

            // Validate REGISTRATION_STAFF must have a center
            if (updatedUser.getRole().getName() == Role.RoleName.ROLE_REGISTRATION_STAFF) {
                if (userProfile.getRegistrationCenter() == null && request.getCenterId() == null) {
                    throw new BadRequestException("Nhân viên đăng kiểm phải được gán vào một trung tâm đăng kiểm");
                }
            }

            userProfile = userProfileRepository.save(userProfile);
        }

        log.info("User updated successfully with ID: {}", updatedUser.getId());
        return convertToUserResponse(updatedUser, userProfile);
    }

    /**
     * Xóa người dùng (soft delete - set active = false)
     */
    @Transactional
    public void deleteUser(Long userId) {
        log.info("Deleting user with ID: {}", userId);

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng với ID: " + userId));

        user.setActive(false);
        userRepository.save(user);

        log.info("User deleted successfully with ID: {}", userId);
    }

    /**
     * Kích hoạt/vô hiệu hóa người dùng
     */
    @Transactional
    public UserResponse toggleUserStatus(Long userId) {
        log.info("Toggling user status for ID: {}", userId);

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng với ID: " + userId));

        user.setActive(!user.isActive());
        User updatedUser = userRepository.save(user);

        log.info("User status toggled successfully for ID: {}. New status: {}", userId, updatedUser.isActive());
        return convertToUserResponse(updatedUser);
    }

    private UserResponse convertToUserResponse(User user) {
        UserProfile profile = userProfileRepository.findByUser(user).orElse(null);
        return convertToUserResponse(user, profile);
    }

    private UserResponse convertToUserResponse(User user, UserProfile profile) {
        UserResponse.UserResponseBuilder builder = UserResponse.builder()
                .id(user.getId())
                .email(user.getEmail())
                .active(user.isActive())
                .createdAt(user.getCreatedAt())
                .roleId(user.getRole().getId())
                .roleName(user.getRole().getName().name())
                // Premium subscription information
                .isPremium(user.isPremium())
                .premiumExpiryDate(user.getPremiumExpiryDate())
                .remainingPremiumDays(calculateRemainingPremiumDays(user));

        // Build Role nested object
        UserResponse.RoleInfo roleInfo = UserResponse.RoleInfo.builder()
                .id(user.getRole().getId())
                .name(user.getRole().getName().name())
                .displayName(getRoleDisplayName(user.getRole().getName()))
                .build();
        builder.role(roleInfo);

        // Manager information - populate both flat fields and nested object
        if (user.getManagedBy() != null) {
            User manager = user.getManagedBy();
            UserProfile managerProfile = userProfileRepository.findByUser(manager).orElse(null);
            String managerFullName = managerProfile != null && managerProfile.getFullName() != null
                    ? managerProfile.getFullName()
                    : manager.getEmail();

            builder.managerId(manager.getId())
                    .managerEmail(manager.getEmail())
                    .managerFullName(managerFullName);

            // Build Manager nested object
            UserResponse.UserBasicInfo managerInfo = UserResponse.UserBasicInfo.builder()
                    .id(manager.getId())
                    .email(manager.getEmail())
                    .fullName(managerFullName)
                    .phone(managerProfile != null ? managerProfile.getPhone() : null)
                    .active(manager.isActive())
                    .build();
            builder.manager(managerInfo);
        }

        if (profile != null) {
            builder.profileId(profile.getId())
                    .username(profile.getUsername())
                    .phone(profile.getPhone())
                    .fullName(profile.getFullName())
                    .dob(profile.getDob())
                    .zalo(profile.getZalo())
                    .profileCreatedAt(profile.getCreatedAt())
                    .profileUpdatedAt(profile.getUpdatedAt());

            // Driver licenses
            List<DriverLicense> licenses = driverLicenseRepository.findByUserProfileId(profile.getId());
            if (licenses != null && !licenses.isEmpty()) {
                List<DriverLicenseResponse> licenseResponses = licenses.stream()
                        .map(this::mapToDriverLicenseResponse)
                        .collect(Collectors.toList());
                builder.driverLicenses(licenseResponses);
            }

            // Registration center information - populate both flat fields and nested object
            if (profile.getRegistrationCenter() != null) {
                RegistrationCenter center = profile.getRegistrationCenter();
                builder.centerId(center.getId())
                        .centerName(center.getName())
                        .centerAddress(center.getAddress());

                // Build Center nested object
                vn.dktn.vts.dto.registrationcenter.RegistrationCenterDTO centerDTO = vn.dktn.vts.dto.registrationcenter.RegistrationCenterDTO
                        .builder()
                        .id(center.getId())
                        .name(center.getName())
                        .address(center.getAddress())
                        .province(center.getProvince())
                        .phone(center.getPhone())
                        .email(center.getEmail())
                        .build();
                builder.center(centerDTO);
            }
        }

        return builder.build();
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

    private boolean hasProfileData(UserCreateRequest request) {
        return request.getUsername() != null || request.getPhone() != null ||
                request.getFullName() != null || request.getDob() != null || request.getZalo() != null;
    }

    private boolean hasProfileData(UserUpdateRequest request) {
        return request.getUsername() != null || request.getPhone() != null ||
                request.getFullName() != null || request.getDob() != null || request.getZalo() != null;
    }

    /**
     * Helper method to check if a string is not null and not empty after trimming
     */
    private boolean isNotEmpty(String value) {
        return value != null && !value.trim().isEmpty();
    }

    /**
     * Map DriverLicense entity to DriverLicenseResponse DTO
     */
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
