package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.annotation.Nullable;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.vehicleregistration.VehicleRegistrationInfoCreateRequest;
import vn.dktn.vts.dto.vehicleregistration.VehicleRegistrationInfoRequest;
import vn.dktn.vts.dto.vehicleregistration.VehicleRegistrationInfoUpdateRequest;
import vn.dktn.vts.dto.vehicleregistration.VehicleRegistrationInfoResponse;
import vn.dktn.vts.enums.LicenseType;
import vn.dktn.vts.service.VehicleRegistrationInfoService;
import vn.dktn.vts.util.JwtUtil;

import java.util.List;

@RestController
@RequestMapping("/api/vehicle-registrations")
@RequiredArgsConstructor
@Tag(name = "Vehicle Registration Management", description = "API quản lý đăng ký xe")
public class VehicleRegistrationInfoController {

    private final VehicleRegistrationInfoService vehicleRegistrationInfoService;
    private final JwtUtil jwtUtil;
    private final vn.dktn.vts.repository.UserRepository userRepository;

    @PostMapping(consumes = "multipart/form-data")
    @Operation(summary = "Tạo đăng ký xe mới với ảnh")
    public ResponseEntity<ApiResponse<VehicleRegistrationInfoResponse>> createRegistration(
            @RequestParam("plateNumber") String plateNumber,
            @RequestParam(value = "vinNumber", required = false) String vinNumber,
            @RequestParam(value = "engineNumber", required = false) String engineNumber,
            @RequestParam("vehicleType") LicenseType vehicleType,
            @RequestParam(value = "brand", required = false) String brand,
            @RequestParam(value = "model", required = false) String model,
            @RequestParam(value = "color", required = false) String color,
            @RequestParam(value = "manufactureYear", required = false) Integer manufactureYear,
            @RequestParam(value = "manufactureCountry", required = false) String manufactureCountry,
            @RequestParam(value = "notes", required = false) String notes,
            @RequestParam(value = "registrationImageFront", required = false) MultipartFile registrationImageFront,
            @RequestParam(value = "registrationImageBack", required = false) MultipartFile registrationImageBack,
            @RequestHeader("Authorization") String token) {

        // Tạo request object từ các tham số
        VehicleRegistrationInfoRequest request = new VehicleRegistrationInfoRequest();
        request.setPlateNumber(plateNumber);
        request.setVinNumber(vinNumber);
        request.setEngineNumber(engineNumber);
        request.setVehicleType(vehicleType);
        request.setBrand(brand);
        request.setModel(model);
        request.setColor(color);
        request.setManufactureYear(manufactureYear);
        request.setManufactureCountry(manufactureCountry);
        request.setNotes(notes);
        request.setRegistrationImageFront(registrationImageFront);
        request.setRegistrationImageBack(registrationImageBack);

        Long userId = jwtUtil.getUserIdFromToken(token.substring(7));
        VehicleRegistrationInfoResponse response = vehicleRegistrationInfoService.createRegistration(request, userId);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.created(response, "Tạo đăng ký xe với ảnh thành công"));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Lấy thông tin đăng ký xe theo ID")
    public ResponseEntity<ApiResponse<VehicleRegistrationInfoResponse>> getRegistrationById(@PathVariable Long id) {
        VehicleRegistrationInfoResponse response = vehicleRegistrationInfoService.getRegistrationById(id);

        return ResponseEntity.ok(ApiResponse.success(response, "Lấy thông tin đăng ký xe thành công"));
    }

    @GetMapping("/plate/{plateNumber:.+}")
    @Operation(summary = "Lấy thông tin đăng ký xe theo biển số")
    public ResponseEntity<ApiResponse<VehicleRegistrationInfoResponse>> getRegistrationByPlateNumber(
            @PathVariable String plateNumber) {

        VehicleRegistrationInfoResponse response = vehicleRegistrationInfoService.getRegistrationByPlateNumber(plateNumber);

        return ResponseEntity.ok(ApiResponse.success(response, "Lấy thông tin xe theo biển số thành công"));
    }

    @GetMapping("/my-registrations")
    @Operation(summary = "Lấy danh sách đăng ký xe của user hiện tại")
    public ResponseEntity<ApiResponse<List<VehicleRegistrationInfoResponse>>> getMyRegistrations(
            @RequestHeader("Authorization") String token) {

        Long userId = jwtUtil.getUserIdFromToken(token.substring(7));
        List<VehicleRegistrationInfoResponse> responses = vehicleRegistrationInfoService.getRegistrationsByUser(userId);

        return ResponseEntity.ok(ApiResponse.success(responses, "Lấy danh sách đăng ký xe thành công"));
    }
    @GetMapping("/search")
    @Operation(summary = "Tìm kiếm đăng ký xe với nhiều tiêu chí")
    public ResponseEntity<ApiResponse<Page<VehicleRegistrationInfoResponse>>> searchRegistrations(
            @RequestParam(required = false) String plateNumber,
            @RequestParam(required = false) String vinNumber,
            @RequestParam(required = false) String brand,
            @RequestParam(required = false) String model,
            @RequestParam(required = false) LicenseType vehicleType,
            @RequestParam(required = false) Long userId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "createdAt") String sortBy,
            @RequestParam(defaultValue = "desc") String sortDir) {

        Sort sort = sortDir.equalsIgnoreCase("desc")
                ? Sort.by(sortBy).descending()
                : Sort.by(sortBy).ascending();

        Pageable pageable = PageRequest.of(page, size, sort);
        Page<VehicleRegistrationInfoResponse> responses = vehicleRegistrationInfoService.searchRegistrations(
                plateNumber, vinNumber, brand, model, vehicleType, userId, pageable);

        return ResponseEntity.ok(ApiResponse.success(responses, "Tìm kiếm đăng ký xe thành công"));
    }

    @PutMapping(value = "/{id}/with-images", consumes = "multipart/form-data")
    @Operation(summary = "Cập nhật thông tin đăng ký xe kèm ảnh")
    public ResponseEntity<ApiResponse<VehicleRegistrationInfoResponse>> updateRegistrationWithImages(
            @PathVariable Long id,
            @RequestParam("plateNumber") String plateNumber,
            @RequestParam("vinNumber") String vinNumber,
            @RequestParam("engineNumber") String engineNumber,
            @RequestParam("vehicleType") LicenseType vehicleType,
            @RequestParam("brand") String brand,
            @RequestParam("model") String model,
            @RequestParam("color") String color,
            @RequestParam("manufactureYear") Integer manufactureYear,
            @RequestParam("manufactureCountry") String manufactureCountry,
            @RequestParam(value = "notes", required = false) String notes,
            @RequestParam(value = "registrationImageFront", required = false) MultipartFile registrationImageFront,
            @RequestParam(value = "registrationImageBack", required = false) MultipartFile registrationImageBack) {

        // Tạo request object từ các tham số
        VehicleRegistrationInfoUpdateRequest request = new VehicleRegistrationInfoUpdateRequest();
        request.setPlateNumber(plateNumber);
        request.setVinNumber(vinNumber);
        request.setEngineNumber(engineNumber);
        request.setVehicleType(vehicleType);
        request.setBrand(brand);
        request.setModel(model);
        request.setColor(color);
        request.setManufactureYear(manufactureYear);
        request.setManufactureCountry(manufactureCountry);
        request.setNotes(notes);
        request.setRegistrationImageFront(registrationImageFront);
        request.setRegistrationImageBack(registrationImageBack);

        VehicleRegistrationInfoResponse response = vehicleRegistrationInfoService.updateRegistrationWithImages(id, request);

        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật thông tin và ảnh đăng ký xe thành công"));
    }

    @GetMapping
    @Operation(summary = "Lấy danh sách tất cả đăng ký xe (có phân trang)")
    @PreAuthorize("hasRole('ADMIN') or hasRole('STAFF')")
    public ResponseEntity<ApiResponse<Page<VehicleRegistrationInfoResponse>>> getAllRegistrations(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "createdAt") String sortBy,
            @RequestParam(defaultValue = "desc") String sortDir) {

        Sort sort = sortDir.equalsIgnoreCase("desc")
                ? Sort.by(sortBy).descending()
                : Sort.by(sortBy).ascending();

        Pageable pageable = PageRequest.of(page, size, sort);
        Page<VehicleRegistrationInfoResponse> responses = vehicleRegistrationInfoService.getAllRegistrations(pageable);

        return ResponseEntity.ok(ApiResponse.success(responses, "Lấy danh sách đăng ký xe thành công"));
    }

    @DeleteMapping("/{id}")
    @Operation(summary = "Xóa đăng ký xe")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> deleteRegistration(@PathVariable Long id) {
        vehicleRegistrationInfoService.deleteRegistration(id);

        return ResponseEntity.ok(ApiResponse.success(null, "Xóa đăng ký xe thành công"));
    }

    @PutMapping(consumes = "multipart/form-data", path = "/{id}")
    @Operation(summary = "Cập nhật đăng ký xe với ảnh")
    public ResponseEntity<ApiResponse<VehicleRegistrationInfoResponse>> updateOrCreateRegistration(
            @PathVariable Long id,
            @RequestParam("plateNumber") String plateNumber,
            @RequestParam(value = "vinNumber", required = false) String vinNumber,
            @RequestParam(value = "engineNumber", required = false) String engineNumber,
            @RequestParam("vehicleType") LicenseType vehicleType,
            @RequestParam(value = "brand", required = false) String brand,
            @RequestParam(value = "model", required = false) String model,
            @RequestParam(value = "color", required = false) String color,
            @RequestParam(value = "manufactureYear", required = false) Integer manufactureYear,
            @RequestParam(value = "manufactureCountry", required = false) String manufactureCountry,
            @RequestParam(value = "notes", required = false) String notes,
            @RequestParam(value = "registrationImageFront", required = false) MultipartFile registrationImageFront,
            @RequestParam(value = "registrationImageBack", required = false) MultipartFile registrationImageBack,
            @RequestHeader("Authorization") String token) {

        // Tạo request object từ các tham số
        VehicleRegistrationInfoUpdateRequest request = new VehicleRegistrationInfoUpdateRequest();
        request.setPlateNumber(plateNumber);
        request.setVinNumber(vinNumber);
        request.setEngineNumber(engineNumber);
        request.setVehicleType(vehicleType);
        request.setBrand(brand);
        request.setModel(model);
        request.setColor(color);
        request.setManufactureYear(manufactureYear);
        request.setManufactureCountry(manufactureCountry);
        request.setNotes(notes);
        request.setRegistrationImageFront(registrationImageFront);
        request.setRegistrationImageBack(registrationImageBack);

        VehicleRegistrationInfoResponse response = vehicleRegistrationInfoService.updateRegistrationWithImages(id, request);

        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật đăng ký xe với ảnh thành công"));
    }

    @PutMapping(value = "/{id}/update", consumes = "multipart/form-data")
    @Operation(summary = "Cập nhật thông tin đăng ký xe")
    public ResponseEntity<ApiResponse<VehicleRegistrationInfoResponse>> updateRegistration(
            @PathVariable Long id,
            @RequestParam("plateNumber") String plateNumber,
            @RequestParam(value = "vinNumber", required = false) String vinNumber,
            @RequestParam(value = "engineNumber", required = false) String engineNumber,
            @RequestParam("vehicleType") LicenseType vehicleType,
            @RequestParam(value = "brand", required = false) String brand,
            @RequestParam(value = "model", required = false) String model,
            @RequestParam(value = "color", required = false) String color,
            @RequestParam(value = "manufactureYear", required = false) Integer manufactureYear,
            @RequestParam(value = "manufactureCountry", required = false) String manufactureCountry,
            @RequestParam(value = "notes", required = false) String notes,
            @RequestParam(value = "registrationImageFront", required = false) MultipartFile registrationImageFront,
            @RequestParam(value = "registrationImageBack", required = false) MultipartFile registrationImageBack,
            @RequestHeader("Authorization") String token) {

        // Tạo request object từ các tham số
        VehicleRegistrationInfoUpdateRequest request = new VehicleRegistrationInfoUpdateRequest();
        request.setPlateNumber(plateNumber);
        request.setVinNumber(vinNumber);
        request.setEngineNumber(engineNumber);
        request.setVehicleType(vehicleType);
        request.setBrand(brand);
        request.setModel(model);
        request.setColor(color);
        request.setManufactureYear(manufactureYear);
        request.setManufactureCountry(manufactureCountry);
        request.setNotes(notes);
        request.setRegistrationImageFront(registrationImageFront);
        request.setRegistrationImageBack(registrationImageBack);

        // Lấy userId từ token để xác thực quyền cập nhật
        Long userId = jwtUtil.getUserIdFromToken(token.substring(7));

        VehicleRegistrationInfoResponse response = vehicleRegistrationInfoService.updateRegistrationWithImages(id, request);

        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật đăng ký xe thành công"));
    }

    @GetMapping("/center/my-registrations")
    @Operation(summary = "[DEPRECATED] Lấy danh sách đăng ký xe theo trung tâm đăng kiểm của nhân viên", 
               description = "DEPRECATED: Use /api/vehicles/registrations/center/my-registrations instead. This endpoint returns VehicleRegistrationInfo (ownership documents), not inspection records.")
    @PreAuthorize("hasRole('REGISTRATION_STAFF')")
    @Deprecated
    public ResponseEntity<ApiResponse<Page<VehicleRegistrationInfoResponse>>> getRegistrationsByStaffCenter(
            @RequestHeader("Authorization") String token,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "createdAt") String sortBy,
            @RequestParam(defaultValue = "desc") String sortDir) {

        // Get user ID from token
        Long userId = jwtUtil.getUserIdFromToken(token.substring(7));
        
        // Get user's registration center from their profile
        vn.dktn.vts.entity.User user = userRepository.findById(userId)
                .orElseThrow(() -> new vn.dktn.vts.exception.ResourceNotFoundException("Không tìm thấy người dùng"));
        
        if (user.getUserProfile() == null || user.getUserProfile().getRegistrationCenter() == null) {
            throw new vn.dktn.vts.exception.CustomException(
                vn.dktn.vts.exception.ErrorCode.STAFF_CENTER_MISMATCH
            );
        }
        
        Long centerId = user.getUserProfile().getRegistrationCenter().getId();
        
        Sort sort = sortDir.equalsIgnoreCase("desc")
                ? Sort.by(sortBy).descending()
                : Sort.by(sortBy).ascending();

        Pageable pageable = PageRequest.of(page, size, sort);
        Page<VehicleRegistrationInfoResponse> responses = vehicleRegistrationInfoService.getRegistrationsByCenter(centerId, pageable);

        return ResponseEntity.ok(ApiResponse.success(responses, "Lấy danh sách đăng ký xe theo trung tâm thành công"));
    }

}
