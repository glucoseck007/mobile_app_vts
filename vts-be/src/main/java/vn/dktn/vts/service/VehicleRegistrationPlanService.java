package vn.dktn.vts.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.dto.vehicleregistrationplan.BulkVehicleRegistrationPlanCreateRequest;
import vn.dktn.vts.dto.vehicleregistrationplan.BulkVehicleRegistrationPlanCreateResponse;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanCreateRequest;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanModeratorRequest;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanResponse;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanStatisticsResponse;

import vn.dktn.vts.entity.*;
import vn.dktn.vts.enums.VehicleRegistrationPlanStatus;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.repository.*;

import java.time.LocalDate;
import java.time.YearMonth;
import java.time.temporal.TemporalAdjusters;
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
public class VehicleRegistrationPlanService {

    @Autowired
    private VehicleRegistrationPlanRepository planRepository;

    @Autowired
    private VehicleRepository vehicleRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private RegistrationCenterRepository registrationCenterRepository;

    @Autowired
    private VehicleRegistrationRepository vehicleRegistrationRepository;

    @Autowired
    private VehicleInsuranceRepository vehicleInsuranceRepository;

    @Autowired
    private NotificationService notificationService;

    /**
     * Lấy user hiện tại từ SecurityContext
     */
    private User getCurrentUser() {
        String principal = SecurityContextHolder.getContext().getAuthentication().getName();
        try {
            Long userId = Long.parseLong(principal);
            return userRepository.findById(userId)
                    .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        } catch (NumberFormatException e) {
            return userRepository.findByEmail(principal)
                    .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        }
    }

    /**
     * Check if current user is ADMIN
     */
    private boolean isAdmin() {
        User user = getCurrentUser();
        Role role = user.getRole();
        return role != null && role.getName() != null && role.getName().equals(Role.RoleName.ROLE_ADMIN);
    }

    /**
     * Lấy trung tâm đăng kiểm của nhân viên
     * Returns null for ADMIN users (they have access to all centers)
     */
    private RegistrationCenter getStaffCenter() {
        User user = getCurrentUser();

        // Admin users don't need a center - they can access all
        Role role = user.getRole();
        if (role != null && role.getName() != null && role.getName().equals(Role.RoleName.ROLE_ADMIN)) {
            return null;
        }

        UserProfile profile = user.getUserProfile();
        if (profile == null || profile.getRegistrationCenter() == null) {
            throw new CustomException(ErrorCode.STAFF_CENTER_NOT_CONFIGURED);
        }
        return profile.getRegistrationCenter();
    }

    /**
     * Người dùng tạo kế hoạch đăng kiểm cho xe của mình
     */
    @Transactional
    public VehicleRegistrationPlanResponse createPlan(VehicleRegistrationPlanCreateRequest request) {
        User user = getCurrentUser();

        // Kiểm tra xe thuộc về user
        Vehicle vehicle = vehicleRepository.findByIdAndUser(request.getVehicleId(), user)
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_FOUND));

        // Check premium access - free users can only access their first vehicle
        if (!user.isPremium()) {
            Vehicle firstVehicle = vehicleRepository.findFirstByUserOrderByCreatedAtAsc(user)
                    .orElse(null);
            if (firstVehicle == null || !firstVehicle.getId().equals(vehicle.getId())) {
                throw new CustomException(ErrorCode.VEHICLE_NOT_ACCESSIBLE);
            }
        }

        // Kiểm tra xe đã có kế hoạch đăng kiểm trong ngày này chưa
        if (planRepository.existsByVehicleIdAndPlannedDate(vehicle.getId(), request.getPlannedDate())) {
            throw new CustomException(ErrorCode.PLAN_DUPLICATE_DATE);
        }

        VehicleRegistrationPlan plan = VehicleRegistrationPlan.builder()
                .vehicle(vehicle)
                .user(user)
                .plannedDate(request.getPlannedDate())
                .status(null) // null = pending
                .build();

        // Set center (required)
        RegistrationCenter center = registrationCenterRepository.findById(request.getCenterId())
                .orElseThrow(() -> new CustomException(ErrorCode.CENTER_NOT_FOUND));
        plan.setCenter(center);

        VehicleRegistrationPlan savedPlan = planRepository.save(plan);
        log.info("User {} created registration plan {} for vehicle {}", user.getId(), savedPlan.getId(),
                vehicle.getId());

        return mapToResponse(savedPlan);
    }

    /**
     * Tạo kế hoạch đăng kiểm hàng loạt cho nhiều xe cùng lúc
     * Dành cho người dùng doanh nghiệp (ROLE_ENTERPRISE_USER) quản lý đội xe
     */
    @Transactional
    public BulkVehicleRegistrationPlanCreateResponse createBulkPlans(BulkVehicleRegistrationPlanCreateRequest request) {
        User user = getCurrentUser();

        // Kiểm tra trung tâm đăng kiểm tồn tại
        RegistrationCenter center = registrationCenterRepository.findById(request.getCenterId())
                .orElseThrow(() -> new CustomException(ErrorCode.CENTER_NOT_FOUND));

        List<VehicleRegistrationPlanResponse> successPlans = new java.util.ArrayList<>();
        List<BulkVehicleRegistrationPlanCreateResponse.FailedVehicle> failedVehicles = new java.util.ArrayList<>();

        for (Long vehicleId : request.getVehicleIds()) {
            try {
                // Tìm xe thuộc quyền sở hữu của user (hoặc xe mà user là enterprise owner)
                Optional<Vehicle> vehicleOpt = vehicleRepository.findByIdAndUser(vehicleId, user);

                // Nếu không tìm thấy, thử tìm xe mà user là enterprise owner
                if (vehicleOpt.isEmpty()) {
                    vehicleOpt = vehicleRepository.findById(vehicleId)
                            .filter(v -> v.getEnterpriseOwner() != null &&
                                    v.getEnterpriseOwner().getId().equals(user.getId()));
                }

                if (vehicleOpt.isEmpty()) {
                    failedVehicles.add(BulkVehicleRegistrationPlanCreateResponse.FailedVehicle.builder()
                            .vehicleId(vehicleId)
                            .reason("Xe không tồn tại hoặc không thuộc quyền sở hữu")
                            .errorCode("VEHICLE_NOT_FOUND")
                            .build());
                    continue;
                }

                Vehicle vehicle = vehicleOpt.get();

                // Check premium access for non-enterprise users
                Role role = user.getRole();
                boolean isEnterpriseUser = role != null && role.getName() != null &&
                        role.getName().equals(Role.RoleName.ROLE_ENTERPRISE_USER);

                if (!isEnterpriseUser && !user.isPremium()) {
                    Vehicle firstVehicle = vehicleRepository.findFirstByUserOrderByCreatedAtAsc(user)
                            .orElse(null);
                    if (firstVehicle == null || !firstVehicle.getId().equals(vehicle.getId())) {
                        failedVehicles.add(BulkVehicleRegistrationPlanCreateResponse.FailedVehicle.builder()
                                .vehicleId(vehicleId)
                                .plateNumber(vehicle.getPlateNumber())
                                .reason("Xe chỉ dành cho người dùng premium hoặc doanh nghiệp")
                                .errorCode("VEHICLE_NOT_ACCESSIBLE")
                                .build());
                        continue;
                    }
                }

                // Kiểm tra xe đã có kế hoạch đăng kiểm trong ngày này chưa
                if (planRepository.existsByVehicleIdAndPlannedDate(vehicle.getId(), request.getPlannedDate())) {
                    failedVehicles.add(BulkVehicleRegistrationPlanCreateResponse.FailedVehicle.builder()
                            .vehicleId(vehicleId)
                            .plateNumber(vehicle.getPlateNumber())
                            .reason("Xe đã có kế hoạch đăng kiểm trong ngày này")
                            .errorCode("PLAN_DUPLICATE_DATE")
                            .build());
                    continue;
                }

                // Tạo kế hoạch
                VehicleRegistrationPlan plan = VehicleRegistrationPlan.builder()
                        .vehicle(vehicle)
                        .user(user)
                        .plannedDate(request.getPlannedDate())
                        .status(null) // null = pending
                        .note(request.getNote())
                        .center(center)
                        .build();

                VehicleRegistrationPlan savedPlan = planRepository.save(plan);
                successPlans.add(mapToResponse(savedPlan));

                log.info("User {} created bulk registration plan {} for vehicle {}",
                        user.getId(), savedPlan.getId(), vehicle.getId());

            } catch (Exception e) {
                log.error("Error creating plan for vehicle {}: {}", vehicleId, e.getMessage());
                String plateNumber = null;
                try {
                    plateNumber = vehicleRepository.findById(vehicleId)
                            .map(Vehicle::getPlateNumber)
                            .orElse(null);
                } catch (Exception ignored) {
                }

                failedVehicles.add(BulkVehicleRegistrationPlanCreateResponse.FailedVehicle.builder()
                        .vehicleId(vehicleId)
                        .plateNumber(plateNumber)
                        .reason(e.getMessage())
                        .errorCode("UNKNOWN_ERROR")
                        .build());
            }
        }

        return BulkVehicleRegistrationPlanCreateResponse.builder()
                .successPlans(successPlans)
                .failedVehicles(failedVehicles)
                .totalProcessed(request.getVehicleIds().size())
                .successCount(successPlans.size())
                .failedCount(failedVehicles.size())
                .build();
    }

    /**
     * Người dùng xem danh sách kế hoạch của mình
     */
    public List<VehicleRegistrationPlanResponse> getUserPlans() {
        User user = getCurrentUser();
        List<VehicleRegistrationPlan> plans = planRepository.findByUserOrderByCreatedAtDesc(user);
        return plans.stream().map(this::mapToResponse).collect(Collectors.toList());
    }

    /**
     * Người dùng xem chi tiết một kế hoạch
     */
    public VehicleRegistrationPlanResponse getPlanById(Long planId) {
        User user = getCurrentUser();
        VehicleRegistrationPlan plan = planRepository.findById(planId)
                .orElseThrow(() -> new CustomException(ErrorCode.PLAN_NOT_FOUND));
        return mapToResponse(plan);
    }

    /**
     * Doanh nghiệp xem tất cả kế hoạch của các xe thuộc doanh nghiệp
     * API: GET /api/registration-plans/enterprise
     */
    public List<VehicleRegistrationPlanResponse> getEnterpriseOwnedPlans() {
        User user = getCurrentUser();

        // Lấy tất cả kế hoạch của các xe mà user là enterprise owner
        List<VehicleRegistrationPlan> plans = planRepository.findByVehicle_EnterpriseOwnerOrderByCreatedAtDesc(user);

        return plans.stream().map(this::mapToResponse).collect(Collectors.toList());
    }

    /**
     * Doanh nghiệp xem tất cả kế hoạch của một xe cụ thể
     * API: GET /api/registration-plans/enterprise/vehicle/{vehicleId}
     */
    public List<VehicleRegistrationPlanResponse> getEnterpriseVehiclePlans(Long vehicleId) {
        User user = getCurrentUser();

        // Kiểm tra xe có tồn tại không
        Vehicle vehicle = vehicleRepository.findById(vehicleId)
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_FOUND));

        // Kiểm tra xe có thuộc doanh nghiệp không
        if (vehicle.getEnterpriseOwner() == null ||
                !vehicle.getEnterpriseOwner().getId().equals(user.getId())) {
            throw new CustomException(ErrorCode.VEHICLE_NOT_FOUND);
        }

        // Lấy tất cả kế hoạch của xe này, sắp xếp theo thời gian tạo giảm dần
        List<VehicleRegistrationPlan> plans = planRepository.findByVehicleOrderByCreatedAtDesc(vehicle);

        return plans.stream().map(this::mapToResponse).collect(Collectors.toList());
    }

    /**
     * Doanh nghiệp tìm kiếm và lọc kế hoạch của các xe thuộc doanh nghiệp
     * API: GET /api/registration-plans/enterprise/search
     */
    public Page<VehicleRegistrationPlanResponse> searchEnterpriseOwnedPlans(
            VehicleRegistrationPlanStatus status,
            Boolean pendingOnly,
            String plateNumber,
            LocalDate fromDate,
            LocalDate toDate,
            Pageable pageable) {

        User user = getCurrentUser();

        // Tìm kiếm kế hoạch của các xe thuộc doanh nghiệp
        Page<VehicleRegistrationPlan> plans = planRepository.searchPlansByEnterpriseOwner(
                user.getId(),
                status,
                pendingOnly != null && pendingOnly,
                plateNumber,
                fromDate,
                toDate,
                pageable);

        return plans.map(this::mapToResponse);
    }

    /**
     * Cập nhật kế hoạch đăng kiểm
     * API: PUT /api/registration-plans/{planId}
     */
    @Transactional
    public VehicleRegistrationPlanResponse updatePlan(Long planId, VehicleRegistrationPlanCreateRequest request) {
        User user = getCurrentUser();

        VehicleRegistrationPlan plan = planRepository.findById(planId)
                .orElseThrow(() -> new CustomException(ErrorCode.PLAN_NOT_FOUND));

        // Kiểm tra quyền sở hữu (user hoặc enterprise owner)
        boolean isOwner = plan.getUser().getId().equals(user.getId());
        boolean isEnterpriseOwner = plan.getVehicle().getEnterpriseOwner() != null &&
                plan.getVehicle().getEnterpriseOwner().getId().equals(user.getId());

        if (!isOwner && !isEnterpriseOwner) {
            throw new CustomException(ErrorCode.PLAN_NOT_FOUND);
        }

        // Chỉ cho phép cập nhật kế hoạch đang PENDING
        if (plan.getStatus() != null) {
            throw new CustomException(ErrorCode.PLAN_ALREADY_PROCESSED);
        }

        // Kiểm tra xe đã có kế hoạch đăng kiểm khác trong ngày mới này chưa (trừ chính kế hoạch này)
        boolean hasDuplicateDate = planRepository.findByVehicle(plan.getVehicle())
                .stream()
                .anyMatch(existingPlan ->
                        !existingPlan.getId().equals(plan.getId()) &&
                                existingPlan.getPlannedDate().equals(request.getPlannedDate()));

        if (hasDuplicateDate) {
            throw new CustomException(ErrorCode.PLAN_DUPLICATE_DATE);
        }

        // Cập nhật thông tin
        plan.setPlannedDate(request.getPlannedDate());

        // Cập nhật trung tâm nếu thay đổi
        RegistrationCenter newCenter = registrationCenterRepository.findById(request.getCenterId())
                .orElseThrow(() -> new CustomException(ErrorCode.CENTER_NOT_FOUND));
        plan.setCenter(newCenter);

        VehicleRegistrationPlan savedPlan = planRepository.save(plan);
        log.info("Updated registration plan {} by user {}", planId, user.getId());

        return mapToResponse(savedPlan);
    }

    /**
     * Hủy kế hoạch đăng kiểm
     * API: DELETE /api/registration-plans/{planId}
     */
    @Transactional
    public void cancelPlan(Long planId) {
        User user = getCurrentUser();

        VehicleRegistrationPlan plan = planRepository.findById(planId)
                .orElseThrow(() -> new CustomException(ErrorCode.PLAN_NOT_FOUND));

        // Kiểm tra quyền sở hữu
        boolean isOwner = plan.getUser().getId().equals(user.getId());
        boolean isEnterpriseOwner = plan.getVehicle().getEnterpriseOwner() != null &&
                plan.getVehicle().getEnterpriseOwner().getId().equals(user.getId());

        if (!isOwner && !isEnterpriseOwner) {
            throw new CustomException(ErrorCode.PLAN_NOT_FOUND);
        }

        // Không thể xóa kế hoạch đã hoàn thành
        if (plan.getStatus() == VehicleRegistrationPlanStatus.COMPLETED) {
            throw new CustomException(ErrorCode.PLAN_ALREADY_COMPLETED);
        }

        planRepository.delete(plan);
        log.info("Deleted registration plan {} by user {}", planId, user.getId());
    }

    /**
     * Moderator tìm kiếm và lọc các kế hoạch
     */
    public Page<VehicleRegistrationPlanResponse> searchPlans(
            VehicleRegistrationPlanStatus status,
            Boolean pendingOnly,
            Long vehicleId,
            String plateNumber,
            LocalDate fromDate,
            LocalDate toDate,
            Pageable pageable) {

        Page<VehicleRegistrationPlan> plans = planRepository.searchPlans(
                status,
                pendingOnly != null && pendingOnly,
                vehicleId,
                plateNumber,
                fromDate,
                toDate,
                pageable);

        return plans.map(this::mapToResponse);
    }

    /**
     * Nhân viên trung tâm tìm kiếm kế hoạch thuộc trung tâm của mình
     * ADMIN can access all plans
     */
    public Page<VehicleRegistrationPlanResponse> searchPlansForStaff(
            VehicleRegistrationPlanStatus status,
            Boolean pendingOnly,
            String plateNumber,
            LocalDate fromDate,
            LocalDate toDate,
            Pageable pageable) {

        // Admin can access all plans
        if (isAdmin()) {
            return searchPlans(status, pendingOnly, null, plateNumber, fromDate, toDate, pageable);
        }

        RegistrationCenter center = getStaffCenter();

        Page<VehicleRegistrationPlan> plans = planRepository.searchPlansByCenter(
                center.getId(),
                status,
                pendingOnly != null && pendingOnly,
                plateNumber,
                fromDate,
                toDate,
                pageable);

        return plans.map(this::mapToResponse);
    }

    /**
     * Nhân viên trung tâm duyệt kế hoạch (chỉ duyệt được kế hoạch thuộc trung tâm
     * của mình). ADMIN can moderate any plan.
     */
    @Transactional
    public VehicleRegistrationPlanResponse moderatePlanAsStaff(Long planId,
                                                               VehicleRegistrationPlanModeratorRequest request) {
        RegistrationCenter staffCenter = getStaffCenter();

        VehicleRegistrationPlan plan = planRepository.findById(planId)
                .orElseThrow(() -> new CustomException(ErrorCode.PLAN_NOT_FOUND));

        // Admin can moderate any plan, staff can only moderate their center's plans
        if (staffCenter != null) {
            if (plan.getCenter() == null || !plan.getCenter().getId().equals(staffCenter.getId())) {
                throw new CustomException(ErrorCode.STAFF_CENTER_MISMATCH);
            }
        }

        // Kiểm tra kế hoạch chưa được xử lý
        if (plan.getStatus() != null) {
            throw new CustomException(ErrorCode.PLAN_ALREADY_PROCESSED);
        }

        if (request.getAccept()) {
            plan.setStatus(VehicleRegistrationPlanStatus.ACCEPTED);
            plan.setNote(request.getNote());
            log.info("Plan {} accepted by staff", planId);
        } else {
            // Khi từ chối, note là bắt buộc
            if (request.getNote() == null || request.getNote().trim().isEmpty()) {
                throw new CustomException(ErrorCode.PLAN_REJECTION_NOTE_REQUIRED);
            }
            plan.setStatus(VehicleRegistrationPlanStatus.REJECTED);
            plan.setNote(request.getNote());
            log.info("Plan {} rejected by staff with note: {}", planId, request.getNote());
        }

        VehicleRegistrationPlan savedPlan = planRepository.save(plan);

        // Send push notification to user
        if (request.getAccept()) {
            notificationService.sendPlanAcceptedNotification(savedPlan);
        } else {
            notificationService.sendPlanRejectedNotification(savedPlan);
        }

        return mapToResponse(savedPlan);
    }

    /**
     * Lấy chi tiết kế hoạch cho nhân viên (bao gồm thông tin đầy đủ)
     * ADMIN can view any plan details
     */
    public VehicleRegistrationPlanResponse getPlanDetailForStaff(Long planId) {
        RegistrationCenter staffCenter = getStaffCenter();
        VehicleRegistrationPlan plan = planRepository.findById(planId)
                .orElseThrow(() -> new CustomException(ErrorCode.PLAN_NOT_FOUND));

        // Admin can view any plan, staff can only view their center's plans
        if (staffCenter != null) {
            if (plan.getCenter() == null || !plan.getCenter().getId().equals(staffCenter.getId())) {
                throw new CustomException(ErrorCode.STAFF_CENTER_MISMATCH);
            }
        }

        return mapToResponse(plan);
    }

    /**
     * Đánh dấu kế hoạch là đã hoàn thành (được gọi khi tạo đăng kiểm)
     */
    @Transactional
    public void completePlan(Long planId) {
        VehicleRegistrationPlan plan = planRepository.findById(planId)
                .orElseThrow(() -> new CustomException(ErrorCode.PLAN_NOT_FOUND));

        if (plan.getStatus() != VehicleRegistrationPlanStatus.ACCEPTED) {
            throw new CustomException(ErrorCode.PLAN_NOT_ACCEPTED);
        }

        plan.setStatus(VehicleRegistrationPlanStatus.COMPLETED);
        planRepository.save(plan);
        log.info("Plan {} marked as completed", planId);
    }

    /**
     * Lấy kế hoạch theo ID (cho internal use)
     */
    public VehicleRegistrationPlan getPlanEntity(Long planId) {
        return planRepository.findById(planId)
                .orElseThrow(() -> new CustomException(ErrorCode.PLAN_NOT_FOUND));
    }

    /**
     * Chuyển đổi entity sang response DTO
     */
    private VehicleRegistrationPlanResponse mapToResponse(VehicleRegistrationPlan plan) {
        Vehicle vehicle = plan.getVehicle();
        User user = plan.getUser();
        UserProfile profile = user.getUserProfile();

        // Lấy thông tin bảo hiểm mới nhất
        Optional<VehicleInsurance> latestInsurance = vehicleInsuranceRepository
                .findFirstByVehicleIdOrderByIssueDateDesc(vehicle.getId());

        // Lấy thông tin đăng kiểm mới nhất
        Optional<VehicleRegistration> latestRegistration = vehicleRegistrationRepository
                .findFirstByVehicleIdOrderByRegistrationDateDesc(vehicle.getId());

        LocalDate today = LocalDate.now();

        return VehicleRegistrationPlanResponse.builder()
                // Thông tin chung
                .id(plan.getId())
                .plannedDate(plan.getPlannedDate())
                .status(plan.getStatus() != null ? plan.getStatus().name() : "PENDING")
                .note(plan.getNote())
                .createdAt(plan.getCreatedAt())
                .updatedAt(plan.getUpdatedAt())

                // Thông tin người dùng
                .user(VehicleRegistrationPlanResponse.UserInfo.builder()
                        .id(user.getId())
                        .email(user.getEmail())
                        .phone(profile != null ? profile.getPhone() : null)
                        .fullName(profile != null ? profile.getFullName() : null)
                        .build())

                // Thông tin trung tâm
                .center(plan.getCenter() != null ? VehicleRegistrationPlanResponse.CenterInfo.builder()
                        .id(plan.getCenter().getId())
                        .name(plan.getCenter().getName())
                        .address(plan.getCenter().getAddress())
                        .build() : null)

                // Thông tin xe
                .vehicle(VehicleRegistrationPlanResponse.VehicleInfo.builder()
                        .id(vehicle.getId())
                        .plateNumber(vehicle.getPlateNumber())
                        .vehicleType(vehicle.getVehicleType() != null ? vehicle.getVehicleType().name() : null)
                        .manufactureYear(vehicle.getManufactureYear())
                        .color(vehicle.getColor())
                        .chassisNumber(vehicle.getChassisNumber())
                        .engineNumber(vehicle.getEngineNumber())
                        .build())

                // Thông tin bảo hiểm
                .latestInsurance(latestInsurance.map(ins -> {
                    Long daysUntilExpiry = null;
                    Boolean isValid = false;
                    if (ins.getExpiryDate() != null) {
                        daysUntilExpiry = java.time.temporal.ChronoUnit.DAYS.between(today, ins.getExpiryDate());
                        isValid = ins.getExpiryDate().isAfter(today) || ins.getExpiryDate().isEqual(today);
                    }
                    return VehicleRegistrationPlanResponse.InsuranceInfo.builder()
                            .id(ins.getId())
                            .issueDate(ins.getIssueDate())
                            .expiryDate(ins.getExpiryDate())
                            .isValid(isValid)
                            .daysUntilExpiry(daysUntilExpiry)
                            .imageFront(ins.getInsuranceImageFront())
                            .imageBack(ins.getInsuranceImageBack())
                            .notifyDays(ins.getNotifyDays())
                            .build();
                }).orElse(null))

                // Thông tin đăng kiểm
                .latestRegistration(latestRegistration.map(reg -> {
                    Long daysUntilExpiry = null;
                    Boolean isValid = false;
                    if (reg.getExpiryDate() != null) {
                        daysUntilExpiry = java.time.temporal.ChronoUnit.DAYS.between(today, reg.getExpiryDate());
                        isValid = reg.getExpiryDate().isAfter(today) || reg.getExpiryDate().isEqual(today);
                    }
                    return VehicleRegistrationPlanResponse.RegistrationInfo.builder()
                            .id(reg.getId())
                            .registrationDate(reg.getRegistrationDate())
                            .expiryDate(reg.getExpiryDate())
                            .isValid(isValid)
                            .daysUntilExpiry(daysUntilExpiry)
                            .centerName(reg.getCenter() != null ? reg.getCenter().getName() : null)
                            .centerAddress(reg.getCenter() != null ? reg.getCenter().getAddress() : null)
                            .certificateImageFront(reg.getCertificateImageFront())
                            .certificateImageBack(reg.getCertificateImageBack())
                            .notifyDays(reg.getNotifyDays())
                            .build();
                }).orElse(null))
                .build();
    }

    /**
     * Thống kê tổng quan cho moderator/admin
     */
    public VehicleRegistrationPlanStatisticsResponse getOverallStatistics() {
        LocalDate today = LocalDate.now();
        LocalDate startOfWeek = today.with(TemporalAdjusters.previousOrSame(java.time.DayOfWeek.MONDAY));
        LocalDate startOfMonth = today.withDayOfMonth(1);
        LocalDate endOfMonth = today.with(TemporalAdjusters.lastDayOfMonth());

        // Tổng số kế hoạch
        long totalPlans = planRepository.count();

        // Đếm theo trạng thái
        long pendingPlans = planRepository.countPendingPlans();
        long acceptedPlans = planRepository.countByStatus(VehicleRegistrationPlanStatus.ACCEPTED);
        long rejectedPlans = planRepository.countByStatus(VehicleRegistrationPlanStatus.REJECTED);
        long completedPlans = planRepository.countByStatus(VehicleRegistrationPlanStatus.COMPLETED);

        // Đếm theo thời gian
        long todayPlans = planRepository.countByPlannedDateBetween(today, today);
        long thisWeekPlans = planRepository.countByPlannedDateBetween(startOfWeek, today);
        long thisMonthPlans = planRepository.countByPlannedDateBetween(startOfMonth, endOfMonth);

        // Tính tỷ lệ chấp nhận/từ chối
        long processedPlans = acceptedPlans + rejectedPlans;
        double acceptanceRate = processedPlans > 0 ? (acceptedPlans * 100.0 / processedPlans) : 0.0;
        double rejectionRate = processedPlans > 0 ? (rejectedPlans * 100.0 / processedPlans) : 0.0;

        // Thống kê theo trạng thái
        Map<String, Long> statusBreakdown = new HashMap<>();
        statusBreakdown.put("PENDING", pendingPlans);
        statusBreakdown.put("ACCEPTED", acceptedPlans);
        statusBreakdown.put("REJECTED", rejectedPlans);
        statusBreakdown.put("COMPLETED", completedPlans);

        // Thống kê theo tháng (6 tháng gần nhất)
        List<MonthlyStatistic> monthlyBreakdown = new LinkedList<>();
        LocalDate monthStart = today.withDayOfMonth(1);
        for (int i = 1; i <= 6; i++) {
            MonthlyStatistic stat = new MonthlyStatistic();
            stat.setMonth(YearMonth.from(monthStart).toString());
            LocalDate monthEnd = monthStart.plusMonths(1);
            stat.setAccepted(planRepository.countByPlannedDateBetweenAndStatus(monthStart, monthEnd, VehicleRegistrationPlanStatus.ACCEPTED));
            stat.setRejected(planRepository.countByPlannedDateBetweenAndStatus(monthStart, monthEnd, VehicleRegistrationPlanStatus.REJECTED));
            stat.setCompleted(planRepository.countByPlannedDateBetweenAndStatus(monthStart, monthEnd, VehicleRegistrationPlanStatus.COMPLETED));
            stat.setPending(planRepository.countPendingPlansByPlannedDateBetween(monthStart, monthEnd));
            stat.setTotal(stat.getAccepted() + stat.getRejected() + stat.getCompleted() + stat.getPending());
            monthlyBreakdown.add(stat);
            monthStart = monthStart.minusMonths(1);
        }

        return VehicleRegistrationPlanStatisticsResponse.builder()
                .totalPlans(totalPlans)
                .pendingPlans(pendingPlans)
                .acceptedPlans(acceptedPlans)
                .rejectedPlans(rejectedPlans)
                .completedPlans(completedPlans)
                .todayPlans(todayPlans)
                .thisWeekPlans(thisWeekPlans)
                .thisMonthPlans(thisMonthPlans)
                .acceptanceRate(Math.round(acceptanceRate * 100.0) / 100.0)
                .rejectionRate(Math.round(rejectionRate * 100.0) / 100.0)
                .statusBreakdown(statusBreakdown)
                .monthlyBreakdown(monthlyBreakdown)
                .build();
    }

    /**
     * Thống kê cho nhân viên trung tâm (chỉ thống kê trung tâm của họ)
     */
    public VehicleRegistrationPlanStatisticsResponse getStatisticsForStaff() {
        // Admin can see overall statistics
        if (isAdmin()) {
            return getOverallStatistics();
        }

        RegistrationCenter center = getStaffCenter();
        Long centerId = center.getId();

        LocalDate today = LocalDate.now();
        LocalDate startOfWeek = today.with(TemporalAdjusters.previousOrSame(java.time.DayOfWeek.MONDAY));
        LocalDate startOfMonth = today.withDayOfMonth(1);
        LocalDate endOfMonth = today.with(TemporalAdjusters.lastDayOfMonth());

        // Tổng số kế hoạch của trung tâm
        long totalPlans = planRepository.countByCenterId(centerId);

        // Đếm theo trạng thái
        long pendingPlans = planRepository.countPendingPlansByCenter(centerId);
        long acceptedPlans = planRepository.countByCenterIdAndStatus(centerId, VehicleRegistrationPlanStatus.ACCEPTED);
        long rejectedPlans = planRepository.countByCenterIdAndStatus(centerId, VehicleRegistrationPlanStatus.REJECTED);
        long completedPlans = planRepository.countByCenterIdAndStatus(centerId,
                VehicleRegistrationPlanStatus.COMPLETED);

        // Đếm theo thời gian
        long todayPlans = planRepository.countByCenterIdAndPlannedDateBetween(centerId, today, today);
        long thisWeekPlans = planRepository.countByCenterIdAndPlannedDateBetween(centerId, startOfWeek, today);
        long thisMonthPlans = planRepository.countByCenterIdAndPlannedDateBetween(centerId, startOfMonth, endOfMonth);

        // Tính tỷ lệ chấp nhận/từ chối
        long processedPlans = acceptedPlans + rejectedPlans;
        double acceptanceRate = processedPlans > 0 ? (acceptedPlans * 100.0 / processedPlans) : 0.0;
        double rejectionRate = processedPlans > 0 ? (rejectedPlans * 100.0 / processedPlans) : 0.0;

        // Thống kê theo trạng thái
        Map<String, Long> statusBreakdown = new HashMap<>();
        statusBreakdown.put("PENDING", pendingPlans);
        statusBreakdown.put("ACCEPTED", acceptedPlans);
        statusBreakdown.put("REJECTED", rejectedPlans);
        statusBreakdown.put("COMPLETED", completedPlans);

        // Thống kê theo tháng (6 tháng gần nhất)
        List<MonthlyStatistic> monthlyBreakdown = new LinkedList<>();
        LocalDate monthStart = today.withDayOfMonth(1);
        for (int i = 1; i <= 6; i++) {
            MonthlyStatistic stat = new MonthlyStatistic();
            stat.setMonth(YearMonth.from(monthStart).toString());
            LocalDate monthEnd = monthStart.plusMonths(1);
            stat.setAccepted(planRepository.countByPlannedDateBetweenAndCenterIdAndStatus(monthStart, monthEnd, centerId, VehicleRegistrationPlanStatus.ACCEPTED));
            stat.setRejected(planRepository.countByPlannedDateBetweenAndCenterIdAndStatus(monthStart, monthEnd, centerId, VehicleRegistrationPlanStatus.REJECTED));
            stat.setCompleted(planRepository.countByPlannedDateBetweenAndCenterIdAndStatus(monthStart, monthEnd, centerId, VehicleRegistrationPlanStatus.COMPLETED));
            stat.setPending(planRepository.countPendingPlansByPlannedDateBetweenAndCenterId(monthStart, monthEnd, centerId));
            stat.setTotal(stat.getAccepted() + stat.getRejected() + stat.getCompleted() + stat.getPending());
            monthlyBreakdown.add(stat);
            monthStart = monthStart.minusMonths(1);
        }

        return VehicleRegistrationPlanStatisticsResponse.builder()
                .totalPlans(totalPlans)
                .pendingPlans(pendingPlans)
                .acceptedPlans(acceptedPlans)
                .rejectedPlans(rejectedPlans)
                .completedPlans(completedPlans)
                .todayPlans(todayPlans)
                .thisWeekPlans(thisWeekPlans)
                .thisMonthPlans(thisMonthPlans)
                .acceptanceRate(Math.round(acceptanceRate * 100.0) / 100.0)
                .rejectionRate(Math.round(rejectionRate * 100.0) / 100.0)
                .statusBreakdown(statusBreakdown)
                .monthlyBreakdown(monthlyBreakdown)
                .build();
    }
}
