package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.dto.enterprise.*;
import vn.dktn.vts.dto.vehicleregistration.VehicleRegistrationInfoResponse;
import vn.dktn.vts.entity.*;
import vn.dktn.vts.enums.LicenseType;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.repository.*;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

/**
 * Service for Enterprise User management.
 * Allows enterprise users to manage their team members, vehicles, and related
 * data.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class EnterpriseUserService {

    private final UserRepository userRepository;
    private final UserProfileRepository userProfileRepository;
    private final RoleRepository roleRepository;
    private final VehicleRepository vehicleRepository;
    private final VehicleRegistrationInfoRepository vehicleRegistrationInfoRepository;
    private final VehicleRegistrationRepository vehicleRegistrationRepository;
    private final VehicleMaintenanceRepository vehicleMaintenanceRepository;
    private final VehicleInsuranceRepository vehicleInsuranceRepository;
    private final PasswordEncoder passwordEncoder;

    private static final String DEFAULT_PASSWORD = "12345678";

    // ==================== User Management ====================

    /**
     * Get current enterprise user from security context
     * Also allows ADMIN to access enterprise features
     */
    private User getCurrentEnterpriseUser() {
        String principal = SecurityContextHolder.getContext().getAuthentication().getName();

        User user;
        // Try to parse as userId first (new approach)
        try {
            Long userId = Long.parseLong(principal);
            user = userRepository.findById(userId)
                    .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        } catch (NumberFormatException e) {
            // If not a number, treat as email (backward compatibility)
            user = userRepository.findByEmail(principal)
                    .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        }

        // Allow both ENTERPRISE_USER and ADMIN roles
        Role.RoleName roleName = user.getRole().getName();
        if (!roleName.equals(Role.RoleName.ROLE_ENTERPRISE_USER) && !roleName.equals(Role.RoleName.ROLE_ADMIN)) {
            throw new CustomException(ErrorCode.ENTERPRISE_USER_REQUIRED);
        }
        return user;
    }

    /**
     * Validate that a user is managed by the current enterprise user
     */
    private User validateManagedUserAccess(Long userId) {
        User enterpriseUser = getCurrentEnterpriseUser();
        User managedUser = userRepository.findById(userId)
                .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));

        if (managedUser.getManagedBy() == null ||
                !managedUser.getManagedBy().getId().equals(enterpriseUser.getId())) {
            throw new CustomException(ErrorCode.USER_NOT_MANAGED);
        }
        return managedUser;
    }

    /**
     * Get all users managed by current enterprise user with pagination
     */
    public Page<ManagedUserResponse> getManagedUsers(Pageable pageable) {
        return getManagedUsers(pageable, null, null);
    }

    /**
     * Get all users managed by current enterprise user with pagination and filters
     */
    public Page<ManagedUserResponse> getManagedUsers(Pageable pageable, String search, Boolean isActive) {
        User enterpriseUser = getCurrentEnterpriseUser();
        Page<User> users = userRepository.findBySearchAndStatus(
                enterpriseUser.getId(),
                search,
                isActive,
                pageable
        );

        // Apply filters in memory (could be optimized with custom query)
        return users.map(this::mapToManagedUserResponse);
    }

    /**
     * Get all users managed by current enterprise user (no pagination)
     */
    public List<ManagedUserResponse> getManagedUsers() {
        return getManagedUsers(null, null);
    }

    /**
     * Get all users managed by current enterprise user with filters (no pagination)
     */
    public List<ManagedUserResponse> getManagedUsers(String search, Boolean isActive) {
        User enterpriseUser = getCurrentEnterpriseUser();
        List<User> users = userRepository.findByManagedById(enterpriseUser.getId());

        // Apply filters
        return users.stream()
                .filter(user -> {
                    // Filter by active status
                    if (isActive != null && user.isActive() != isActive) {
                        return false;
                    }
                    // Filter by search term (name, phone, email)
                    if (search != null && !search.isBlank()) {
                        String searchLower = search.toLowerCase();
                        UserProfile profile = user.getUserProfile();
                        boolean matchesName = profile != null && profile.getFullName() != null
                                && profile.getFullName().toLowerCase().contains(searchLower);
                        boolean matchesPhone = profile != null && profile.getPhone() != null
                                && profile.getPhone().contains(searchLower);
                        boolean matchesEmail = user.getEmail() != null
                                && user.getEmail().toLowerCase().contains(searchLower);
                        boolean matchesUsername = profile != null && profile.getUsername() != null
                                && profile.getUsername().toLowerCase().contains(searchLower);
                        return matchesName || matchesPhone || matchesEmail || matchesUsername;
                    }
                    return true;
                })
                .map(this::mapToManagedUserResponse)
                .collect(Collectors.toList());
    }

    /**
     * Get a specific managed user by ID
     */
    public ManagedUserResponse getManagedUserById(Long userId) {
        User managedUser = validateManagedUserAccess(userId);
        return mapToManagedUserResponse(managedUser);
    }

    /**
     * Create a new managed user under the enterprise
     */
    @Transactional
    public ManagedUserResponse createManagedUser(ManagedUserCreateRequest request) {
        User enterpriseUser = getCurrentEnterpriseUser();

        // Validate phone doesn't exist
        if (userRepository.existsByPhone(request.getPhone())) {
            throw new CustomException(ErrorCode.PHONE_EXIST);
        }

        // Validate email if provided
        if (request.getEmail() != null && !request.getEmail().isBlank()
                && userRepository.existsByEmail(request.getEmail())) {
            throw new CustomException(ErrorCode.EMAIL_EXIST);
        }

        // Get user role
        Role userRole = roleRepository.findByName(Role.RoleName.ROLE_USER)
                .orElseThrow(() -> new CustomException(ErrorCode.ROLE_NOT_FOUND));

        // Create user
        String password = request.getPassword() != null && !request.getPassword().isBlank()
                ? request.getPassword()
                : DEFAULT_PASSWORD;

        User newUser = User.builder()
                .email(request.getEmail())
                .passwordHash(passwordEncoder.encode(password))
                .active(true)
                .role(userRole)
                .managedBy(enterpriseUser)
                .build();

        newUser = userRepository.save(newUser);

        // Create profile
        UserProfile profile = UserProfile.builder()
                .user(newUser)
                .phone(request.getPhone())
                .fullName(request.getFullName())
                .username(request.getUsername())
                .dob(request.getDob())
                .zalo(request.getZalo())
                .build();

        userProfileRepository.save(profile);
        newUser.setUserProfile(profile);

        log.info("Created managed user {} for enterprise user {}", newUser.getId(), enterpriseUser.getId());
        return mapToManagedUserResponse(newUser);
    }

    /**
     * Update a managed user
     */
    @Transactional
    public ManagedUserResponse updateManagedUser(Long userId, ManagedUserUpdateRequest request) {
        User managedUser = validateManagedUserAccess(userId);

        // Update email if provided
        if (request.getEmail() != null) {
            if (!request.getEmail().equals(managedUser.getEmail())
                    && userRepository.existsByEmail(request.getEmail())) {
                throw new CustomException(ErrorCode.EMAIL_EXIST);
            }
            managedUser.setEmail(request.getEmail());
        }

        // Update password if provided
        if (request.getPassword() != null && !request.getPassword().isBlank()) {
            managedUser.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        }

        // Update active status if provided
        if (request.getActive() != null) {
            managedUser.setActive(request.getActive());
        }

        userRepository.save(managedUser);

        // Update profile if exists
        UserProfile profile = managedUser.getUserProfile();
        if (profile != null) {
            if (request.getPhone() != null) {
                if (!request.getPhone().equals(profile.getPhone())
                        && userRepository.existsByPhone(request.getPhone())) {
                    throw new CustomException(ErrorCode.PHONE_EXIST);
                }
                profile.setPhone(request.getPhone());
            }
            if (request.getFullName() != null)
                profile.setFullName(request.getFullName());
            if (request.getUsername() != null)
                profile.setUsername(request.getUsername());
            if (request.getDob() != null)
                profile.setDob(request.getDob());
            if (request.getZalo() != null)
                profile.setZalo(request.getZalo());

            userProfileRepository.save(profile);
        }

        log.info("Updated managed user {}", userId);
        return mapToManagedUserResponse(managedUser);
    }

    /**
     * Delete (soft delete) a managed user
     */
    @Transactional
    public void deleteManagedUser(Long userId) {
        User managedUser = validateManagedUserAccess(userId);
        managedUser.setActive(false);
        userRepository.save(managedUser);
        log.info("Soft deleted managed user {}", userId);
    }

    // ==================== Excel Import ====================

    /**
     * Import users and vehicles from Excel file
     * Excel format: phone, fullName, email, plateNumber, vehicleType, brand, model,
     * manufactureYear, color
     */
    @Transactional
    public ExcelImportResponse importUsersFromExcel(MultipartFile file) {
        User enterpriseUser = getCurrentEnterpriseUser();

        ExcelImportResponse response = ExcelImportResponse.builder()
                .totalRows(0)
                .successCount(0)
                .failureCount(0)
                .errors(new ArrayList<>())
                .build();

        try (Workbook workbook = WorkbookFactory.create(file.getInputStream())) {
            Sheet sheet = workbook.getSheetAt(0);
            int rowCount = 0;

            for (Row row : sheet) {
                // Skip header row
                if (row.getRowNum() == 0)
                    continue;

                rowCount++;
                try {
                    processImportRow(row, enterpriseUser);
                    response.setSuccessCount(response.getSuccessCount() + 1);
                } catch (Exception e) {
                    response.setFailureCount(response.getFailureCount() + 1);
                    response.getErrors().add(ExcelImportResponse.ImportError.builder()
                            .rowNumber(row.getRowNum() + 1)
                            .plateNumber(getCellValueAsString(row.getCell(3)))
                            .phone(getCellValueAsString(row.getCell(0)))
                            .errorMessage(e.getMessage())
                            .build());
                    log.warn("Failed to import row {}: {}", row.getRowNum() + 1, e.getMessage());
                }
            }

            response.setTotalRows(rowCount);
            log.info("Excel import completed: {} total, {} success, {} failed",
                    rowCount, response.getSuccessCount(), response.getFailureCount());

        } catch (IOException e) {
            log.error("Failed to parse Excel file", e);
            throw new CustomException(ErrorCode.EXCEL_PARSE_ERROR);
        }

        return response;
    }

    /**
     * Process a single row from the Excel import
     */
    private void processImportRow(Row row, User enterpriseUser) {
        String phone = getCellValueAsString(row.getCell(0));
        String fullName = getCellValueAsString(row.getCell(1));
        String email = getCellValueAsString(row.getCell(2));
        String plateNumber = getCellValueAsString(row.getCell(3));
        String vehicleTypeStr = getCellValueAsString(row.getCell(4));
        String brand = getCellValueAsString(row.getCell(5));
        String model = getCellValueAsString(row.getCell(6));
        Integer manufactureYear = getCellValueAsInteger(row.getCell(7));
        String color = getCellValueAsString(row.getCell(8));

        // Validate required fields
        if (phone == null || phone.isBlank()) {
            throw new RuntimeException("Phone number is required");
        }
        if (plateNumber == null || plateNumber.isBlank()) {
            throw new RuntimeException("Plate number is required");
        }

        // Check if plate number already exists
        if (vehicleRepository.existsByPlateNumber(plateNumber)) {
            throw new RuntimeException("Plate number already exists: " + plateNumber);
        }

        // Parse vehicle type
        LicenseType vehicleType;
        try {
            vehicleType = vehicleTypeStr != null && !vehicleTypeStr.isBlank()
                    ? LicenseType.valueOf(vehicleTypeStr.toUpperCase())
                    : LicenseType.CAR;
        } catch (IllegalArgumentException e) {
            throw new RuntimeException("Invalid vehicle type: " + vehicleTypeStr);
        }

        // Check if user already exists with this phone
        Optional<User> existingUser = userRepository.findByPhone(phone);
        User user;

        if (existingUser.isPresent()) {
            user = existingUser.get();
            // Check if user is already managed by another enterprise
            if (user.getManagedBy() != null && !user.getManagedBy().getId().equals(enterpriseUser.getId())) {
                throw new RuntimeException("User with this phone is already managed by another enterprise");
            }
            // Assign to this enterprise if not already
            if (user.getManagedBy() == null) {
                user.setManagedBy(enterpriseUser);
                userRepository.save(user);
            }
        } else {
            // Create new user
            Role userRole = roleRepository.findByName(Role.RoleName.ROLE_USER)
                    .orElseThrow(() -> new CustomException(ErrorCode.ROLE_NOT_FOUND));

            user = User.builder()
                    .email(email)
                    .passwordHash(passwordEncoder.encode(DEFAULT_PASSWORD))
                    .active(true)
                    .role(userRole)
                    .managedBy(enterpriseUser)
                    .build();
            user = userRepository.save(user);

            // Create profile
            UserProfile profile = UserProfile.builder()
                    .user(user)
                    .phone(phone)
                    .fullName(fullName)
                    .build();
            userProfileRepository.save(profile);
        }

        // Create vehicle
        Vehicle vehicle = Vehicle.builder()
                .user(user)
                .enterpriseOwner(enterpriseUser)
                .plateNumber(plateNumber)
                .vehicleType(vehicleType)
                .manufactureYear(manufactureYear)
                .color(color)
                .brand(brand)
                .model(model)
                .build();
        vehicleRepository.save(vehicle);

        log.info("Imported user {} with vehicle {}", phone, plateNumber);
    }

    /**
     * Generate Excel template for import
     */
    public byte[] generateImportTemplate() {
        try (Workbook workbook = new XSSFWorkbook()) {
            Sheet sheet = workbook.createSheet("Mẫu Nhập Dữ Liệu");

            // Create header row
            Row headerRow = sheet.createRow(0);
            String[] headers = { "Số điện thoại", "Họ và tên", "Email", "Biển số xe", "Loại xe",
                    "Hãng xe", "Dòng xe", "Năm sản xuất", "Màu sắc" };

            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerStyle.setFont(headerFont);

            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
                sheet.setColumnWidth(i, 4000);
            }

            // Add example row
            Row exampleRow = sheet.createRow(1);
            String[] example = { "0901234567", "Nguyễn Văn A", "a@example.com", "51A-12345",
                    "CAR", "Toyota", "Vios", "2020", "Trắng" };
            for (int i = 0; i < example.length; i++) {
                exampleRow.createCell(i).setCellValue(example[i]);
            }

            // Add note row
            Row noteRow = sheet.createRow(3);
            noteRow.createCell(0).setCellValue(
                    "Ghi chú: Loại xe có thể là: CAR (Ô tô), MOTORBIKE (Xe máy), TRUCK (Xe tải), BUS (Xe buýt), TAXI (Taxi), PICKUP_TRUCK (Xe bán tải), VAN (Xe van), OTHER (Khác)");

            // Add additional instructions
            Row instructionRow1 = sheet.createRow(4);
            instructionRow1.createCell(0).setCellValue("Hướng dẫn:");

            Row instructionRow2 = sheet.createRow(5);
            instructionRow2.createCell(0).setCellValue("• Số điện thoại: Bắt buộc, định dạng 10-11 số (VD: 0901234567)");

            Row instructionRow3 = sheet.createRow(6);
            instructionRow3.createCell(0).setCellValue("• Họ và tên: Bắt buộc");

            Row instructionRow4 = sheet.createRow(7);
            instructionRow4.createCell(0).setCellValue("• Email: Không bắt buộc, nhưng nếu có thì phải đúng định dạng");

            Row instructionRow5 = sheet.createRow(8);
            instructionRow5.createCell(0).setCellValue("• Biển số xe: Bắt buộc, không được trùng lặp");

            Row instructionRow6 = sheet.createRow(9);
            instructionRow6.createCell(0).setCellValue("• Loại xe: Bắt buộc, chọn một trong các giá trị được liệt kê ở trên");

            ByteArrayOutputStream outputStream = new ByteArrayOutputStream();
            workbook.write(outputStream);
            return outputStream.toByteArray();

        } catch (IOException e) {
            log.error("Failed to generate Excel template", e);
            throw new CustomException(ErrorCode.INTERNAL_ERROR);
        }
    }

    // ==================== Vehicle Management ====================

    /**
     * Get all vehicles owned by the enterprise with pagination
     */
//    public Page<EnterpriseVehicleResponse> getEnterpriseVehicles(Pageable pageable) {
//        return getEnterpriseVehicles(pageable, null, null, null);
//    }

    /**
     * Get all vehicles owned by the enterprise with pagination and filters
     */
    public Page<EnterpriseVehicleResponse> getEnterpriseVehicles(Pageable pageable, String plateNumber,
                                                                 String brand, String vehicleType) {
        User enterpriseUser = getCurrentEnterpriseUser();
        Page<Vehicle> vehicles = vehicleRepository.findByEnterpriseOwnerIdAndPlateNumberAndBrandAndVehicleType(
                enterpriseUser.getId(),
                plateNumber,
                brand,
                vehicleType != null ? LicenseType.valueOf(vehicleType.toUpperCase()) : null,
                pageable
        );

        // Apply filters and map (could be optimized with custom query)
        return vehicles.map(this::mapToEnterpriseVehicleResponse);
    }

    /**
     * Get all vehicles owned by the enterprise (no pagination)
     */
    public List<EnterpriseVehicleResponse> getEnterpriseVehicles() {
        return getEnterpriseVehicles(null, null, null);
    }

    /**
     * Get all vehicles owned by the enterprise with filters (no pagination)
     */
    public List<EnterpriseVehicleResponse> getEnterpriseVehicles(String plateNumber, String brand, String vehicleType) {
        User enterpriseUser = getCurrentEnterpriseUser();
        List<Vehicle> vehicles = vehicleRepository.findByEnterpriseOwnerId(enterpriseUser.getId());

        // Apply filters
        return vehicles.stream()
                .filter(vehicle -> {
                    // Filter by plate number
                    if (plateNumber != null && !plateNumber.isBlank()) {
                        if (vehicle.getPlateNumber() == null ||
                                !vehicle.getPlateNumber().toLowerCase().contains(plateNumber.toLowerCase())) {
                            return false;
                        }
                    }
                    // Filter by brand
                    if (brand != null && !brand.isBlank()) {
                        if (vehicle.getBrand() == null ||
                                !vehicle.getBrand().toLowerCase().contains(brand.toLowerCase())) {
                            return false;
                        }
                    }
                    // Filter by vehicle type
                    if (vehicleType != null && !vehicleType.isBlank()) {
                        return vehicle.getVehicleType() != null &&
                                vehicle.getVehicleType().name().equalsIgnoreCase(vehicleType);
                    }
                    return true;
                })
                .map(this::mapToEnterpriseVehicleResponse)
                .collect(Collectors.toList());
    }

    /**
     * Get a specific enterprise vehicle by ID
     */
    public EnterpriseVehicleResponse getEnterpriseVehicleById(Long vehicleId) {
        User enterpriseUser = getCurrentEnterpriseUser();
        Vehicle vehicle = vehicleRepository.findByIdAndEnterpriseOwnerId(vehicleId, enterpriseUser.getId())
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_OWNED));
        return mapToEnterpriseVehicleResponse(vehicle);
    }

    /**
     * Create a new enterprise vehicle assigned to a managed user
     */
    @Transactional
    public EnterpriseVehicleResponse createEnterpriseVehicle(EnterpriseVehicleCreateRequest request) {
        User enterpriseUser = getCurrentEnterpriseUser();

        // Validate the user is managed by this enterprise
        User assignedUser = validateManagedUserAccess(request.getUserId());

        // Check plate number doesn't exist
        if (vehicleRepository.existsByPlateNumber(request.getPlateNumber())) {
            throw new CustomException(ErrorCode.PLATE_NUMBER_EXIST);
        }

        Vehicle vehicle = Vehicle.builder()
                .user(assignedUser)
                .enterpriseOwner(enterpriseUser)
                .plateNumber(request.getPlateNumber())
                .vehicleType(request.getVehicleType())
                .manufactureYear(request.getManufactureYear())
                .color(request.getColor())
                .chassisNumber(request.getChassisNumber())
                .engineNumber(request.getEngineNumber())
                .brand(request.getBrand())
                .model(request.getModel())
                .build();

        vehicle = vehicleRepository.save(vehicle);
        log.info("Created enterprise vehicle {} assigned to user {}", vehicle.getId(), assignedUser.getId());
        return mapToEnterpriseVehicleResponse(vehicle);
    }

    /**
     * Reassign a vehicle to a different user
     */
    @Transactional
    public EnterpriseVehicleResponse reassignVehicle(Long vehicleId, VehicleReassignRequest request) {
        User enterpriseUser = getCurrentEnterpriseUser();

        // Get the vehicle
        Vehicle vehicle = vehicleRepository.findByIdAndEnterpriseOwnerId(vehicleId, enterpriseUser.getId())
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_OWNED));

        User newUser;
        if (request.isCreateNewUser()) {
            // Create a new user
            if (request.getNewUserPhone() == null || request.getNewUserPhone().isBlank()) {
                throw new CustomException(ErrorCode.PHONE_EXIST); // Reuse for validation
            }

            if (userRepository.existsByPhone(request.getNewUserPhone())) {
                throw new CustomException(ErrorCode.PHONE_EXIST);
            }

            Role userRole = roleRepository.findByName(Role.RoleName.ROLE_USER)
                    .orElseThrow(() -> new CustomException(ErrorCode.ROLE_NOT_FOUND));

            newUser = User.builder()
                    .email(request.getNewUserEmail())
                    .passwordHash(passwordEncoder.encode(DEFAULT_PASSWORD))
                    .active(true)
                    .role(userRole)
                    .managedBy(enterpriseUser)
                    .build();
            newUser = userRepository.save(newUser);

            UserProfile profile = UserProfile.builder()
                    .user(newUser)
                    .phone(request.getNewUserPhone())
                    .fullName(request.getNewUserFullName())
                    .build();
            userProfileRepository.save(profile);

            log.info("Created new user {} for vehicle reassignment", newUser.getId());
        } else {
            // Use existing user
            if (request.getNewUserId() == null) {
                throw new CustomException(ErrorCode.USER_NOT_FOUND);
            }
            newUser = validateManagedUserAccess(request.getNewUserId());
        }

        // Reassign vehicle
        User oldUser = vehicle.getUser();
        vehicle.setUser(newUser);
        vehicleRepository.save(vehicle);

        log.info("Reassigned vehicle {} from user {} to user {}", vehicleId,
                oldUser != null ? oldUser.getId() : "none", newUser.getId());
        return mapToEnterpriseVehicleResponse(vehicle);
    }

    /**
     * Delete an enterprise vehicle
     */
    @Transactional
    public void deleteEnterpriseVehicle(Long vehicleId) {
        User enterpriseUser = getCurrentEnterpriseUser();
        Vehicle vehicle = vehicleRepository.findByIdAndEnterpriseOwnerId(vehicleId, enterpriseUser.getId())
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_OWNED));

        vehicleRepository.delete(vehicle);
        log.info("Deleted enterprise vehicle {}", vehicleId);
    }

    // ==================== Registration Info Management ====================

    /**
     * Get all registration info for managed users
     */
    public Page<VehicleRegistrationInfoResponse> getAllManagedRegistrationInfo(Pageable pageable) {
        User enterpriseUser = getCurrentEnterpriseUser();
        Page<VehicleRegistrationInfo> infos = vehicleRegistrationInfoRepository
                .findByUserManagedById(enterpriseUser.getId(), pageable);
        return infos.map(this::mapToRegistrationInfoResponse);
    }

    /**
     * Get registration info for a specific managed user
     */
    public List<VehicleRegistrationInfoResponse> getManagedUserRegistrationInfo(Long userId) {
        validateManagedUserAccess(userId);
        List<VehicleRegistrationInfo> infos = vehicleRegistrationInfoRepository.findByUserId(userId);
        return infos.stream().map(this::mapToRegistrationInfoResponse).collect(Collectors.toList());
    }

    // ==================== Helper Methods ====================

    private ManagedUserResponse mapToManagedUserResponse(User user) {
        UserProfile profile = user.getUserProfile();
        long vehicleCount = vehicleRepository.countByUser(user);

        return ManagedUserResponse.builder()
                .id(user.getId())
                .email(user.getEmail())
                .phone(profile != null ? profile.getPhone() : null)
                .active(user.isActive())
                .createdAt(user.getCreatedAt())
                .fullName(profile != null ? profile.getFullName() : null)
                .username(profile != null ? profile.getUsername() : null)
                .dob(profile != null ? profile.getDob() : null)
                .zalo(profile != null ? profile.getZalo() : null)
                .vehicleCount(vehicleCount)
                .build();
    }

    private EnterpriseVehicleResponse mapToEnterpriseVehicleResponse(Vehicle vehicle) {
        User user = vehicle.getUser();
        UserProfile profile = user != null ? user.getUserProfile() : null;

        return EnterpriseVehicleResponse.builder()
                .id(vehicle.getId())
                .plateNumber(vehicle.getPlateNumber())
                .vehicleType(vehicle.getVehicleType())
                .manufactureYear(vehicle.getManufactureYear())
                .color(vehicle.getColor())
                .chassisNumber(vehicle.getChassisNumber())
                .engineNumber(vehicle.getEngineNumber())
                .brand(vehicle.getBrand())
                .model(vehicle.getModel())
                .createdAt(vehicle.getCreatedAt())
                .currentUserId(user != null ? user.getId() : null)
                .currentUserPhone(profile != null ? profile.getPhone() : null)
                .currentUserFullName(profile != null ? profile.getFullName() : null)
                .build();
    }

    private VehicleRegistrationInfoResponse mapToRegistrationInfoResponse(VehicleRegistrationInfo info) {
        return VehicleRegistrationInfoResponse.builder()
                .id(info.getId())
                .userId(info.getUser().getId())
                .plateNumber(info.getPlateNumber())
                .vinNumber(info.getVinNumber())
                .engineNumber(info.getEngineNumber())
                .vehicleType(info.getVehicleType())
                .brand(info.getBrand())
                .model(info.getModel())
                .color(info.getColor())
                .manufactureYear(info.getManufactureYear())
                .manufactureCountry(info.getManufactureCountry())
                .registrationDate(info.getRegistrationDate())
                .registrationImageFront(info.getRegistrationImageFront())
                .registrationImageBack(info.getRegistrationImageBack())
                .notes(info.getNotes())
                .createdAt(info.getCreatedAt())
                .updatedAt(info.getUpdatedAt())
                .build();
    }

    private String getCellValueAsString(Cell cell) {
        if (cell == null)
            return null;

        return switch (cell.getCellType()) {
            case STRING -> cell.getStringCellValue().trim();
            case NUMERIC -> String.valueOf((long) cell.getNumericCellValue());
            case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
            default -> null;
        };
    }

    private Integer getCellValueAsInteger(Cell cell) {
        if (cell == null)
            return null;

        return switch (cell.getCellType()) {
            case NUMERIC -> (int) cell.getNumericCellValue();
            case STRING -> {
                try {
                    yield Integer.parseInt(cell.getStringCellValue().trim());
                } catch (NumberFormatException e) {
                    yield null;
                }
            }
            default -> null;
        };
    }

    // ==================== Vehicle History ====================

    /**
     * Validate vehicle belongs to enterprise and get it
     */
    private Vehicle validateEnterpriseVehicleAccess(Long vehicleId) {
        User enterpriseUser = getCurrentEnterpriseUser();
        return vehicleRepository.findByIdAndEnterpriseOwnerId(vehicleId, enterpriseUser.getId())
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_OWNED));
    }

    /**
     * Get vehicle registrations (đăng kiểm) for an enterprise vehicle
     */
    public Page<VehicleRegistration> getVehicleRegistrations(Long vehicleId, int page, int size) {
        validateEnterpriseVehicleAccess(vehicleId);
        Pageable pageable = org.springframework.data.domain.PageRequest.of(page, size,
                org.springframework.data.domain.Sort.by("registrationDate").descending());
        return vehicleRegistrationRepository.findByVehicleId(vehicleId, pageable);
    }

    /**
     * Get vehicle maintenances for an enterprise vehicle
     */
    public Page<VehicleMaintenance> getVehicleMaintenances(Long vehicleId, int page, int size) {
        validateEnterpriseVehicleAccess(vehicleId);
        Pageable pageable = org.springframework.data.domain.PageRequest.of(page, size,
                org.springframework.data.domain.Sort.by("serviceDate").descending());
        return vehicleMaintenanceRepository.findByVehicleId(vehicleId, pageable);
    }

    /**
     * Get vehicle insurances for an enterprise vehicle
     */
    public Page<VehicleInsurance> getVehicleInsurances(Long vehicleId, int page, int size) {
        validateEnterpriseVehicleAccess(vehicleId);
        Pageable pageable = org.springframework.data.domain.PageRequest.of(page, size,
                org.springframework.data.domain.Sort.by("issueDate").descending());
        return vehicleInsuranceRepository.findByVehicleId(vehicleId, pageable);
    }
}
