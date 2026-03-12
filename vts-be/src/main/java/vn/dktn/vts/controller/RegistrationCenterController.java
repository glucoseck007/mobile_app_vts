package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.registrationcenter.RegistrationCenterDTO;
import vn.dktn.vts.service.RegistrationCenterService;

import java.util.List;

@Tag(name = "Registration Center", description = "Quản lý trung tâm đăng kiểm")
@RestController
@RequestMapping("/api/registration-centers")
@RequiredArgsConstructor
public class RegistrationCenterController {

    private final RegistrationCenterService registrationCenterService;

    /**
     * API lấy tất cả trung tâm đăng kiểm hoặc tìm kiếm theo từ khóa - có thể truy cập công khai
     * Hỗ trợ phân trang với các tham số page, size, và sort
     * Nếu có tham số keyword, sẽ thực hiện tìm kiếm theo từ khóa
     */
    @Operation(summary = "Lấy danh sách trung tâm đăng kiểm",
               description = "Lấy tất cả trung tâm đăng kiểm hoặc tìm kiếm theo từ khóa với phân trang")
    @GetMapping
    public ResponseEntity<ApiResponse<List<RegistrationCenterDTO>>> getAllOrSearchRegistrationCenters(
            @Parameter(description = "Từ khóa tìm kiếm") @RequestParam(required = false) String keyword,
            @Parameter(description = "Số trang (bắt đầu từ 0)") @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "Số lượng bản ghi mỗi trang") @RequestParam(defaultValue = "10") int size,
            @Parameter(description = "Trường sắp xếp") @RequestParam(defaultValue = "id") String sort) {

        Pageable pageable = PageRequest.of(page, size, Sort.by(sort).ascending());
        Page<RegistrationCenterDTO> centersPage;
        String message;

        // Nếu có keyword thì tìm kiếm, ngược lại lấy tất cả
        if (keyword != null && !keyword.trim().isEmpty()) {
            centersPage = registrationCenterService.searchRegistrationCentersWithPagination(keyword, pageable);
            message = "Tìm kiếm trung tâm đăng kiểm thành công";
        } else {
            centersPage = registrationCenterService.getAllRegistrationCentersWithPagination(pageable);
            message = "Lấy danh sách trung tâm đăng kiểm thành công";
        }

        ApiResponse<List<RegistrationCenterDTO>> response = ApiResponse.success(
                centersPage.getContent(),
                message);

        // Thêm thông tin phân trang vào meta
        response.getMeta().setPage(page);
        response.getMeta().setSize(size);
        response.getMeta().setTotalElements(centersPage.getTotalElements());
        response.getMeta().setTotalPages(centersPage.getTotalPages());

        return ResponseEntity.ok(response);
    }

    /**
     * API lấy chi tiết một trung tâm đăng kiểm theo ID - có thể truy cập công khai
     */
    @Operation(summary = "Lấy thông tin trung tâm đăng kiểm",
               description = "Lấy chi tiết một trung tâm đăng kiểm theo ID")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<RegistrationCenterDTO>> getRegistrationCenterById(
            @Parameter(description = "ID trung tâm đăng kiểm") @PathVariable Long id) {
        return registrationCenterService.getRegistrationCenterById(id)
                .map(center -> ResponseEntity.ok(ApiResponse.success(center, "Lấy thông tin trung tâm đăng kiểm thành công")))
                .orElse(ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(ApiResponse.error(HttpStatus.NOT_FOUND.value(), "Không tìm thấy trung tâm đăng kiểm với ID: " + id)));
    }

    /**
     * API tạo mới trung tâm đăng kiểm - chỉ ADMIN mới có quyền
     */
    @Operation(summary = "Tạo trung tâm đăng kiểm",
               description = "Tạo mới trung tâm đăng kiểm (chỉ ADMIN/MODERATOR)")
    @SecurityRequirement(name = "Bearer Authentication")
    @PostMapping
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<RegistrationCenterDTO>> createRegistrationCenter(
            @Parameter(description = "Thông tin trung tâm đăng kiểm") @RequestBody RegistrationCenterDTO registrationCenterDTO) {
        RegistrationCenterDTO createdCenter = registrationCenterService.createRegistrationCenter(registrationCenterDTO);
        return new ResponseEntity<>(ApiResponse.created(createdCenter, "Tạo trung tâm đăng kiểm thành công"), HttpStatus.CREATED);
    }

    /**
     * API cập nhật thông tin trung tâm đăng kiểm - chỉ ADMIN mới có quyền
     */
    @Operation(summary = "Cập nhật trung tâm đăng kiểm",
               description = "Cập nhật thông tin trung tâm đăng kiểm (chỉ ADMIN/MODERATOR)")
    @SecurityRequirement(name = "Bearer Authentication")
    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<RegistrationCenterDTO>> updateRegistrationCenter(
            @Parameter(description = "ID trung tâm đăng kiểm") @PathVariable Long id,
            @Parameter(description = "Thông tin cập nhật") @RequestBody RegistrationCenterDTO registrationCenterDTO) {
        return registrationCenterService.updateRegistrationCenter(id, registrationCenterDTO)
                .map(center -> ResponseEntity.ok(ApiResponse.success(center, "Cập nhật trung tâm đăng kiểm thành công")))
                .orElse(ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(ApiResponse.error(HttpStatus.NOT_FOUND.value(), "Không tìm thấy trung tâm đăng kiểm với ID: " + id)));
    }

    /**
     * API xóa trung tâm đăng kiểm - chỉ ADMIN mới có quyền
     */
    @Operation(summary = "Xóa trung tâm đăng kiểm",
               description = "Xóa trung tâm đăng kiểm (chỉ ADMIN/MODERATOR)")
    @SecurityRequirement(name = "Bearer Authentication")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<Void>> deleteRegistrationCenter(
            @Parameter(description = "ID trung tâm đăng kiểm") @PathVariable Long id) {
        boolean deleted = registrationCenterService.deleteRegistrationCenter(id);
        if (deleted) {
            return ResponseEntity.ok(ApiResponse.success(null, "Xóa trung tâm đăng kiểm thành công"));
        } else {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(ApiResponse.error(HttpStatus.NOT_FOUND.value(), "Không tìm thấy trung tâm đăng kiểm với ID: " + id));
        }
    }

    /**
     * API tìm kiếm trung tâm đăng kiểm với tham số q hoặc province
     * - Tham số 'q': tìm kiếm trong tên, địa chỉ và tỉnh thành
     * - Tham số 'province': tìm kiếm nhanh chỉ theo tỉnh thành
     * Trả về tất cả kết quả matching mà không phân trang
     */
    @Operation(summary = "Tìm kiếm trung tâm đăng kiểm",
               description = "Tìm kiếm trung tâm đăng kiểm theo từ khóa chung (q) hoặc theo tỉnh thành (province). Trả về tất cả kết quả mà không phân trang")
    @GetMapping("/search")
    public ResponseEntity<ApiResponse<List<RegistrationCenterDTO>>> searchRegistrationCenters(
            @Parameter(description = "Từ khóa tìm kiếm chung (tên, địa chỉ, tỉnh thành)") @RequestParam(required = false) String q,
            @Parameter(description = "Tỉnh thành (tìm kiếm nhanh hơn)") @RequestParam(required = false) String province) {

        // Kiểm tra tham số đầu vào
        if ((q == null || q.trim().isEmpty()) && (province == null || province.trim().isEmpty())) {
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "Vui lòng cung cấp tham số 'q' hoặc 'province' để tìm kiếm"));
        }

        List<RegistrationCenterDTO> centers;
        String message;

        // Ưu tiên tìm kiếm theo province nếu có (nhanh hơn)
        if (province != null && !province.trim().isEmpty()) {
            centers = registrationCenterService.searchAllByProvince(province);
            message = "Tìm kiếm trung tâm đăng kiểm theo tỉnh thành thành công";
        } else {
            centers = registrationCenterService.searchAllByKeyword(q);
            message = "Tìm kiếm trung tâm đăng kiểm theo từ khóa thành công";
        }

        return ResponseEntity.ok(ApiResponse.success(centers, message));
    }

    /**
     * API lấy danh sách tất cả các tỉnh thành từ trung tâm đăng kiểm
     */
    @Operation(summary = "Lấy danh sách tỉnh thành",
               description = "Lấy danh sách tất cả các tỉnh thành có trung tâm đăng kiểm")
    @GetMapping("/provinces")
    public ResponseEntity<ApiResponse<List<String>>> getAllProvinces() {
        List<String> provinces = registrationCenterService.getAllProvinces();
        return ResponseEntity.ok(ApiResponse.success(provinces, "Lấy danh sách tỉnh thành thành công"));
    }

    /**
     * API tìm kiếm tỉnh thành theo từ khóa
     * Hỗ trợ tìm kiếm không dấu (ví dụ: "ha noi" tìm được "Hà Nội")
     */
    @Operation(summary = "Tìm kiếm tỉnh thành",
               description = "Tìm kiếm các tỉnh thành có trung tâm đăng kiểm theo từ khóa (hỗ trợ tìm kiếm không dấu)")
    @GetMapping("/provinces/search")
    public ResponseEntity<ApiResponse<List<String>>> searchProvinces(
            @Parameter(description = "Từ khóa tìm kiếm tỉnh thành") @RequestParam String q) {

        if (q == null || q.trim().isEmpty()) {
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "Vui lòng cung cấp từ khóa tìm kiếm 'q'"));
        }

        List<String> provinces = registrationCenterService.searchProvinces(q);
        String message = provinces.isEmpty() ?
                "Không tìm thấy tỉnh thành nào phù hợp" :
                "Tìm kiếm tỉnh thành thành công";

        return ResponseEntity.ok(ApiResponse.success(provinces, message));
    }

    /**
     * API lấy danh sách trung tâm đăng kiểm của tỉnh Thái Nguyên và Bắc Kạn
     */
    @Operation(summary = "Lấy trung tâm đăng kiểm Thái Nguyên và Bắc Kạn",
               description = "Lấy danh sách tất cả trung tâm đăng kiểm thuộc tỉnh Thái Nguyên và Bắc Kạn")
    @GetMapping("/thai-nguyen")
    public ResponseEntity<ApiResponse<List<RegistrationCenterDTO>>> getThaiNguyenAndBacKanCenters() {
        List<RegistrationCenterDTO> centers = registrationCenterService.getThaiNguyenAndBacKanCenters();
        String message = centers.isEmpty() ?
                "Không tìm thấy trung tâm đăng kiểm nào thuộc Thái Nguyên và Bắc Kạn" :
                "Lấy danh sách trung tâm đăng kiểm Thái Nguyên và Bắc Kạn thành công";
        return ResponseEntity.ok(ApiResponse.success(centers, message));
    }
}
