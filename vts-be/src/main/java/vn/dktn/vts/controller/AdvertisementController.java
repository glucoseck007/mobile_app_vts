package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.advertisement.AdvertisementRequest;
import vn.dktn.vts.dto.advertisement.AdvertisementResponse;
import vn.dktn.vts.service.AdvertisementService;

import java.time.LocalDate;
import java.util.List;

@Tag(name = "Advertisement Management", description = "Quản lý quảng cáo trong hệ thống")
@RestController
@RequestMapping("/api/advertisements")
@SecurityRequirement(name = "Bearer Authentication")
public class AdvertisementController {

    @Autowired
    private AdvertisementService advertisementService;

    @Operation(summary = "Tạo quảng cáo mới", description = "Tạo một quảng cáo mới trong hệ thống")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @PostMapping
    public ResponseEntity<ApiResponse<AdvertisementResponse>> createAdvertisement(
            @Valid @RequestBody AdvertisementRequest request) {
        AdvertisementResponse response = advertisementService.createAdvertisement(request);
        return ResponseEntity.ok(ApiResponse.created(response, "Tạo quảng cáo thành công"));
    }

    @Operation(summary = "Lấy danh sách tất cả quảng cáo", description = "Lấy tất cả quảng cáo trong hệ thống")
    @GetMapping
    public ResponseEntity<ApiResponse<List<AdvertisementResponse>>> getAllAdvertisements() {
        List<AdvertisementResponse> advertisements = advertisementService.getAllAdvertisements();
        return ResponseEntity.ok(ApiResponse.success(advertisements, "Lấy danh sách quảng cáo thành công"));
    }

    @Operation(summary = "Lấy quảng cáo theo ID", description = "Lấy thông tin chi tiết của một quảng cáo")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<AdvertisementResponse>> getAdvertisementById(
            @Parameter(description = "ID của quảng cáo") @PathVariable Long id) {
        AdvertisementResponse response = advertisementService.getAdvertisementById(id);
        return ResponseEntity.ok(ApiResponse.success(response, "Lấy thông tin quảng cáo thành công"));
    }

    @Operation(summary = "Cập nhật quảng cáo", description = "Cập nhật thông tin quảng cáo theo ID")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<AdvertisementResponse>> updateAdvertisement(
            @Parameter(description = "ID của quảng cáo") @PathVariable Long id,
            @Valid @RequestBody AdvertisementRequest request) {
        AdvertisementResponse response = advertisementService.updateAdvertisement(id, request);
        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật quảng cáo thành công"));
    }

    @Operation(summary = "Xóa quảng cáo", description = "Xóa quảng cáo theo ID")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteAdvertisement(
            @Parameter(description = "ID của quảng cáo") @PathVariable Long id) {
        advertisementService.deleteAdvertisement(id);
        return ResponseEntity.ok(ApiResponse.success(null, "Xóa quảng cáo thành công"));
    }

    @Operation(summary = "Lấy quảng cáo đang hoạt động", description = "Lấy tất cả quảng cáo đang hoạt động hiện tại")
    @GetMapping("/active")
    public ResponseEntity<ApiResponse<List<AdvertisementResponse>>> getActiveAdvertisements() {
        List<AdvertisementResponse> advertisements = advertisementService.getActiveAdvertisements();
        return ResponseEntity.ok(ApiResponse.success(advertisements, "Lấy danh sách quảng cáo đang hoạt động thành công"));
    }

    @Operation(summary = "Lấy quảng cáo theo vị trí", description = "Lấy tất cả quảng cáo theo vị trí cụ thể")
    @GetMapping("/position/{position}")
    public ResponseEntity<ApiResponse<List<AdvertisementResponse>>> getAdvertisementsByPosition(
            @Parameter(description = "Vị trí hiển thị quảng cáo") @PathVariable String position) {
        List<AdvertisementResponse> advertisements = advertisementService.getAdvertisementsByPosition(position);
        return ResponseEntity.ok(ApiResponse.success(advertisements, "Lấy danh sách quảng cáo theo vị trí thành công"));
    }

    @Operation(summary = "Lấy quảng cáo đang hoạt động theo vị trí",
               description = "Lấy tất cả quảng cáo đang hoạt động theo vị trí cụ thể")
    @GetMapping("/active/position/{position}")
    public ResponseEntity<ApiResponse<List<AdvertisementResponse>>> getActiveAdvertisementsByPosition(
            @Parameter(description = "Vị trí hiển thị quảng cáo") @PathVariable String position) {
        List<AdvertisementResponse> advertisements = advertisementService.getActiveAdvertisementsByPosition(position);
        return ResponseEntity.ok(ApiResponse.success(advertisements, "Lấy danh sách quảng cáo đang hoạt động theo vị trí thành công"));
    }

    @Operation(summary = "Tìm kiếm quảng cáo theo tiêu đề", description = "Tìm kiếm quảng cáo dựa trên tiêu đề")
    @GetMapping("/search")
    public ResponseEntity<ApiResponse<List<AdvertisementResponse>>> searchAdvertisementsByTitle(
            @Parameter(description = "Từ khóa tìm kiếm trong tiêu đề")
            @RequestParam String title) {
        List<AdvertisementResponse> advertisements = advertisementService.searchAdvertisementsByTitle(title);
        return ResponseEntity.ok(ApiResponse.success(advertisements, "Tìm kiếm quảng cáo thành công"));
    }

    @Operation(summary = "Lấy quảng cáo theo khoảng thời gian",
               description = "Lấy tất cả quảng cáo trong khoảng thời gian cụ thể")
    @GetMapping("/date-range")
    public ResponseEntity<ApiResponse<List<AdvertisementResponse>>> getAdvertisementsByDateRange(
            @Parameter(description = "Ngày bắt đầu (yyyy-MM-dd)")
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @Parameter(description = "Ngày kết thúc (yyyy-MM-dd)")
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate) {
        List<AdvertisementResponse> advertisements = advertisementService.getAdvertisementsByDateRange(startDate, endDate);
        return ResponseEntity.ok(ApiResponse.success(advertisements, "Lấy danh sách quảng cáo theo khoảng thời gian thành công"));
    }

    @Operation(summary = "Tạo quảng cáo mới với upload ảnh", description = "Tạo quảng cáo mới và upload ảnh lên S3")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @PostMapping("/with-image")
    public ResponseEntity<ApiResponse<AdvertisementResponse>> createAdvertisementWithImage(
            @Parameter(description = "Tiêu đề quảng cáo") @RequestParam String title,
            @Parameter(description = "URL liên kết (tùy chọn)") @RequestParam(required = false) String linkUrl,
            @Parameter(description = "Vị trí hiển thị") @RequestParam String position,
            @Parameter(description = "Ngày bắt đầu (yyyy-MM-dd)") @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @Parameter(description = "Ngày kết thúc (yyyy-MM-dd)") @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate,
            @Parameter(description = "File ảnh quảng cáo") @RequestParam("image") MultipartFile imageFile) {
        AdvertisementResponse response = advertisementService.createAdvertisementWithImage(
                title, linkUrl, position, startDate, endDate, imageFile);
        return ResponseEntity.ok(ApiResponse.created(response, "Tạo quảng cáo với ảnh thành công"));
    }

    @Operation(summary = "Cập nhật quảng cáo với upload ảnh mới", description = "Cập nhật quảng cáo và upload ảnh mới lên S3")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @PutMapping("/{id}/with-image")
    public ResponseEntity<ApiResponse<AdvertisementResponse>> updateAdvertisementWithImage(
            @Parameter(description = "ID của quảng cáo") @PathVariable Long id,
            @Parameter(description = "Tiêu đề quảng cáo") @RequestParam String title,
            @Parameter(description = "URL liên kết (tùy chọn)") @RequestParam(required = false) String linkUrl,
            @Parameter(description = "Vị trí hiển thị") @RequestParam String position,
            @Parameter(description = "Ngày bắt đầu (yyyy-MM-dd)") @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @Parameter(description = "Ngày kết thúc (yyyy-MM-dd)") @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate,
            @Parameter(description = "File ảnh quảng cáo mới") @RequestParam("image") MultipartFile imageFile) {
        AdvertisementResponse response = advertisementService.updateAdvertisementWithImage(
                id, title, linkUrl, position, startDate, endDate, imageFile);
        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật quảng cáo với ảnh thành công"));
    }

    @Operation(summary = "Chỉ cập nhật ảnh quảng cáo", description = "Chỉ cập nhật ảnh của quảng cáo mà không thay đổi thông tin khác")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @PutMapping("/{id}/image")
    public ResponseEntity<ApiResponse<AdvertisementResponse>> updateAdvertisementImage(
            @Parameter(description = "ID của quảng cáo") @PathVariable Long id,
            @Parameter(description = "File ảnh mới") @RequestParam("image") MultipartFile imageFile) {
        AdvertisementResponse response = advertisementService.updateAdvertisementImage(id, imageFile);
        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật ảnh quảng cáo thành công"));
    }
}
