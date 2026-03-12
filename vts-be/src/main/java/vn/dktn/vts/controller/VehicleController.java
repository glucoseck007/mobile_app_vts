package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.vehicle.*;
import vn.dktn.vts.enums.LicenseType;
import vn.dktn.vts.service.VehicleService;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.List;

@Tag(name = "Vehicle Management", description = "Quản lý phương tiện của người dùng")
@RestController
@RequestMapping("/api/vehicles")
@SecurityRequirement(name = "Bearer Authentication")
public class VehicleController {

    @Autowired
    private VehicleService vehicleService;

    /**
     * Helper method to parse date string that can be in multiple formats
     * Supports both ISO date format (2025-09-21) and ISO datetime format
     * (2025-09-21T00:00:00.000)
     */
    private LocalDate parseFlexibleDate(String dateString) {
        if (dateString == null || dateString.trim().isEmpty()) {
            return null;
        }

        try {
            // First try to parse as LocalDate (2025-09-21)
            return LocalDate.parse(dateString);
        } catch (DateTimeParseException e1) {
            try {
                // If that fails, try to parse as LocalDateTime and extract date part
                LocalDateTime dateTime = LocalDateTime.parse(dateString);
                return dateTime.toLocalDate();
            } catch (DateTimeParseException e2) {
                try {
                    // Try with ISO formatter for datetime with milliseconds
                    LocalDateTime dateTime = LocalDateTime.parse(dateString, DateTimeFormatter.ISO_LOCAL_DATE_TIME);
                    return dateTime.toLocalDate();
                } catch (DateTimeParseException e3) {
                    throw new IllegalArgumentException("Cannot parse date: " + dateString +
                            ". Expected formats: yyyy-MM-dd or yyyy-MM-ddTHH:mm:ss[.SSS]", e3);
                }
            }
        }
    }

    @Operation(summary = "Tạo phương tiện mới", description = "Đăng ký phương tiện mới cho người dùng hiện tại. Người dùng miễn phí chỉ có thể đăng ký 1 xe, người dùng premium có thể đăng ký không giới hạn.")
    @PostMapping
    public ResponseEntity<ApiResponse<VehicleResponse>> createVehicle(@Valid @RequestBody VehicleRequest request) {
        VehicleResponse response = vehicleService.createVehicle(request);
        return ResponseEntity.ok(ApiResponse.created(response, "Tạo phương tiện thành công"));
    }

    @Operation(summary = "Lấy danh sách phương tiện", description = "Lấy danh sách phương tiện của người dùng hiện tại. Người dùng miễn phí chỉ thấy xe đầu tiên, người dùng premium thấy tất cả.")
    @GetMapping
    public ResponseEntity<ApiResponse<List<VehicleResponse>>> getUserVehicles() {
        List<VehicleResponse> vehicles = vehicleService.getUserVehicles();
        return ResponseEntity.ok(ApiResponse.success(vehicles, "Lấy danh sách phương tiện thành công"));
    }

    @Operation(summary = "Tìm kiếm phương tiện", description = "Tìm kiếm phương tiện theo biển số xe, số khung (6 ký tự cuối), loại phương tiện và năm sản xuất")
    @GetMapping("/search")
    public ResponseEntity<ApiResponse<List<VehicleResponse>>> searchVehicles(
            @RequestParam(required = false) String plateNumber,
            @RequestParam(required = false) String chassisNumber,
            @RequestParam(required = false) String brand,
            @RequestParam(required = false) LicenseType vehicleType,
            @RequestParam(required = false) Integer manufactureYear) {

        List<VehicleResponse> vehicles = vehicleService.searchVehicles(
                plateNumber, chassisNumber, brand, vehicleType, manufactureYear);

        return ResponseEntity.ok(ApiResponse.success(vehicles, "Tìm kiếm phương tiện thành công"));
    }

    @Operation(summary = "Lấy thông tin phương tiện", description = "Lấy thông tin chi tiết phương tiện theo ID. Người dùng miễn phí chỉ có thể xem xe đầu tiên của mình.")
    @GetMapping("/{vehicleId}")
    public ResponseEntity<ApiResponse<VehicleResponse>> getVehicleById(@PathVariable Long vehicleId) {
        VehicleResponse response = vehicleService.getVehicleById(vehicleId);
        return ResponseEntity.ok(ApiResponse.success(response, "Lấy thông tin phương tiện thành công"));
    }

    @Operation(summary = "Cập nhật phương tiện", description = "Cập nhật thông tin phương tiện. Người dùng miễn phí chỉ có thể cập nhật xe đầu tiên của mình.")
    @PutMapping("/{vehicleId}")
    public ResponseEntity<ApiResponse<VehicleResponse>> updateVehicle(
            @PathVariable Long vehicleId,
            @Valid @RequestBody VehicleRequest request) {
        VehicleResponse response = vehicleService.updateVehicle(vehicleId, request);
        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật phương tiện thành công"));
    }

    @Operation(summary = "Xóa phương tiện", description = "Xóa phương tiện khỏi tài khoản. Người dùng miễn phí chỉ có thể xóa xe đầu tiên của mình.")
    @DeleteMapping("/{vehicleId}")
    public ResponseEntity<ApiResponse<String>> deleteVehicle(@PathVariable Long vehicleId) {
        vehicleService.deleteVehicle(vehicleId);
        return ResponseEntity
                .ok(ApiResponse.success("Phương tiện đã được xóa thành công", "Xóa phương tiện thành công"));
    }

    @Operation(summary = "Cập nhật thông tin chi tiết phương tiện", description = "Cập nhật số khung, màu sắc và năm sản xuất của phương tiện. Người dùng miễn phí chỉ có thể cập nhật xe đầu tiên.")
    @PutMapping("/{vehicleId}/details")
    public ResponseEntity<ApiResponse<VehicleResponse>> updateVehicleDetails(
            @PathVariable Long vehicleId,
            @Valid @RequestBody VehicleDetailsRequest request) {
        VehicleResponse response = vehicleService.updateVehicleDetails(vehicleId, request);
        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật thông tin chi tiết phương tiện thành công"));
    }

    // VehicleMaintenance APIs
    @Operation(summary = "Tạo thông tin bảo dưỡng xe", description = "Tạo mới thông tin bảo dưỡng cho phương tiện. Người dùng miễn phí chỉ quản lý được xe đầu tiên.")
    @PostMapping("/{vehicleId}/maintenance")
    public ResponseEntity<ApiResponse<VehicleMaintenanceResponse>> createVehicleMaintenance(
            @PathVariable Long vehicleId,
            @Valid @RequestBody VehicleMaintenanceRequest request) {
        VehicleMaintenanceResponse response = vehicleService.createVehicleMaintenance(vehicleId, request);
        return ResponseEntity.ok(ApiResponse.created(response, "Tạo thông tin bảo dưỡng thành công"));
    }

    @Operation(summary = "Cập nhật thông tin bảo dưỡng xe", description = "Cập nhật thông tin bảo dưỡng cho phương tiện. Người dùng miễn phí chỉ quản lý được xe đầu tiên.")
    @PutMapping("/{vehicleId}/maintenance/{maintenanceId}")
    public ResponseEntity<ApiResponse<VehicleMaintenanceResponse>> updateVehicleMaintenance(
            @PathVariable Long vehicleId,
            @PathVariable Long maintenanceId,
            @Valid @RequestBody VehicleMaintenanceRequest request) {
        VehicleMaintenanceResponse response = vehicleService.updateVehicleMaintenance(vehicleId, maintenanceId,
                request);
        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật thông tin bảo dưỡng thành công"));
    }

    @Operation(summary = "Lấy danh sách bảo dưỡng xe", description = "Lấy tất cả thông tin bảo dưỡng của phương tiện. Người dùng miễn phí chỉ xem được xe đầu tiên.")
    @GetMapping("/{vehicleId}/maintenance")
    public ResponseEntity<ApiResponse<List<VehicleMaintenanceResponse>>> getVehicleMaintenances(
            @PathVariable Long vehicleId) {
        List<VehicleMaintenanceResponse> maintenances = vehicleService.getVehicleMaintenances(vehicleId);
        return ResponseEntity.ok(ApiResponse.success(maintenances, "Lấy danh sách bảo dưỡng thành công"));
    }

    @Operation(summary = "Xóa thông tin bảo dưỡng xe", description = "Xóa bản ghi bảo dưỡng của phương tiện. Người dùng miễn phí chỉ quản lý được xe đầu tiên.")
    @DeleteMapping("/{vehicleId}/maintenance/{maintenanceId}")
    public ResponseEntity<ApiResponse<String>> deleteVehicleMaintenance(
            @PathVariable Long vehicleId,
            @PathVariable Long maintenanceId) {
        vehicleService.deleteVehicleMaintenance(vehicleId, maintenanceId);
        return ResponseEntity
                .ok(ApiResponse.success("Bản ghi bảo dưỡng đã được xóa thành công", "Xóa bảo dưỡng thành công"));
    }

    // VehicleRegistration APIs
    @Operation(summary = "Cập nhật/Tạo thông tin đăng kiểm xe", description = "Cập nhật hoặc tạo mới thông tin đăng kiểm cho phương tiện với ảnh 2 mặt giấy đăng kiểm. Người dùng miễn phí chỉ quản lý được xe đầu tiên. Nếu có planId, sẽ liên kết với kế hoạch đăng kiểm đã được chấp nhận.")
    @PostMapping(value = "/{vehicleId}/registration", consumes = { "multipart/form-data" })
    public ResponseEntity<ApiResponse<VehicleRegistrationResponse>> updateOrCreateVehicleRegistration(
            @PathVariable Long vehicleId,
            @RequestParam(value = "registrationDate", required = false) String registrationDate,
            @RequestParam(value = "expiryDate", required = false) String expiryDate,
            @RequestParam(value = "centerId", required = false) Long centerId,
            @RequestParam(value = "certificateImageFront", required = false) MultipartFile certificateImageFront,
            @RequestParam(value = "certificateImageBack", required = false) MultipartFile certificateImageBack,
            @RequestParam(value = "notifyDays", required = false) List<Integer> notifyDays,
            @RequestParam(value = "planId", required = false) Long planId) {

        // Use default dates if not provided
        LocalDate regDate = registrationDate != null ? parseFlexibleDate(registrationDate) : LocalDate.now();
        LocalDate expDate = expiryDate != null ? parseFlexibleDate(expiryDate) : LocalDate.now().plusYears(1);

        // Build the request object from form data
        VehicleRegistrationRequest request = VehicleRegistrationRequest.builder()
                .registrationDate(regDate)
                .expiryDate(expDate)
                .centerId(centerId)
                .notifyDays(notifyDays)
                .build();

        VehicleRegistrationResponse response = vehicleService.updateOrCreateVehicleRegistration(
                vehicleId, request, certificateImageFront, certificateImageBack, planId);
        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật/Tạo thông tin đăng ký thành công"));
    }

    @Operation(summary = "Cập nhật thông tin đăng kiểm xe", description = "Cập nhật thông tin đăng kiểm cho phương tiện với ảnh 2 mặt giấy đăng kiểm. Người dùng miễn phí chỉ quản lý được xe đầu tiên.")
    @PutMapping(value = "/{vehicleId}/registration/{registrationId}", consumes = { "multipart/form-data" })
    public ResponseEntity<ApiResponse<VehicleRegistrationResponse>> updateVehicleRegistration(
            @PathVariable Long vehicleId,
            @PathVariable Long registrationId,
            @RequestParam(value = "registrationDate", required = false) String registrationDate,
            @RequestParam(value = "expiryDate", required = false) String expiryDate,
            @RequestParam(value = "centerId", required = false) Long centerId,
            @RequestParam(value = "certificateImageFront", required = false) MultipartFile certificateImageFront,
            @RequestParam(value = "certificateImageBack", required = false) MultipartFile certificateImageBack,
            @RequestParam(value = "notifyDays", required = false) List<Integer> notifyDays) {

        // Use default dates if not provided
        LocalDate regDate = registrationDate != null ? parseFlexibleDate(registrationDate) : LocalDate.now();
        LocalDate expDate = expiryDate != null ? parseFlexibleDate(expiryDate) : LocalDate.now().plusYears(1);

        // Build the request object from form data
        VehicleRegistrationRequest request = VehicleRegistrationRequest.builder()
                .registrationDate(regDate)
                .expiryDate(expDate)
                .centerId(centerId)
                .notifyDays(notifyDays)
                .build();

        VehicleRegistrationResponse response = vehicleService.updateVehicleRegistration(
                vehicleId, registrationId, request, certificateImageFront, certificateImageBack);
        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật thông tin đăng ký thành công"));
    }

    @Operation(summary = "Lấy danh sách đăng ký xe", description = "Lấy tất cả thông tin đăng ký của phương tiện. Người dùng miễn phí chỉ xem được xe đầu tiên.")
    @GetMapping("/{vehicleId}/registration")
    public ResponseEntity<ApiResponse<List<VehicleRegistrationResponse>>> getVehicleRegistrations(
            @PathVariable Long vehicleId) {
        List<VehicleRegistrationResponse> registrations = vehicleService.getVehicleRegistrations(vehicleId);
        return ResponseEntity.ok(ApiResponse.success(registrations, "Lấy danh sách đăng ký thành công"));
    }

    // VehicleInsurance APIs
    @Operation(summary = "Cập nhật/Tạo thông tin bảo hiểm xe", description = "Cập nhật hoặc tạo mới thông tin bảo hiểm cho phương tiện với ảnh 2 mặt giấy bảo hiểm. Người dùng miễn phí chỉ quản lý được xe đầu tiên.")
    @PostMapping(value = "/{vehicleId}/insurance", consumes = { "multipart/form-data" })
    public ResponseEntity<ApiResponse<VehicleInsuranceResponse>> updateOrCreateVehicleInsurance(
            @PathVariable Long vehicleId,
            @RequestParam(value = "issueDate", required = false) String issueDate,
            @RequestParam(value = "expiryDate", required = false) String expiryDate,
            @RequestParam(value = "insuranceImageFront", required = false) MultipartFile insuranceImageFront,
            @RequestParam(value = "insuranceImageBack", required = false) MultipartFile insuranceImageBack,
            @RequestParam(value = "notifyDays", required = false) List<Integer> notifyDays) {

        // Use default dates if not provided
        LocalDate issDate = issueDate != null ? parseFlexibleDate(issueDate) : LocalDate.now();
        LocalDate expDate = expiryDate != null ? parseFlexibleDate(expiryDate) : LocalDate.now().plusYears(1);

        // Build the request object from form data
        VehicleInsuranceRequest request = VehicleInsuranceRequest.builder()
                .issueDate(issDate)
                .expiryDate(expDate)
                .notifyDays(notifyDays)
                .build();

        VehicleInsuranceResponse response = vehicleService.updateOrCreateVehicleInsurance(vehicleId, request,
                insuranceImageFront, insuranceImageBack);
        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật/Tạo thông tin bảo hiểm thành công"));
    }

    @Operation(summary = "Cập nhật thông tin bảo hiểm xe", description = "Cập nhật thông tin bảo hiểm cho phương tiện với ảnh 2 mặt giấy bảo hiểm. Người dùng miễn phí chỉ quản lý được xe đầu tiên.")
    @PutMapping(value = "/{vehicleId}/insurance/{insuranceId}", consumes = { "multipart/form-data" })
    public ResponseEntity<ApiResponse<VehicleInsuranceResponse>> updateVehicleInsurance(
            @PathVariable Long vehicleId,
            @PathVariable Long insuranceId,
            @RequestParam(value = "issueDate", required = false) String issueDate,
            @RequestParam(value = "expiryDate", required = false) String expiryDate,
            @RequestParam(value = "insuranceImageFront", required = false) MultipartFile insuranceImageFront,
            @RequestParam(value = "insuranceImageBack", required = false) MultipartFile insuranceImageBack,
            @RequestParam(value = "notifyDays", required = false) List<Integer> notifyDays) {

        // Use default dates if not provided
        LocalDate issDate = issueDate != null ? parseFlexibleDate(issueDate) : LocalDate.now();
        LocalDate expDate = expiryDate != null ? parseFlexibleDate(expiryDate) : LocalDate.now().plusYears(1);

        // Build the request object from form data
        VehicleInsuranceRequest request = VehicleInsuranceRequest.builder()
                .issueDate(issDate)
                .expiryDate(expDate)
                .notifyDays(notifyDays)
                .build();

        VehicleInsuranceResponse response = vehicleService.updateVehicleInsurance(vehicleId, insuranceId, request,
                insuranceImageFront, insuranceImageBack);
        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật thông tin bảo hiểm thành công"));
    }

    @Operation(summary = "Lấy danh sách bảo hiểm xe", description = "Lấy tất cả thông tin bảo hiểm của phương tiện. Người dùng miễn phí chỉ xem được xe đầu tiên.")
    @GetMapping("/{vehicleId}/insurance")
    public ResponseEntity<ApiResponse<List<VehicleInsuranceResponse>>> getVehicleInsurances(
            @PathVariable Long vehicleId) {
        List<VehicleInsuranceResponse> insurances = vehicleService.getVehicleInsurances(vehicleId);
        return ResponseEntity.ok(ApiResponse.success(insurances, "Lấy danh sách bảo hiểm thành công"));
    }

    // ========== ADMIN ENDPOINTS - Access all vehicles regardless of owner
    // ==========

    @Operation(summary = "[ADMIN] Lấy danh sách tất cả phương tiện", description = "Admin có thể xem tất cả phương tiện trong hệ thống, bỏ qua giới hạn của người dùng.")
    @GetMapping("/admin/all")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<List<VehicleResponse>>> getAllVehiclesForAdmin(
            @RequestParam(required = false) String plateNumber,
            @RequestParam(required = false) String chassisNumber,
            @RequestParam(required = false) String brand,
            @RequestParam(required = false) LicenseType vehicleType,
            @RequestParam(required = false) Integer manufactureYear,
            @RequestParam(required = false) Long userId) {
        List<VehicleResponse> vehicles = vehicleService.getAllVehiclesForAdmin(
                plateNumber, chassisNumber, brand, vehicleType, manufactureYear, userId);
        return ResponseEntity.ok(ApiResponse.success(vehicles, "Lấy danh sách phương tiện thành công"));
    }

    @Operation(summary = "[ADMIN] Lấy thông tin phương tiện", description = "Admin có thể xem chi tiết bất kỳ phương tiện nào.")
    @GetMapping("/admin/{vehicleId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<VehicleResponse>> getVehicleByIdForAdmin(@PathVariable Long vehicleId) {
        VehicleResponse response = vehicleService.getVehicleByIdForAdmin(vehicleId);
        return ResponseEntity.ok(ApiResponse.success(response, "Lấy thông tin phương tiện thành công"));
    }

    @Operation(summary = "[ADMIN] Tạo phương tiện cho người dùng", description = "Admin có thể tạo phương tiện cho bất kỳ người dùng nào, bỏ qua giới hạn số lượng xe.")
    @PostMapping("/admin")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<VehicleResponse>> createVehicleForAdmin(
            @Valid @RequestBody VehicleRequest request,
            @RequestParam Long userId) {
        VehicleResponse response = vehicleService.createVehicleForAdmin(request, userId);
        return ResponseEntity.ok(ApiResponse.created(response, "Tạo phương tiện thành công"));
    }

    @Operation(summary = "[ADMIN] Cập nhật phương tiện", description = "Admin có thể cập nhật bất kỳ phương tiện nào.")
    @PutMapping("/admin/{vehicleId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<VehicleResponse>> updateVehicleForAdmin(
            @PathVariable Long vehicleId,
            @Valid @RequestBody VehicleRequest request) {
        VehicleResponse response = vehicleService.updateVehicleForAdmin(vehicleId, request);
        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật phương tiện thành công"));
    }

    @Operation(summary = "[ADMIN] Xóa phương tiện", description = "Admin có thể xóa bất kỳ phương tiện nào.")
    @DeleteMapping("/admin/{vehicleId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<String>> deleteVehicleForAdmin(@PathVariable Long vehicleId) {
        vehicleService.deleteVehicleForAdmin(vehicleId);
        return ResponseEntity
                .ok(ApiResponse.success("Phương tiện đã được xóa thành công", "Xóa phương tiện thành công"));
    }

    // ========== ADMIN ENDPOINTS - Paginated vehicle data ==========

    @Operation(summary = "[ADMIN] Lấy danh sách đăng kiểm của xe với phân trang", description = "Admin có thể xem tất cả đăng kiểm của phương tiện, hỗ trợ lọc theo khoảng ngày và phân trang.")
    @GetMapping("/admin/{vehicleId}/registrations")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<org.springframework.data.domain.Page<VehicleRegistrationResponse>>> getVehicleRegistrationsForAdmin(
            @PathVariable Long vehicleId,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {

        LocalDate start = startDate != null ? parseFlexibleDate(startDate) : null;
        LocalDate end = endDate != null ? parseFlexibleDate(endDate) : null;

        org.springframework.data.domain.Pageable pageable = org.springframework.data.domain.PageRequest.of(page, size);
        org.springframework.data.domain.Page<VehicleRegistrationResponse> registrations = vehicleService
                .getVehicleRegistrationsForAdmin(vehicleId, start, end, pageable);
        return ResponseEntity.ok(ApiResponse.success(registrations, "Lấy danh sách đăng kiểm thành công"));
    }

    @Operation(summary = "[ADMIN] Lấy danh sách bảo dưỡng của xe với phân trang", description = "Admin có thể xem tất cả bảo dưỡng của phương tiện, hỗ trợ lọc theo loại dịch vụ và phân trang.")
    @GetMapping("/admin/{vehicleId}/maintenances")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<org.springframework.data.domain.Page<VehicleMaintenanceResponse>>> getVehicleMaintenancesForAdmin(
            @PathVariable Long vehicleId,
            @RequestParam(required = false) String serviceType,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {

        org.springframework.data.domain.Pageable pageable = org.springframework.data.domain.PageRequest.of(page, size);
        org.springframework.data.domain.Page<VehicleMaintenanceResponse> maintenances = vehicleService
                .getVehicleMaintenancesForAdmin(vehicleId, serviceType, pageable);
        return ResponseEntity.ok(ApiResponse.success(maintenances, "Lấy danh sách bảo dưỡng thành công"));
    }

    @Operation(summary = "[ADMIN] Lấy danh sách bảo hiểm của xe với phân trang", description = "Admin có thể xem tất cả bảo hiểm của phương tiện, hỗ trợ lọc theo khoảng ngày và phân trang.")
    @GetMapping("/admin/{vehicleId}/insurances")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<org.springframework.data.domain.Page<VehicleInsuranceResponse>>> getVehicleInsurancesForAdmin(
            @PathVariable Long vehicleId,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {

        LocalDate start = startDate != null ? parseFlexibleDate(startDate) : null;
        LocalDate end = endDate != null ? parseFlexibleDate(endDate) : null;

        org.springframework.data.domain.Pageable pageable = org.springframework.data.domain.PageRequest.of(page, size);
        org.springframework.data.domain.Page<VehicleInsuranceResponse> insurances = vehicleService
                .getVehicleInsurancesForAdmin(vehicleId, start, end, pageable);
        return ResponseEntity.ok(ApiResponse.success(insurances, "Lấy danh sách bảo hiểm thành công"));
    }

    @Operation(summary = "[STAFF] Lấy danh sách đăng kiểm xe theo trung tâm", description = "Nhân viên trung tâm đăng kiểm xem tất cả hồ sơ đăng kiểm của trung tâm mình")
    @GetMapping("/registrations/center/my-registrations")
    @PreAuthorize("hasRole('REGISTRATION_STAFF')")
    public ResponseEntity<ApiResponse<org.springframework.data.domain.Page<VehicleRegistrationResponse>>> getRegistrationsByStaffCenter(
            @RequestHeader("Authorization") String token,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "registrationDate") String sortBy,
            @RequestParam(defaultValue = "desc") String sortDir) {

        org.springframework.data.domain.Sort sort = sortDir.equalsIgnoreCase("desc")
                ? org.springframework.data.domain.Sort.by(sortBy).descending()
                : org.springframework.data.domain.Sort.by(sortBy).ascending();

        org.springframework.data.domain.Pageable pageable = org.springframework.data.domain.PageRequest.of(page, size, sort);
        org.springframework.data.domain.Page<VehicleRegistrationResponse> registrations = vehicleService
                .getRegistrationsByStaffCenter(token, pageable);
        
        return ResponseEntity.ok(ApiResponse.success(registrations, "Lấy danh sách đăng kiểm thành công"));
    }

    @Operation(summary = "[STAFF] Lấy chi tiết hồ sơ đăng kiểm", description = "Lấy thông tin chi tiết của một hồ sơ đăng kiểm xe")
    @GetMapping("/registrations/detail/{registrationId}")
    @PreAuthorize("hasRole('REGISTRATION_STAFF') or hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<VehicleRegistrationResponse>> getRegistrationDetail(
            @PathVariable Long registrationId,
            @RequestHeader("Authorization") String token) {
        
        VehicleRegistrationResponse registration = vehicleService.getRegistrationDetail(registrationId, token);
        return ResponseEntity.ok(ApiResponse.success(registration, "Lấy thông tin đăng kiểm thành công"));
    }
}
