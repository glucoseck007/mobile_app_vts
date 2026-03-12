package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.passengerbusstation.RouteDetailDTO;
import vn.dktn.vts.service.RouteDetailService;

import java.util.List;

@Tag(name = "Route Detail", description = "Quản lý chi tiết hành trình tuyến xe")
@RestController
@RequestMapping("/api/route-details")
@RequiredArgsConstructor
public class RouteDetailController {

    private final RouteDetailService routeDetailService;

    /**
     * Lấy tất cả chi tiết hành trình của một tuyến xe
     */
    @Operation(summary = "Lấy chi tiết hành trình theo tuyến xe", description = "Lấy danh sách tất cả điểm dừng trên hành trình của một tuyến xe khách")
    @GetMapping("/passenger-route/{passengerRouteId}")
    public ResponseEntity<ApiResponse<List<RouteDetailDTO>>> getRouteDetailsByPassengerRoute(
            @Parameter(description = "ID của tuyến xe khách") @PathVariable Long passengerRouteId) {

        List<RouteDetailDTO> routeDetails = routeDetailService.getRouteDetailsByPassengerRouteId(passengerRouteId);

        return ResponseEntity.ok(ApiResponse.success(routeDetails, "Lấy chi tiết hành trình thành công"));
    }

    /**
     * Tạo chi tiết hành trình mới
     */
    @Operation(summary = "Tạo chi tiết hành trình mới", description = "Thêm một điểm dừng mới vào hành trình tuyến xe")
    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<RouteDetailDTO>> createRouteDetail(
            @RequestBody RouteDetailDTO routeDetailDTO) {

        RouteDetailDTO createdRouteDetail = routeDetailService.createRouteDetail(routeDetailDTO);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.created(createdRouteDetail, "Tạo chi tiết hành trình thành công"));
    }

    /**
     * Cập nhật chi tiết hành trình
     */
    @Operation(summary = "Cập nhật chi tiết hành trình", description = "Cập nhật thông tin của một điểm dừng trong hành trình")
    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<RouteDetailDTO>> updateRouteDetail(
            @Parameter(description = "ID của chi tiết hành trình") @PathVariable Long id,
            @RequestBody RouteDetailDTO routeDetailDTO) {

        RouteDetailDTO updatedRouteDetail = routeDetailService.updateRouteDetail(id, routeDetailDTO);

        return ResponseEntity.ok(ApiResponse.success(updatedRouteDetail, "Cập nhật chi tiết hành trình thành công"));
    }

    /**
     * Xóa chi tiết hành trình
     */
    @Operation(summary = "Xóa chi tiết hành trình", description = "Xóa một điểm dừng khỏi hành trình tuyến xe")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<String>> deleteRouteDetail(
            @Parameter(description = "ID của chi tiết hành trình") @PathVariable Long id) {

        routeDetailService.deleteRouteDetail(id);

        return ResponseEntity
                .ok(ApiResponse.success("Đã xóa chi tiết hành trình ID: " + id, "Xóa chi tiết hành trình thành công"));
    }

    /**
     * Tạo nhiều chi tiết hành trình cho một tuyến xe
     */
    @Operation(summary = "Tạo nhiều chi tiết hành trình", description = "Thêm nhiều điểm dừng cùng lúc cho một tuyến xe. API này sẽ xóa tất cả chi tiết cũ và tạo mới.")
    @PostMapping("/bulk/{passengerRouteId}")
    @PreAuthorize("hasRole('ADMIN')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<List<RouteDetailDTO>>> createBulkRouteDetails(
            @Parameter(description = "ID của tuyến xe khách") @PathVariable Long passengerRouteId,
            @RequestBody List<RouteDetailDTO> routeDetailDTOs) {

        List<RouteDetailDTO> createdRouteDetails = routeDetailService
                .createRouteDetailsForPassengerRoute(passengerRouteId, routeDetailDTOs);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.created(createdRouteDetails, "Tạo danh sách chi tiết hành trình thành công"));
    }

    /**
     * Phân tích chuỗi hành trình thành chi tiết có cấu trúc
     */
    @Operation(summary = "Phân tích chuỗi hành trình", description = "Chuyển đổi chuỗi hành trình dạng 'A - B - C' thành danh sách chi tiết có thứ tự")
    @PostMapping("/parse/{passengerRouteId}")
    @PreAuthorize("hasRole('ADMIN')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<List<RouteDetailDTO>>> parseRouteString(
            @Parameter(description = "ID của tuyến xe khách") @PathVariable Long passengerRouteId,
            @RequestBody String routeString) {

        List<RouteDetailDTO> parsedRouteDetails = routeDetailService
                .parseRouteDetailsFromString(routeString, passengerRouteId);

        return ResponseEntity.ok(ApiResponse.success(parsedRouteDetails, "Phân tích chuỗi hành trình thành công"));
    }
}
