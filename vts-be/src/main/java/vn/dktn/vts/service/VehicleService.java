package vn.dktn.vts.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.dto.vehicle.VehicleRequest;
import vn.dktn.vts.dto.vehicle.VehicleResponse;
import vn.dktn.vts.dto.vehicle.VehicleDetailsRequest;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.UserProfile;
import vn.dktn.vts.entity.Vehicle;
import vn.dktn.vts.entity.VehicleInsurance;
import vn.dktn.vts.entity.VehicleRegistration;
import vn.dktn.vts.entity.VehicleRegistrationPlan;
import vn.dktn.vts.entity.VehicleMaintenance;
import vn.dktn.vts.enums.VehicleRegistrationPlanStatus;
import vn.dktn.vts.enums.LicenseType;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.repository.UserRepository;
import vn.dktn.vts.repository.VehicleRepository;
import vn.dktn.vts.repository.VehicleInsuranceRepository;
import vn.dktn.vts.repository.VehicleRegistrationRepository;
import vn.dktn.vts.repository.VehicleMaintenanceRepository;
import vn.dktn.vts.repository.VehicleRegistrationPlanRepository;
import vn.dktn.vts.repository.VehicleRegistrationInfoRepository;
import vn.dktn.vts.dto.vehicle.VehicleMaintenanceRequest;
import vn.dktn.vts.dto.vehicle.VehicleMaintenanceResponse;
import vn.dktn.vts.dto.vehicle.VehicleRegistrationRequest;
import vn.dktn.vts.dto.vehicle.VehicleRegistrationResponse;
import vn.dktn.vts.dto.vehicle.VehicleInsuranceRequest;
import vn.dktn.vts.dto.vehicle.VehicleInsuranceResponse;
import vn.dktn.vts.repository.RegistrationCenterRepository;
import vn.dktn.vts.util.JwtUtil;

import java.time.LocalDate;
import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

@Service
@Slf4j
public class VehicleService {

    @Autowired
    private VehicleRepository vehicleRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private VehicleInsuranceRepository vehicleInsuranceRepository;

    @Autowired
    private VehicleRegistrationRepository vehicleRegistrationRepository;

    @Autowired
    private VehicleMaintenanceRepository vehicleMaintenanceRepository;

    @Autowired
    private VehicleRegistrationPlanRepository vehicleRegistrationPlanRepository;

    @Autowired
    private RegistrationCenterRepository registrationCenterRepository;

    @Autowired
    private VehicleRegistrationInfoRepository vehicleRegistrationInfoRepository;

    @Autowired
    private JwtUtil jwtUtil;

    @Autowired
    private S3FileStorageService s3FileStorageService;

    @Autowired
    private S3PresignService s3PresignService;

    @Autowired
    private VehicleRegistrationPlanService planService;

    @Autowired
    private RegistrationExpiryNotificationService expiryNotificationService;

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
                    .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        } catch (NumberFormatException e) {
            // If not a number, treat as email (backward compatibility)
            return userRepository.findByEmail(principal)
                    .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        }
    }

    /**
     * Check if user can create a new vehicle.
     * Free users can only have 1 vehicle, premium users have unlimited.
     */
    private void checkVehicleCreationAllowed(User user) {
        if (!user.isPremium()) {
            long vehicleCount = vehicleRepository.countByUser(user);
            if (vehicleCount >= 1) {
                throw new CustomException(ErrorCode.VEHICLE_LIMIT_EXCEEDED);
            }
        }
    }

    /**
     * Get vehicle only if user has access to it.
     * Free users can only access their first (oldest) vehicle.
     * Premium users can access all their vehicles.
     */
    private Vehicle getAccessibleVehicle(Long vehicleId, User user) {
        Vehicle vehicle = vehicleRepository.findByIdAndUser(vehicleId, user)
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_FOUND));

        if (!user.isPremium()) {
            // Free user: only allow access to first vehicle
            Vehicle firstVehicle = vehicleRepository.findFirstByUserOrderByCreatedAtAsc(user)
                    .orElse(null);
            if (firstVehicle == null || !firstVehicle.getId().equals(vehicleId)) {
                throw new CustomException(ErrorCode.VEHICLE_NOT_ACCESSIBLE);
            }
        }

        return vehicle;
    }

    @Transactional
    public VehicleResponse createVehicle(VehicleRequest request) {
        User user = getCurrentUser();

        // Check if free user already has a vehicle
        checkVehicleCreationAllowed(user);

        // Check if plate number already exists
        if (vehicleRepository.existsByPlateNumber(request.getPlateNumber())) {
            throw new CustomException(ErrorCode.PLATE_NUMBER_EXIST);
        }

        // Create new vehicle
        Vehicle vehicle = Vehicle.builder()
                .user(user)
                .plateNumber(request.getPlateNumber())
                .vehicleType(request.getVehicleType())
                .manufactureYear(request.getManufactureYear())
                .color(request.getColor())
                .chassisNumber(request.getChassisNumber())
                .engineNumber(request.getEngineNumber())
                .brand(request.getBrand())
                .model(request.getModel())
                .build();

        Vehicle savedVehicle = vehicleRepository.save(vehicle);

        // Tạo VehicleInsurance mặc định
        VehicleInsurance vehicleInsurance = VehicleInsurance.builder()
                .vehicle(savedVehicle)
                .issueDate(LocalDate.now())
                .expiryDate(LocalDate.now().plusYears(1))
                .build();
        vehicleInsuranceRepository.save(vehicleInsurance);

        // Tạo VehicleRegistration mặc định
        VehicleRegistration vehicleRegistration = VehicleRegistration.builder()
                .vehicle(savedVehicle)
                .build();
        vehicleRegistrationRepository.save(vehicleRegistration);

        // Tạo VehicleMaintenance mặc định
        VehicleMaintenance vehicleMaintenance = VehicleMaintenance.builder()
                .vehicle(savedVehicle)
                .serviceDate(LocalDate.now())
                .serviceType("Bảo dưỡng định kỳ")
                .serviceNotes("Bảo dưỡng ban đầu khi đăng ký xe")
                .nextServiceDate(LocalDate.now().plusMonths(6))
                .build();
        vehicleMaintenanceRepository.save(vehicleMaintenance);

        log.info("Đã tạo thành công vehicle với ID: {} và các bản ghi liên quan", savedVehicle.getId());

        return mapToVehicleResponse(savedVehicle);
    }

    @Transactional
    public VehicleResponse updateVehicle(Long vehicleId, VehicleRequest request) {
        User user = getCurrentUser();

        // Check premium access
        Vehicle vehicle = getAccessibleVehicle(vehicleId, user);

        // Check if new plate number already exists
        if (request.getPlateNumber() != null && !request.getPlateNumber().equals(vehicle.getPlateNumber())) {
            if (vehicleRepository.existsByPlateNumberAndIdNot(request.getPlateNumber(), vehicleId)) {
                throw new CustomException(ErrorCode.PLATE_NUMBER_EXIST);
            }
            vehicle.setPlateNumber(request.getPlateNumber());
        }

        // Update other fields if provided
        if (request.getVehicleType() != null) {
            vehicle.setVehicleType(request.getVehicleType());
        }
        if (request.getManufactureYear() != null) {
            vehicle.setManufactureYear(request.getManufactureYear());
        }
        if (request.getColor() != null) {
            vehicle.setColor(request.getColor());
        }
        if (request.getChassisNumber() != null) {
            vehicle.setChassisNumber(request.getChassisNumber());
        }
        if (request.getEngineNumber() != null) {
            vehicle.setEngineNumber(request.getEngineNumber());
        }
        if (request.getBrand() != null) {
            vehicle.setBrand(request.getBrand());
        }
        if (request.getModel() != null) {
            vehicle.setModel(request.getModel());
        }

        Vehicle updatedVehicle = vehicleRepository.save(vehicle);
        return mapToVehicleResponse(updatedVehicle);
    }

    @Transactional
    public VehicleResponse updateVehicleDetails(Long vehicleId, VehicleDetailsRequest request) {
        User user = getCurrentUser();

        // Check premium access
        Vehicle vehicle = getAccessibleVehicle(vehicleId, user);

        // Update vehicle details
        if (request.getChassisNumber() != null) {
            vehicle.setChassisNumber(request.getChassisNumber());
        }
        if (request.getEngineNumber() != null) {
            vehicle.setEngineNumber(request.getEngineNumber());
        }
        if (request.getColor() != null) {
            vehicle.setColor(request.getColor());
        }
        if (request.getManufactureYear() != null) {
            vehicle.setManufactureYear(request.getManufactureYear());
        }

        Vehicle updatedVehicle = vehicleRepository.save(vehicle);
        log.info("Updated vehicle details for vehicle ID: {}", vehicleId);
        return mapToVehicleResponse(updatedVehicle);
    }

    public VehicleResponse getVehicleById(Long vehicleId) {
        User user = getCurrentUser();

        // Check premium access
        Vehicle vehicle = getAccessibleVehicle(vehicleId, user);

        return mapToVehicleResponseWithRelatedIds(vehicle);
    }

    public List<VehicleResponse> getUserVehicles() {
        User user = getCurrentUser();

        List<Vehicle> vehicles;
        if (user.isPremium()) {
            // Premium user: return all vehicles
            vehicles = vehicleRepository.findByUserOrderByCreatedAtDesc(user);
        } else {
            // Free user: return only first (oldest) vehicle
            vehicles = vehicleRepository.findFirstByUserOrderByCreatedAtAsc(user)
                    .map(List::of)
                    .orElse(List.of());
        }
        return vehicles.stream()
                .map(this::mapToVehicleResponseWithRelatedIds)
                .collect(Collectors.toList());
    }

    @Transactional
    public void deleteVehicle(Long vehicleId) {
        User user = getCurrentUser();

        // Check premium access
        Vehicle vehicle = getAccessibleVehicle(vehicleId, user);

        // Delete all related records before deleting the vehicle
        List<VehicleMaintenance> maintenances = vehicleMaintenanceRepository.findByVehicleId(vehicleId);
        if (!maintenances.isEmpty()) {
            vehicleMaintenanceRepository.deleteAll(maintenances);
            log.info("Deleted {} maintenance records for vehicle ID: {}", maintenances.size(), vehicleId);
        }

        List<VehicleInsurance> insurances = vehicleInsuranceRepository.findByVehicleId(vehicleId);
        if (!insurances.isEmpty()) {
            vehicleInsuranceRepository.deleteAll(insurances);
            log.info("Deleted {} insurance records for vehicle ID: {}", insurances.size(), vehicleId);
        }

        List<VehicleRegistration> registrations = vehicleRegistrationRepository.findByVehicleId(vehicleId);
        if (!registrations.isEmpty()) {
            vehicleRegistrationRepository.deleteAll(registrations);
            log.info("Deleted {} registration records for vehicle ID: {}", registrations.size(), vehicleId);
        }

        List<VehicleRegistrationPlan> plans = vehicleRegistrationPlanRepository.findByVehicle(vehicle);
        if (!plans.isEmpty()) {
            vehicleRegistrationPlanRepository.deleteAll(plans);
            log.info("Deleted {} registration plans for vehicle ID: {}", plans.size(), vehicleId);
        }

        // Xóa bản ghi VehicleRegistrationInfo tương ứng (theo biển số)
        vehicleRegistrationInfoRepository.findByPlateNumber(vehicle.getPlateNumber())
                .ifPresent(regInfo -> {
                    vehicleRegistrationInfoRepository.delete(regInfo);
                    log.info("Deleted VehicleRegistrationInfo for plate number: {}", vehicle.getPlateNumber());
                });

        vehicleRepository.delete(vehicle);
        log.info("Successfully deleted vehicle with ID: {}", vehicleId);
    }

    // VehicleMaintenance methods
    @Transactional
    public VehicleMaintenanceResponse createVehicleMaintenance(Long vehicleId, VehicleMaintenanceRequest request) {
        User user = getCurrentUser();

        // Check premium access
        Vehicle vehicle = getAccessibleVehicle(vehicleId, user);

        VehicleMaintenance maintenance = VehicleMaintenance.builder()
                .vehicle(vehicle)
                .serviceDate(request.getServiceDate())
                .odometerKm(request.getOdometerKm())
                .serviceType(request.getServiceType())
                .serviceNotes(request.getServiceNotes())
                .garageName(request.getGarageName())
                .garagePhone(request.getGaragePhone())
                .nextServiceDate(request.getNextServiceDate())
                .nextServiceKm(request.getNextServiceKm())
                .build();

        VehicleMaintenance savedMaintenance = vehicleMaintenanceRepository.save(maintenance);
        return mapToVehicleMaintenanceResponse(savedMaintenance);
    }

    @Transactional
    public VehicleMaintenanceResponse updateVehicleMaintenance(Long vehicleId, Long maintenanceId,
            VehicleMaintenanceRequest request) {
        User user = getCurrentUser();

        // Check premium access
        getAccessibleVehicle(vehicleId, user);

        VehicleMaintenance maintenance = vehicleMaintenanceRepository.findByVehicleIdAndId(vehicleId, maintenanceId)
                .orElseThrow(() -> new CustomException(ErrorCode.MAINTENANCE_NOT_FOUND));

        maintenance.setServiceDate(request.getServiceDate());
        maintenance.setOdometerKm(request.getOdometerKm());
        maintenance.setServiceType(request.getServiceType());
        maintenance.setServiceNotes(request.getServiceNotes());
        maintenance.setGarageName(request.getGarageName());
        maintenance.setGaragePhone(request.getGaragePhone());
        maintenance.setNextServiceDate(request.getNextServiceDate());
        maintenance.setNextServiceKm(request.getNextServiceKm());

        VehicleMaintenance savedMaintenance = vehicleMaintenanceRepository.save(maintenance);
        return mapToVehicleMaintenanceResponse(savedMaintenance);
    }

    public List<VehicleMaintenanceResponse> getVehicleMaintenances(Long vehicleId) {
        User user = getCurrentUser();

        // Check premium access
        getAccessibleVehicle(vehicleId, user);

        List<VehicleMaintenance> maintenances = vehicleMaintenanceRepository.findByVehicleIdOrderByIdDesc(vehicleId);
        return maintenances.stream()
                .map(this::mapToVehicleMaintenanceResponse)
                .collect(Collectors.toList());
    }

    @Transactional
    public void deleteVehicleMaintenance(Long vehicleId, Long maintenanceId) {
        User user = getCurrentUser();

        // Check premium access
        getAccessibleVehicle(vehicleId, user);

        VehicleMaintenance maintenance = vehicleMaintenanceRepository.findByVehicleIdAndId(vehicleId, maintenanceId)
                .orElseThrow(() -> new CustomException(ErrorCode.MAINTENANCE_NOT_FOUND));

        vehicleMaintenanceRepository.delete(maintenance);
    }

    // VehicleRegistration methods
    @Transactional
    public VehicleRegistrationResponse createVehicleRegistration(Long vehicleId,
            VehicleRegistrationRequest request, MultipartFile certificateImageFront,
            MultipartFile certificateImageBack) {
        User user = getCurrentUser();

        // Check premium access
        Vehicle vehicle = getAccessibleVehicle(vehicleId, user);

        VehicleRegistration registration = new VehicleRegistration();
        registration.setVehicle(vehicle);
        registration.setRegistrationDate(request.getRegistrationDate());
        registration.setExpiryDate(request.getExpiryDate());

        if (request.getCenterId() != null) {
            registration.setCenter(registrationCenterRepository.findById(request.getCenterId()).orElse(null));
        }

        if (certificateImageFront != null && !certificateImageFront.isEmpty()) {
            try {
                String frontImageUrl = s3FileStorageService.uploadFile(certificateImageFront, "vehicle-registration");
                registration.setCertificateImageFront(frontImageUrl);
            } catch (Exception e) {
                log.error("Error uploading front certificate image: ", e);
                throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
            }
        }

        if (certificateImageBack != null && !certificateImageBack.isEmpty()) {
            try {
                String backImageUrl = s3FileStorageService.uploadFile(certificateImageBack, "vehicle-registration");
                registration.setCertificateImageBack(backImageUrl);
            } catch (Exception e) {
                log.error("Error uploading back certificate image: ", e);
                throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
            }
        }

        // Validate and set notifyDays
        setAndValidateNotifyDays(registration, request.getNotifyDays());

        VehicleRegistration savedRegistration = vehicleRegistrationRepository.save(registration);
        return mapToVehicleRegistrationResponse(savedRegistration);
    }

    @Transactional
    public VehicleRegistrationResponse updateVehicleRegistration(Long vehicleId, Long registrationId,
            VehicleRegistrationRequest request, MultipartFile certificateImageFront,
            MultipartFile certificateImageBack) {
        User user = getCurrentUser();

        // Check premium access
        getAccessibleVehicle(vehicleId, user);

        VehicleRegistration registration = vehicleRegistrationRepository.findByVehicleIdAndId(vehicleId, registrationId)
                .orElseThrow(() -> new CustomException(ErrorCode.REGISTRATION_NOT_FOUND));

        registration.setRegistrationDate(request.getRegistrationDate());
        registration.setExpiryDate(request.getExpiryDate());

        if (request.getCenterId() != null) {
            registration.setCenter(registrationCenterRepository.findById(request.getCenterId()).orElse(null));
        }

        if (certificateImageFront != null && !certificateImageFront.isEmpty()) {
            try {
                String frontImageUrl = s3FileStorageService.uploadFile(certificateImageFront, "vehicle-registration");
                registration.setCertificateImageFront(frontImageUrl);
            } catch (Exception e) {
                log.error("Error uploading front certificate image: ", e);
                throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
            }
        }

        if (certificateImageBack != null && !certificateImageBack.isEmpty()) {
            try {
                String backImageUrl = s3FileStorageService.uploadFile(certificateImageBack, "vehicle-registration");
                registration.setCertificateImageBack(backImageUrl);
            } catch (Exception e) {
                log.error("Error uploading back certificate image: ", e);
                throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
            }
        }

        // Validate and set notifyDays
        setAndValidateNotifyDays(registration, request.getNotifyDays());

        VehicleRegistration savedRegistration = vehicleRegistrationRepository.save(registration);
        return mapToVehicleRegistrationResponse(savedRegistration);
    }

    @Transactional
    public VehicleRegistrationResponse updateOrCreateVehicleRegistration(Long vehicleId,
            VehicleRegistrationRequest request, MultipartFile certificateImageFront,
            MultipartFile certificateImageBack) {
        return updateOrCreateVehicleRegistration(vehicleId, request, certificateImageFront, certificateImageBack, null);
    }

    /**
     * Tạo hoặc cập nhật đăng kiểm xe, có thể liên kết với kế hoạch đăng kiểm
     * Khi có planId, sẽ đánh dấu kế hoạch là COMPLETED
     */
    @Transactional
    public VehicleRegistrationResponse updateOrCreateVehicleRegistration(Long vehicleId,
            VehicleRegistrationRequest request, MultipartFile certificateImageFront,
            MultipartFile certificateImageBack, Long planId) {
        User user = getCurrentUser();

        // Check premium access
        Vehicle vehicle = getAccessibleVehicle(vehicleId, user);

        VehicleRegistration registration = vehicleRegistrationRepository.findByVehicleId(vehicleId)
                .stream()
                .findFirst()
                .orElse(null);

        if (registration == null) {
            registration = new VehicleRegistration();
            registration.setVehicle(vehicle);
        }

        registration.setRegistrationDate(request.getRegistrationDate());
        registration.setExpiryDate(request.getExpiryDate());

        if (request.getCenterId() != null) {
            registration.setCenter(registrationCenterRepository.findById(request.getCenterId()).orElse(null));
        }

        if (certificateImageFront != null && !certificateImageFront.isEmpty()) {
            try {
                String frontImageUrl = s3FileStorageService.uploadFile(certificateImageFront, "vehicle-registration");
                registration.setCertificateImageFront(frontImageUrl);
            } catch (Exception e) {
                log.error("Error uploading front certificate image: ", e);
                throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
            }
        }

        if (certificateImageBack != null && !certificateImageBack.isEmpty()) {
            try {
                String backImageUrl = s3FileStorageService.uploadFile(certificateImageBack, "vehicle-registration");
                registration.setCertificateImageBack(backImageUrl);
            } catch (Exception e) {
                log.error("Error uploading back certificate image: ", e);
                throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
            }
        }

        // Validate and set notifyDays
        setAndValidateNotifyDays(registration, request.getNotifyDays());

        // Liên kết với kế hoạch đăng kiểm nếu có
        if (planId != null) {
            VehicleRegistrationPlan plan = planService.getPlanEntity(planId);

            // Kiểm tra kế hoạch đã được chấp nhận
            if (plan.getStatus() != VehicleRegistrationPlanStatus.ACCEPTED) {
                throw new CustomException(ErrorCode.PLAN_NOT_ACCEPTED);
            }

            // Kiểm tra kế hoạch thuộc về xe này
            if (!plan.getVehicle().getId().equals(vehicleId)) {
                throw new CustomException(ErrorCode.VEHICLE_NOT_FOUND);
            }

            registration.setPlan(plan);

            // Đánh dấu kế hoạch là đã hoàn thành
            planService.completePlan(planId);
            log.info("Registration created from plan {}. Plan marked as COMPLETED.", planId);
        }

        VehicleRegistration savedRegistration = vehicleRegistrationRepository.save(registration);
        return mapToVehicleRegistrationResponse(savedRegistration);
    }

    public List<VehicleRegistrationResponse> getVehicleRegistrations(Long vehicleId) {
        User user = getCurrentUser();

        // Check premium access
        getAccessibleVehicle(vehicleId, user);

        List<VehicleRegistration> registrations = vehicleRegistrationRepository.findByVehicleId(vehicleId);
        return registrations.stream()
                .map(this::mapToVehicleRegistrationResponse)
                .collect(Collectors.toList());
    }

    // VehicleInsurance methods
    @Transactional
    public VehicleInsuranceResponse createVehicleInsurance(Long vehicleId,
            VehicleInsuranceRequest request, MultipartFile insuranceImageFront, MultipartFile insuranceImageBack) {
        User user = getCurrentUser();

        Vehicle vehicle = vehicleRepository.findByIdAndUser(vehicleId, user)
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_FOUND));

        VehicleInsurance insurance = new VehicleInsurance();
        insurance.setVehicle(vehicle);
        insurance.setIssueDate(request.getIssueDate());
        insurance.setExpiryDate(request.getExpiryDate());

        if (insuranceImageFront != null && !insuranceImageFront.isEmpty()) {
            try {
                String frontImageUrl = s3FileStorageService.uploadFile(insuranceImageFront, "vehicle-insurance");
                insurance.setInsuranceImageFront(frontImageUrl);
            } catch (Exception e) {
                log.error("Error uploading front insurance image: ", e);
                throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
            }
        }

        if (insuranceImageBack != null && !insuranceImageBack.isEmpty()) {
            try {
                String backImageUrl = s3FileStorageService.uploadFile(insuranceImageBack, "vehicle-insurance");
                insurance.setInsuranceImageBack(backImageUrl);
            } catch (Exception e) {
                log.error("Error uploading back insurance image: ", e);
                throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
            }
        }

        if (request.getNotifyDays() != null && !request.getNotifyDays().isEmpty()) {
            String notifyDaysStr = request.getNotifyDays().stream()
                    .map(String::valueOf)
                    .collect(Collectors.joining(","));
            insurance.setNotifyDays(notifyDaysStr);
        }

        VehicleInsurance savedInsurance = vehicleInsuranceRepository.save(insurance);
        return mapToVehicleInsuranceResponse(savedInsurance);
    }

    @Transactional
    public VehicleInsuranceResponse updateVehicleInsurance(Long vehicleId, Long insuranceId,
            VehicleInsuranceRequest request, MultipartFile insuranceImageFront, MultipartFile insuranceImageBack) {
        User user = getCurrentUser();

        // Check premium access
        getAccessibleVehicle(vehicleId, user);

        VehicleInsurance insurance = vehicleInsuranceRepository.findByVehicleIdAndId(vehicleId, insuranceId)
                .orElseThrow(() -> new CustomException(ErrorCode.INSURANCE_NOT_FOUND));

        insurance.setIssueDate(request.getIssueDate());
        insurance.setExpiryDate(request.getExpiryDate());

        if (insuranceImageFront != null && !insuranceImageFront.isEmpty()) {
            try {
                String frontImageUrl = s3FileStorageService.uploadFile(insuranceImageFront, "vehicle-insurance");
                insurance.setInsuranceImageFront(frontImageUrl);
            } catch (Exception e) {
                log.error("Error uploading front insurance image: ", e);
                throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
            }
        }

        if (insuranceImageBack != null && !insuranceImageBack.isEmpty()) {
            try {
                String backImageUrl = s3FileStorageService.uploadFile(insuranceImageBack, "vehicle-insurance");
                insurance.setInsuranceImageBack(backImageUrl);
            } catch (Exception e) {
                log.error("Error uploading back insurance image: ", e);
                throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
            }
        }

        if (request.getNotifyDays() != null && !request.getNotifyDays().isEmpty()) {
            String notifyDaysStr = request.getNotifyDays().stream()
                    .map(String::valueOf)
                    .collect(Collectors.joining(","));
            insurance.setNotifyDays(notifyDaysStr);
        }

        VehicleInsurance savedInsurance = vehicleInsuranceRepository.save(insurance);
        return mapToVehicleInsuranceResponse(savedInsurance);
    }

    public List<VehicleInsuranceResponse> getVehicleInsurances(Long vehicleId) {
        User user = getCurrentUser();

        // Check premium access
        getAccessibleVehicle(vehicleId, user);

        List<VehicleInsurance> insurances = vehicleInsuranceRepository.findByVehicleId(vehicleId);
        return insurances.stream()
                .map(this::mapToVehicleInsuranceResponse)
                .collect(Collectors.toList());
    }

    /**
     * Tìm kiếm phương tiện theo nhiều tiêu chí
     * 
     * @param plateNumber     Biển số xe (tìm kiếm partial match)
     * @param chassisNumber   Số khung (tìm kiếm 6 ký tự cuối)
     * @param brand           Hãng xe (tìm kiếm partial match)
     * @param vehicleType     Loại phương tiện
     * @param manufactureYear Năm sản xuất
     * @return Danh sách phương tiện phù hợp với tiêu chí tìm kiếm
     */
    public List<VehicleResponse> searchVehicles(String plateNumber, String chassisNumber, String brand,
            LicenseType vehicleType, Integer manufactureYear) {
        User user = getCurrentUser();

        List<Vehicle> vehicles = vehicleRepository.searchVehicles(
                user, plateNumber, chassisNumber, brand, vehicleType, manufactureYear);

        return vehicles.stream()
                .map(this::mapToVehicleResponseWithRelatedIds)
                .collect(Collectors.toList());
    }

    @Transactional
    public VehicleInsuranceResponse updateOrCreateVehicleInsurance(Long vehicleId,
            VehicleInsuranceRequest request, MultipartFile insuranceImageFront, MultipartFile insuranceImageBack) {
        User user = getCurrentUser();

        // Check premium access
        Vehicle vehicle = getAccessibleVehicle(vehicleId, user);

        VehicleInsurance insurance = vehicleInsuranceRepository.findByVehicleId(vehicleId)
                .stream()
                .findFirst()
                .orElse(null);

        if (insurance == null) {
            insurance = new VehicleInsurance();
            insurance.setVehicle(vehicle);
        }

        insurance.setIssueDate(request.getIssueDate());
        insurance.setExpiryDate(request.getExpiryDate());

        if (insuranceImageFront != null && !insuranceImageFront.isEmpty()) {
            try {
                String frontImageUrl = s3FileStorageService.uploadFile(insuranceImageFront, "vehicle-insurance");
                insurance.setInsuranceImageFront(frontImageUrl);
            } catch (Exception e) {
                log.error("Error uploading front insurance image: ", e);
                throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
            }
        }

        if (insuranceImageBack != null && !insuranceImageBack.isEmpty()) {
            try {
                String backImageUrl = s3FileStorageService.uploadFile(insuranceImageBack, "vehicle-insurance");
                insurance.setInsuranceImageBack(backImageUrl);
            } catch (Exception e) {
                log.error("Error uploading back insurance image: ", e);
                throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
            }
        }

        if (request.getNotifyDays() != null && !request.getNotifyDays().isEmpty()) {
            String notifyDaysStr = request.getNotifyDays().stream()
                    .map(String::valueOf)
                    .collect(Collectors.joining(","));
            insurance.setNotifyDays(notifyDaysStr);
        }

        VehicleInsurance savedInsurance = vehicleInsuranceRepository.save(insurance);
        return mapToVehicleInsuranceResponse(savedInsurance);
    }

    // Mapping methods
    private VehicleMaintenanceResponse mapToVehicleMaintenanceResponse(VehicleMaintenance maintenance) {
        return VehicleMaintenanceResponse.builder()
                .id(maintenance.getId())
                .vehicleId(maintenance.getVehicle().getId())
                .serviceDate(maintenance.getServiceDate())
                .odometerKm(maintenance.getOdometerKm())
                .serviceType(maintenance.getServiceType())
                .serviceNotes(maintenance.getServiceNotes())
                .garageName(maintenance.getGarageName())
                .garagePhone(maintenance.getGaragePhone())
                .nextServiceDate(maintenance.getNextServiceDate())
                .nextServiceKm(maintenance.getNextServiceKm())
                .build();
    }

    /**
     * Helper method để validate và set notifyDays cho VehicleRegistration.
     * Giá trị hợp lệ: 0 (tắt thông báo), 3, 7, 14
     */
    private void setAndValidateNotifyDays(VehicleRegistration registration, List<Integer> notifyDays) {
        if (notifyDays == null || notifyDays.isEmpty()) {
            // Không set gì nếu không có input
            return;
        }

        // Validate notifyDays
        if (!expiryNotificationService.isValidNotifyDays(notifyDays)) {
            throw new CustomException(ErrorCode.INVALID_NOTIFY_DAYS);
        }

        // Nếu có giá trị 0, xóa notifyDays (tắt thông báo)
        if (notifyDays.contains(0)) {
            registration.setNotifyDays(null);
            log.info("Notification disabled for registration {}", registration.getId());
            return;
        }

        // Convert list to comma-separated string
        String notifyDaysStr = notifyDays.stream()
                .map(String::valueOf)
                .collect(Collectors.joining(","));
        registration.setNotifyDays(notifyDaysStr);
        log.info("NotifyDays set to {} for registration {}", notifyDaysStr, registration.getId());
    }

    private VehicleRegistrationResponse mapToVehicleRegistrationResponse(VehicleRegistration registration) {
        List<Integer> notifyDays = null;
        if (registration.getNotifyDays() != null && !registration.getNotifyDays().isEmpty()) {
            notifyDays = Arrays.stream(registration.getNotifyDays().split(","))
                    .map(Integer::parseInt)
                    .collect(Collectors.toList());
        }

        String certificateImageFrontUrl = null;
        String certificateImageBackUrl = null;

        if (registration.getCertificateImageFront() != null && !registration.getCertificateImageFront().isEmpty()) {
            certificateImageFrontUrl = s3PresignService
                    .generatePresignedUrlFromStoredUrl(registration.getCertificateImageFront());
            log.debug("Converted front certificate image URL to presigned URL for registration ID: {}",
                    registration.getId());
        }

        if (registration.getCertificateImageBack() != null && !registration.getCertificateImageBack().isEmpty()) {
            certificateImageBackUrl = s3PresignService
                    .generatePresignedUrlFromStoredUrl(registration.getCertificateImageBack());
            log.debug("Converted back certificate image URL to presigned URL for registration ID: {}",
                    registration.getId());
        }

        Vehicle vehicle = registration.getVehicle();
        VehicleRegistrationResponse.VehicleInfo vehicleInfo = null;
        if (vehicle != null) {
            vehicleInfo = VehicleRegistrationResponse.VehicleInfo.builder()
                    .id(vehicle.getId())
                    .plateNumber(vehicle.getPlateNumber())
                    .vehicleType(vehicle.getVehicleType() != null ? vehicle.getVehicleType().name() : null)
                    .manufactureYear(vehicle.getManufactureYear())
                    .build();
        }

        return VehicleRegistrationResponse.builder()
                .id(registration.getId())
                .vehicleId(registration.getVehicle().getId())
                .vehicle(vehicleInfo)
                .registrationDate(registration.getRegistrationDate())
                .expiryDate(registration.getExpiryDate())
                .centerId(registration.getCenter() != null ? registration.getCenter().getId() : null)
                .centerName(registration.getCenter() != null ? registration.getCenter().getName() : null)
                .certificateImageFront(certificateImageFrontUrl)
                .certificateImageBack(certificateImageBackUrl)
                .notifyDays(notifyDays)
                .planId(registration.getPlan() != null ? registration.getPlan().getId() : null)
                .build();
    }

    private VehicleInsuranceResponse mapToVehicleInsuranceResponse(VehicleInsurance insurance) {
        List<Integer> notifyDays = null;
        if (insurance.getNotifyDays() != null && !insurance.getNotifyDays().isEmpty()) {
            notifyDays = Arrays.stream(insurance.getNotifyDays().split(","))
                    .map(Integer::parseInt)
                    .collect(Collectors.toList());
        }

        String insuranceImageFrontUrl = null;
        String insuranceImageBackUrl = null;

        if (insurance.getInsuranceImageFront() != null && !insurance.getInsuranceImageFront().isEmpty()) {
            insuranceImageFrontUrl = s3PresignService
                    .generatePresignedUrlFromStoredUrl(insurance.getInsuranceImageFront());
            log.debug("Converted front insurance image URL to presigned URL for insurance ID: {}", insurance.getId());
        }

        if (insurance.getInsuranceImageBack() != null && !insurance.getInsuranceImageBack().isEmpty()) {
            insuranceImageBackUrl = s3PresignService
                    .generatePresignedUrlFromStoredUrl(insurance.getInsuranceImageBack());
            log.debug("Converted back insurance image URL to presigned URL for insurance ID: {}", insurance.getId());
        }

        return VehicleInsuranceResponse.builder()
                .id(insurance.getId())
                .vehicleId(insurance.getVehicle().getId())
                .issueDate(insurance.getIssueDate())
                .expiryDate(insurance.getExpiryDate())
                .insuranceImageFront(insuranceImageFrontUrl)
                .insuranceImageBack(insuranceImageBackUrl)
                .notifyDays(notifyDays)
                .build();
    }

    private VehicleResponse mapToVehicleResponse(Vehicle vehicle) {
        VehicleResponse.VehicleResponseBuilder builder = VehicleResponse.builder()
                .id(vehicle.getId())
                .plateNumber(vehicle.getPlateNumber())
                .vehicleType(vehicle.getVehicleType())
                .brand(vehicle.getBrand())
                .model(vehicle.getModel())
                .manufactureYear(vehicle.getManufactureYear())
                .color(vehicle.getColor())
                .chassisNumber(vehicle.getChassisNumber())
                .engineNumber(vehicle.getEngineNumber())
                .createdAt(vehicle.getCreatedAt());

        // Add owner info
        addOwnerInfo(builder, vehicle);

        return builder.build();
    }

    public VehicleResponse mapToVehicleResponseWithRelatedIds(Vehicle vehicle) {
        Long registrationId = vehicleRegistrationRepository.findByVehicleId(vehicle.getId())
                .stream()
                .findFirst()
                .map(VehicleRegistration::getId)
                .orElse(null);

        Long insuranceId = vehicleInsuranceRepository.findByVehicleId(vehicle.getId())
                .stream()
                .findFirst()
                .map(VehicleInsurance::getId)
                .orElse(null);

        Long maintenanceId = vehicleMaintenanceRepository.findByVehicleId(vehicle.getId())
                .stream()
                .findFirst()
                .map(VehicleMaintenance::getId)
                .orElse(null);

        VehicleResponse.VehicleResponseBuilder builder = VehicleResponse.builder()
                .id(vehicle.getId())
                .plateNumber(vehicle.getPlateNumber())
                .vehicleType(vehicle.getVehicleType())
                .brand(vehicle.getBrand())
                .model(vehicle.getModel())
                .manufactureYear(vehicle.getManufactureYear())
                .color(vehicle.getColor())
                .chassisNumber(vehicle.getChassisNumber())
                .engineNumber(vehicle.getEngineNumber())
                .createdAt(vehicle.getCreatedAt())
                .registrationId(registrationId)
                .insuranceId(insuranceId)
                .maintenanceId(maintenanceId);

        // Add owner info
        addOwnerInfo(builder, vehicle);

        return builder.build();
    }

    private void addOwnerInfo(VehicleResponse.VehicleResponseBuilder builder, Vehicle vehicle) {
        User owner = vehicle.getUser();
        if (owner != null) {
            builder.ownerId(owner.getId())
                    .ownerEmail(owner.getEmail());

            // Get profile for fullName and phone
            UserProfile profile = owner.getUserProfile();
            if (profile != null) {
                builder.ownerFullName(profile.getFullName())
                        .ownerPhone(profile.getPhone());
            }
        }
    }

    // ========== ADMIN METHODS - Access all vehicles regardless of owner ==========

    /**
     * [ADMIN] Get all vehicles in the system with optional filters
     * No ownership restrictions
     */
    public List<VehicleResponse> getAllVehiclesForAdmin(
            String plateNumber,
            String chassisNumber,
            String brand,
            LicenseType vehicleType,
            Integer manufactureYear,
            Long userId) {
        log.info("Admin fetching all vehicles with filters - plate: {}, chassis: {}, brand: {}, type: {}, year: {}, userId: {}",
                plateNumber, chassisNumber, brand, vehicleType, manufactureYear, userId);
        
        return vehicleRepository.searchVehiclesForAdmin(plateNumber, chassisNumber, brand, vehicleType, manufactureYear, userId)
                .stream()
                .map(this::mapToVehicleResponseWithRelatedIds)
                .collect(Collectors.toList());
    }

    /**
     * [ADMIN] Get any vehicle by ID
     * No ownership restrictions
     */
    public VehicleResponse getVehicleByIdForAdmin(Long vehicleId) {
        log.info("Admin fetching vehicle by ID: {}", vehicleId);
        Vehicle vehicle = vehicleRepository.findById(vehicleId)
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_FOUND));
        return mapToVehicleResponseWithRelatedIds(vehicle);
    }

    /**
     * [ADMIN] Create vehicle for any user
     * No vehicle limit restrictions
     */
    @Transactional
    public VehicleResponse createVehicleForAdmin(VehicleRequest request, Long userId) {
        log.info("Admin creating vehicle for user ID: {}", userId);

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));

        // Check if plate number already exists
        if (vehicleRepository.existsByPlateNumber(request.getPlateNumber())) {
            throw new CustomException(ErrorCode.PLATE_NUMBER_EXIST);
        }

        // Create new vehicle (no vehicle limit check for admin)
        Vehicle vehicle = Vehicle.builder()
                .user(user)
                .plateNumber(request.getPlateNumber())
                .vehicleType(request.getVehicleType())
                .manufactureYear(request.getManufactureYear())
                .color(request.getColor())
                .chassisNumber(request.getChassisNumber())
                .engineNumber(request.getEngineNumber())
                .brand(request.getBrand())
                .model(request.getModel())
                .build();

        Vehicle savedVehicle = vehicleRepository.save(vehicle);
        log.info("Admin created vehicle with ID: {}", savedVehicle.getId());

        return mapToVehicleResponseWithRelatedIds(savedVehicle);
    }

    /**
     * [ADMIN] Update any vehicle
     * No ownership restrictions
     */
    @Transactional
    public VehicleResponse updateVehicleForAdmin(Long vehicleId, VehicleRequest request) {
        log.info("Admin updating vehicle ID: {}", vehicleId);

        Vehicle vehicle = vehicleRepository.findById(vehicleId)
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_FOUND));

        // Check if new plate number conflicts with another vehicle
        if (!vehicle.getPlateNumber().equals(request.getPlateNumber()) &&
                vehicleRepository.existsByPlateNumber(request.getPlateNumber())) {
            throw new CustomException(ErrorCode.PLATE_NUMBER_EXIST);
        }

        // Update vehicle fields
        vehicle.setPlateNumber(request.getPlateNumber());
        vehicle.setVehicleType(request.getVehicleType());
        vehicle.setManufactureYear(request.getManufactureYear());
        vehicle.setColor(request.getColor());
        vehicle.setChassisNumber(request.getChassisNumber());
        vehicle.setEngineNumber(request.getEngineNumber());
        vehicle.setBrand(request.getBrand());
        vehicle.setModel(request.getModel());

        Vehicle updatedVehicle = vehicleRepository.save(vehicle);
        log.info("Admin updated vehicle ID: {}", updatedVehicle.getId());

        return mapToVehicleResponseWithRelatedIds(updatedVehicle);
    }

    /**
     * [ADMIN] Delete any vehicle
     * No ownership restrictions
     */
    @Transactional
    public void deleteVehicleForAdmin(Long vehicleId) {
        log.info("Admin deleting vehicle ID: {}", vehicleId);

        Vehicle vehicle = vehicleRepository.findById(vehicleId)
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_FOUND));

        // Delete related entities
        vehicleInsuranceRepository.deleteByVehicleId(vehicleId);
        vehicleRegistrationRepository.deleteByVehicleId(vehicleId);
        vehicleRegistrationPlanRepository.deleteByVehicleId(vehicleId);
        vehicleMaintenanceRepository.deleteByVehicleId(vehicleId);

        // Delete the vehicle
        vehicleRepository.delete(vehicle);
        log.info("Admin deleted vehicle ID: {}", vehicleId);
    }

    // ========== ADMIN METHODS - Paginated access to vehicle related data
    // ==========

    /**
     * [ADMIN] Get all registrations for a vehicle with pagination and optional date
     * filter
     */
    public Page<VehicleRegistrationResponse> getVehicleRegistrationsForAdmin(
            Long vehicleId, LocalDate startDate, LocalDate endDate, Pageable pageable) {
        log.info("Admin fetching registrations for vehicle ID: {} with dates {} - {}", vehicleId, startDate, endDate);

        // Verify vehicle exists
        vehicleRepository.findById(vehicleId)
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_FOUND));

        Page<VehicleRegistration> registrations;
        if (startDate != null && endDate != null) {
            registrations = vehicleRegistrationRepository.findByVehicleIdAndRegistrationDateBetween(
                    vehicleId, startDate, endDate, pageable);
        } else {
            registrations = vehicleRegistrationRepository.findByVehicleId(vehicleId, pageable);
        }

        return registrations.map(this::mapToVehicleRegistrationResponse);
    }

    /**
     * [ADMIN] Get all maintenances for a vehicle with pagination and optional
     * service type filter
     */
    public Page<VehicleMaintenanceResponse> getVehicleMaintenancesForAdmin(
            Long vehicleId, String serviceType, Pageable pageable) {
        log.info("Admin fetching maintenances for vehicle ID: {} with serviceType: {}", vehicleId, serviceType);

        // Verify vehicle exists
        vehicleRepository.findById(vehicleId)
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_FOUND));

        Page<VehicleMaintenance> maintenances;
        if (serviceType != null && !serviceType.isBlank()) {
            maintenances = vehicleMaintenanceRepository.findByVehicleIdAndServiceTypeContainingIgnoreCase(
                    vehicleId, serviceType, pageable);
        } else {
            maintenances = vehicleMaintenanceRepository.findByVehicleId(vehicleId, pageable);
        }

        return maintenances.map(this::mapToVehicleMaintenanceResponse);
    }

    /**
     * [ADMIN] Get all insurances for a vehicle with pagination and optional date
     * filter
     */
    public Page<VehicleInsuranceResponse> getVehicleInsurancesForAdmin(
            Long vehicleId, LocalDate startDate, LocalDate endDate, Pageable pageable) {
        log.info("Admin fetching insurances for vehicle ID: {} with dates {} - {}", vehicleId, startDate, endDate);

        // Verify vehicle exists
        vehicleRepository.findById(vehicleId)
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_FOUND));

        Page<VehicleInsurance> insurances;
        if (startDate != null && endDate != null) {
            insurances = vehicleInsuranceRepository.findByVehicleIdAndIssueDateBetween(
                    vehicleId, startDate, endDate, pageable);
        } else {
            insurances = vehicleInsuranceRepository.findByVehicleId(vehicleId, pageable);
        }

        return insurances.map(this::mapToVehicleInsuranceResponse);
    }

    /**
     * [STAFF] Get all vehicle registrations (inspections) for staff's registration center
     */
    public Page<VehicleRegistrationResponse> getRegistrationsByStaffCenter(String authToken, Pageable pageable) {
        // Extract userId from token
        Long userId = jwtUtil.getUserIdFromToken(authToken.substring(7));
        
        // Get user and their registration center
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        
        UserProfile profile = user.getUserProfile();
        if (profile == null || profile.getRegistrationCenter() == null) {
            throw new CustomException(ErrorCode.STAFF_CENTER_MISMATCH);
        }
        
        Long centerId = profile.getRegistrationCenter().getId();
        log.info("Staff user {} fetching registrations for center ID: {}", userId, centerId);
        
        // Get all registrations for this center
        Page<VehicleRegistration> registrations = vehicleRegistrationRepository
                .findByCenterId(centerId, pageable);
        
        return registrations.map(this::mapToVehicleRegistrationResponse);
    }

    /**
     * [STAFF/ADMIN] Get vehicle registration detail by ID
     */
    public VehicleRegistrationResponse getRegistrationDetail(Long registrationId, String authToken) {
        // Extract userId from token
        Long userId = jwtUtil.getUserIdFromToken(authToken.substring(7));
        
        // Get the registration
        VehicleRegistration registration = vehicleRegistrationRepository.findById(registrationId)
                .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        
        // For staff, verify they belong to the same center
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        
        // Check if user is ADMIN or belongs to the same center
        boolean isAdmin = user.getRole().getName().equals("ROLE_ADMIN") || 
                         user.getRole().getName().equals("ROLE_SYS_ADMIN");
        
        if (!isAdmin) {
            UserProfile profile = user.getUserProfile();
            if (profile == null || profile.getRegistrationCenter() == null) {
                throw new CustomException(ErrorCode.STAFF_CENTER_MISMATCH);
            }
            
            Long userCenterId = profile.getRegistrationCenter().getId();
            Long registrationCenterId = registration.getCenter() != null ? 
                    registration.getCenter().getId() : null;
            
            if (registrationCenterId == null || !registrationCenterId.equals(userCenterId)) {
                throw new CustomException(ErrorCode.STAFF_CENTER_MISMATCH);
            }
        }
        
        log.info("User {} accessed registration detail: {}", userId, registrationId);
        return mapToVehicleRegistrationResponse(registration);
    }
}
