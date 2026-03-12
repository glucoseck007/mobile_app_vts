package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.media.Content;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.enterprise.*;
import vn.dktn.vts.dto.vehicleregistration.VehicleRegistrationInfoResponse;
import vn.dktn.vts.service.EnterpriseUserService;

import java.util.List;

/**
 * REST Controller for Enterprise User management.
 * Allows enterprise users to manage their team members, vehicles, and related
 * data.
 */
@Slf4j
@Tag(name = "Enterprise User Management", description = "APIs for enterprise users to manage their team and fleet")
@RestController
@RequestMapping("/api/enterprise")
@RequiredArgsConstructor
@SecurityRequirement(name = "Bearer Authentication")
@PreAuthorize("hasRole('ENTERPRISE_USER') or hasRole('ADMIN')")
public class EnterpriseUserController {

        private final EnterpriseUserService enterpriseUserService;

        // ==================== User Management ====================

        @Operation(summary = "Get all managed users", description = "Retrieve all users managed by the current enterprise user with optional pagination and search")
        @GetMapping("/users")
        public ResponseEntity<ApiResponse<?>> getManagedUsers(
                        @Parameter(description = "Page number (0-indexed), omit for all users") @RequestParam(required = false) Integer page,
                        @Parameter(description = "Page size", example = "10") @RequestParam(defaultValue = "10") int size,
                        @Parameter(description = "Sort field", example = "createdAt") @RequestParam(defaultValue = "createdAt") String sortBy,
                        @Parameter(description = "Sort direction", example = "desc") @RequestParam(defaultValue = "desc") String sortDir,
                        @Parameter(description = "Search by name, phone, or email") @RequestParam(required = false) String search,
                        @Parameter(description = "Filter by active status") @RequestParam(required = false) Boolean isActive) {

                if (page == null) {
                        log.info("REST request to get all managed users without pagination, search: {}, isActive: {}",
                                        search, isActive);
                        List<ManagedUserResponse> users = enterpriseUserService.getManagedUsers(search, isActive);
                        return ResponseEntity.ok(ApiResponse.<List<ManagedUserResponse>>builder()
                                        .status(ApiResponse.Status.builder()
                                                        .code(200)
                                                        .message("Retrieved managed users successfully")
                                                        .build())
                                        .data(users)
                                        .meta(ApiResponse.Meta.builder()
                                                        .totalElements((long) users.size())
                                                        .build())
                                        .build());
                }

                log.info("REST request to get managed users - page: {}, size: {}, search: {}, isActive: {}", page, size,
                                search, isActive);
                Sort sort = sortDir.equalsIgnoreCase("desc")
                                ? Sort.by(sortBy).descending()
                                : Sort.by(sortBy).ascending();
                Pageable pageable = PageRequest.of(page, size, sort);
                Page<ManagedUserResponse> users = enterpriseUserService.getManagedUsers(pageable, search, isActive);
                return ResponseEntity.ok(ApiResponse.success(users, "Retrieved managed users successfully"));
        }

        @Operation(summary = "Get managed user by ID", description = "Retrieve details of a specific managed user")
        @GetMapping("/users/{userId}")
        public ResponseEntity<ApiResponse<ManagedUserResponse>> getManagedUserById(
                        @Parameter(description = "User ID", required = true) @PathVariable Long userId) {
                log.info("REST request to get managed user by ID: {}", userId);
                ManagedUserResponse user = enterpriseUserService.getManagedUserById(userId);
                return ResponseEntity.ok(ApiResponse.success(user, "Retrieved managed user successfully"));
        }

        @Operation(summary = "Create managed user", description = "Create a new user under enterprise management")
        @PostMapping("/users")
        public ResponseEntity<ApiResponse<ManagedUserResponse>> createManagedUser(
                        @Valid @RequestBody ManagedUserCreateRequest request) {
                log.info("REST request to create managed user with phone: {}", request.getPhone());
                ManagedUserResponse user = enterpriseUserService.createManagedUser(request);
                return ResponseEntity.status(HttpStatus.CREATED)
                                .body(ApiResponse.success(user, "Created managed user successfully"));
        }

        @Operation(summary = "Update managed user", description = "Update an existing managed user")
        @PutMapping("/users/{userId}")
        public ResponseEntity<ApiResponse<ManagedUserResponse>> updateManagedUser(
                        @Parameter(description = "User ID", required = true) @PathVariable Long userId,
                        @Valid @RequestBody ManagedUserUpdateRequest request) {
                log.info("REST request to update managed user ID: {}", userId);
                ManagedUserResponse user = enterpriseUserService.updateManagedUser(userId, request);
                return ResponseEntity.ok(ApiResponse.success(user, "Updated managed user successfully"));
        }

        @Operation(summary = "Delete managed user", description = "Soft delete a managed user (set inactive)")
        @DeleteMapping("/users/{userId}")
        public ResponseEntity<ApiResponse<Void>> deleteManagedUser(
                        @Parameter(description = "User ID", required = true) @PathVariable Long userId) {
                log.info("REST request to delete managed user ID: {}", userId);
                enterpriseUserService.deleteManagedUser(userId);
                return ResponseEntity.ok(ApiResponse.success(null, "Deleted managed user successfully"));
        }

        // ==================== Excel Import ====================

        @Operation(summary = "Nhập nhân viên từ file Excel", description = "Nhập danh sách nhân viên và phương tiện của họ từ file Excel. Mỗi dòng sẽ tạo một nhân viên và một phương tiện tương ứng.")
        @PostMapping(value = "/import", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
        public ResponseEntity<ApiResponse<ExcelImportResponse>> importUsersFromExcel(
                        @Parameter(description = "File Excel (.xlsx) chứa dữ liệu nhân viên và phương tiện", required = true) @RequestParam("file") MultipartFile file) {
                log.info("REST request to import users from Excel file: {}", file.getOriginalFilename());
                ExcelImportResponse response = enterpriseUserService.importUsersFromExcel(file);
                String message = String.format("Nhập dữ liệu hoàn tất: %d thành công, %d thất bại trong tổng số %d dòng",
                                response.getSuccessCount(), response.getFailureCount(), response.getTotalRows());
                return ResponseEntity.ok(ApiResponse.success(response, message));
        }

        @Operation(summary = "Tải xuống mẫu nhập dữ liệu", description = "Tải xuống file Excel mẫu để nhập danh sách nhân viên và phương tiện")
        @GetMapping(value = "/import/template", produces = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
        public ResponseEntity<byte[]> downloadImportTemplate() {
                log.info("REST request to download Excel import template");
                byte[] template = enterpriseUserService.generateImportTemplate();

                HttpHeaders headers = new HttpHeaders();
                headers.setContentType(MediaType.parseMediaType(
                                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"));
                headers.setContentDispositionFormData("attachment", "mau_nhap_du_lieu.xlsx");
                headers.setContentLength(template.length);

                return new ResponseEntity<>(template, headers, HttpStatus.OK);
        }

        // ==================== Vehicle Management ====================

        @Operation(summary = "Get all enterprise vehicles", description = "Retrieve all vehicles owned by the enterprise with optional pagination and filters")
        @GetMapping("/vehicles")
        public ResponseEntity<ApiResponse<?>> getEnterpriseVehicles(
                        @Parameter(description = "Page number (0-indexed), omit for all vehicles") @RequestParam(required = false) Integer page,
                        @Parameter(description = "Page size", example = "10") @RequestParam(defaultValue = "10") int size,
                        @Parameter(description = "Sort field", example = "createdAt") @RequestParam(defaultValue = "createdAt") String sortBy,
                        @Parameter(description = "Sort direction", example = "desc") @RequestParam(defaultValue = "desc") String sortDir,
                        @Parameter(description = "Filter by plate number (partial match)") @RequestParam(required = false) String plateNumber,
                        @Parameter(description = "Filter by brand (partial match)") @RequestParam(required = false) String brand,
                        @Parameter(description = "Filter by vehicle type") @RequestParam(required = false) String vehicleType) {

                if (page == null) {
                        log.info("REST request to get all enterprise vehicles without pagination, plate: {}, brand: {}, type: {}",
                                        plateNumber, brand, vehicleType);
                        List<EnterpriseVehicleResponse> vehicles = enterpriseUserService
                                        .getEnterpriseVehicles(plateNumber, brand, vehicleType);
                        return ResponseEntity.ok(ApiResponse.<List<EnterpriseVehicleResponse>>builder()
                                        .status(ApiResponse.Status.builder()
                                                        .code(200)
                                                        .message("Retrieved enterprise vehicles successfully")
                                                        .build())
                                        .data(vehicles)
                                        .meta(ApiResponse.Meta.builder()
                                                        .totalElements((long) vehicles.size())
                                                        .build())
                                        .build());
                }

                log.info("REST request to get enterprise vehicles - page: {}, size: {}, plate: {}, brand: {}, type: {}",
                                page, size, plateNumber, brand, vehicleType);
                Sort sort = sortDir.equalsIgnoreCase("desc")
                                ? Sort.by(sortBy).descending()
                                : Sort.by(sortBy).ascending();
                Pageable pageable = PageRequest.of(page, size, sort);
                Page<EnterpriseVehicleResponse> vehicles = enterpriseUserService.getEnterpriseVehicles(pageable,
                                plateNumber, brand, vehicleType);
                return ResponseEntity.ok(ApiResponse.success(vehicles, "Retrieved enterprise vehicles successfully"));
        }

        @Operation(summary = "Get enterprise vehicle by ID", description = "Retrieve details of a specific enterprise vehicle")
        @GetMapping("/vehicles/{vehicleId}")
        public ResponseEntity<ApiResponse<EnterpriseVehicleResponse>> getEnterpriseVehicleById(
                        @Parameter(description = "Vehicle ID", required = true) @PathVariable Long vehicleId) {
                log.info("REST request to get enterprise vehicle by ID: {}", vehicleId);
                EnterpriseVehicleResponse vehicle = enterpriseUserService.getEnterpriseVehicleById(vehicleId);
                return ResponseEntity.ok(ApiResponse.success(vehicle, "Retrieved enterprise vehicle successfully"));
        }

        @Operation(summary = "Create enterprise vehicle", description = "Create a new vehicle owned by the enterprise and assigned to a managed user")
        @PostMapping("/vehicles")
        public ResponseEntity<ApiResponse<EnterpriseVehicleResponse>> createEnterpriseVehicle(
                        @Valid @RequestBody EnterpriseVehicleCreateRequest request) {
                log.info("REST request to create enterprise vehicle with plate: {}", request.getPlateNumber());
                EnterpriseVehicleResponse vehicle = enterpriseUserService.createEnterpriseVehicle(request);
                return ResponseEntity.status(HttpStatus.CREATED)
                                .body(ApiResponse.success(vehicle, "Created enterprise vehicle successfully"));
        }

        @Operation(summary = "Reassign vehicle", description = "Reassign a vehicle to a different managed user or create a new user for the vehicle")
        @PutMapping("/vehicles/{vehicleId}/reassign")
        public ResponseEntity<ApiResponse<EnterpriseVehicleResponse>> reassignVehicle(
                        @Parameter(description = "Vehicle ID", required = true) @PathVariable Long vehicleId,
                        @Valid @RequestBody VehicleReassignRequest request) {
                log.info("REST request to reassign vehicle ID: {}", vehicleId);
                EnterpriseVehicleResponse vehicle = enterpriseUserService.reassignVehicle(vehicleId, request);
                return ResponseEntity.ok(ApiResponse.success(vehicle, "Reassigned vehicle successfully"));
        }

        @Operation(summary = "Delete enterprise vehicle", description = "Delete an enterprise-owned vehicle")
        @DeleteMapping("/vehicles/{vehicleId}")
        public ResponseEntity<ApiResponse<Void>> deleteEnterpriseVehicle(
                        @Parameter(description = "Vehicle ID", required = true) @PathVariable Long vehicleId) {
                log.info("REST request to delete enterprise vehicle ID: {}", vehicleId);
                enterpriseUserService.deleteEnterpriseVehicle(vehicleId);
                return ResponseEntity.ok(ApiResponse.success(null, "Deleted enterprise vehicle successfully"));
        }

        // ==================== Registration Info ====================

        @Operation(summary = "Get all registration info", description = "Retrieve all vehicle registration info for all managed users")
        @GetMapping("/registration-info")
        public ResponseEntity<ApiResponse<Page<VehicleRegistrationInfoResponse>>> getAllRegistrationInfo(
                        @Parameter(description = "Page number", example = "0") @RequestParam(defaultValue = "0") int page,
                        @Parameter(description = "Page size", example = "10") @RequestParam(defaultValue = "10") int size,
                        @Parameter(description = "Sort field", example = "createdAt") @RequestParam(defaultValue = "createdAt") String sortBy,
                        @Parameter(description = "Sort direction", example = "desc") @RequestParam(defaultValue = "desc") String sortDir) {

                log.info("REST request to get all managed registration info - page: {}, size: {}", page, size);
                Sort sort = sortDir.equalsIgnoreCase("desc")
                                ? Sort.by(sortBy).descending()
                                : Sort.by(sortBy).ascending();
                Pageable pageable = PageRequest.of(page, size, sort);
                Page<VehicleRegistrationInfoResponse> infos = enterpriseUserService
                                .getAllManagedRegistrationInfo(pageable);
                return ResponseEntity.ok(ApiResponse.success(infos, "Retrieved registration info successfully"));
        }

        @Operation(summary = "Get registration info for user", description = "Retrieve all vehicle registration info for a specific managed user")
        @GetMapping("/users/{userId}/registration-info")
        public ResponseEntity<ApiResponse<List<VehicleRegistrationInfoResponse>>> getManagedUserRegistrationInfo(
                        @Parameter(description = "User ID", required = true) @PathVariable Long userId) {
                log.info("REST request to get registration info for managed user ID: {}", userId);
                List<VehicleRegistrationInfoResponse> infos = enterpriseUserService
                                .getManagedUserRegistrationInfo(userId);
                return ResponseEntity.ok(ApiResponse.success(infos, "Retrieved registration info successfully"));
        }

        // ==================== Vehicle History ====================

        @Operation(summary = "Get vehicle registrations", description = "Retrieve all registration history for an enterprise vehicle")
        @GetMapping("/vehicles/{vehicleId}/registrations")
        public ResponseEntity<ApiResponse<?>> getVehicleRegistrations(
                        @Parameter(description = "Vehicle ID", required = true) @PathVariable Long vehicleId,
                        @Parameter(description = "Page number") @RequestParam(defaultValue = "0") int page,
                        @Parameter(description = "Page size") @RequestParam(defaultValue = "10") int size) {
                log.info("REST request to get registrations for vehicle ID: {}", vehicleId);
                var registrations = enterpriseUserService.getVehicleRegistrations(vehicleId, page, size);
                return ResponseEntity
                                .ok(ApiResponse.success(registrations, "Retrieved vehicle registrations successfully"));
        }

        @Operation(summary = "Get vehicle maintenances", description = "Retrieve all maintenance history for an enterprise vehicle")
        @GetMapping("/vehicles/{vehicleId}/maintenances")
        public ResponseEntity<ApiResponse<?>> getVehicleMaintenances(
                        @Parameter(description = "Vehicle ID", required = true) @PathVariable Long vehicleId,
                        @Parameter(description = "Page number") @RequestParam(defaultValue = "0") int page,
                        @Parameter(description = "Page size") @RequestParam(defaultValue = "10") int size) {
                log.info("REST request to get maintenances for vehicle ID: {}", vehicleId);
                var maintenances = enterpriseUserService.getVehicleMaintenances(vehicleId, page, size);
                return ResponseEntity
                                .ok(ApiResponse.success(maintenances, "Retrieved vehicle maintenances successfully"));
        }

        @Operation(summary = "Get vehicle insurances", description = "Retrieve all insurance history for an enterprise vehicle")
        @GetMapping("/vehicles/{vehicleId}/insurances")
        public ResponseEntity<ApiResponse<?>> getVehicleInsurances(
                        @Parameter(description = "Vehicle ID", required = true) @PathVariable Long vehicleId,
                        @Parameter(description = "Page number") @RequestParam(defaultValue = "0") int page,
                        @Parameter(description = "Page size") @RequestParam(defaultValue = "10") int size) {
                log.info("REST request to get insurances for vehicle ID: {}", vehicleId);
                var insurances = enterpriseUserService.getVehicleInsurances(vehicleId, page, size);
                return ResponseEntity.ok(ApiResponse.success(insurances, "Retrieved vehicle insurances successfully"));
        }
}
