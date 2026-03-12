package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.bus.RouteStopDTO;
import vn.dktn.vts.service.RouteStopService;

import java.util.List;

@RestController
@RequestMapping("/api/route-stops")
@RequiredArgsConstructor
@Tag(name = "Route Stop Management", description = "API quản lý hành trình chạy xe - các điểm dừng trên tuyến")
@CrossOrigin(origins = "*")
public class RouteStopController {

    private final RouteStopService routeStopService;

    @Operation(summary = "Lấy danh sách điểm dừng theo tuyến xe")
    @GetMapping("/bus-route/{busRouteId}")
    public ResponseEntity<ApiResponse<List<RouteStopDTO>>> getRouteStopsByBusRoute(
            @Parameter(description = "ID của tuyến xe buýt")
            @PathVariable Long busRouteId) {

        List<RouteStopDTO> routeStops = routeStopService.getRouteStopsByBusRouteId(busRouteId);
        return ResponseEntity.ok(ApiResponse.success(routeStops, "Lấy danh sách điểm dừng thành công"));
    }

    @Operation(summary = "Thêm điểm dừng mới vào tuyến")
    @PostMapping
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<RouteStopDTO>> createRouteStop(
            @Valid @RequestBody RouteStopDTO routeStopDTO) {

        RouteStopDTO createdStop = routeStopService.createRouteStop(routeStopDTO);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success(createdStop, "Thêm điểm dừng thành công"));
    }

    @Operation(summary = "Thêm nhiều điểm dừng cùng lúc cho một tuyến")
    @PostMapping("/batch")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<List<RouteStopDTO>>> createMultipleRouteStops(
            @Parameter(description = "ID của tuyến xe buýt")
            @RequestParam Long busRouteId,
            @Valid @RequestBody List<RouteStopDTO> routeStops) {

        // Gán busRouteId cho tất cả các stop
        routeStops.forEach(stop -> stop.setBusRouteId(busRouteId));

        List<RouteStopDTO> createdStops = routeStops.stream()
                .map(routeStopService::createRouteStop)
                .toList();

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success(createdStops, "Thêm nhiều điểm dừng thành công"));
    }

    @Operation(summary = "Tạo hành trình từ chuỗi mô tả")
    @PostMapping("/from-description")
    public ResponseEntity<ApiResponse<String>> createRouteStopsFromDescription(
            @Parameter(description = "ID của tuyến xe buýt")
            @RequestParam Long busRouteId,
            @Parameter(description = "Chuỗi mô tả hành trình (VD: 'Phường Tân Long-Dương Tự Minh-Ngã 3 Mỏ Bạch')")
            @RequestParam String journeyDescription) {

        routeStopService.createRouteStopsFromDescription(busRouteId, journeyDescription);
        return ResponseEntity.ok(ApiResponse.success(null, "Tạo hành trình từ mô tả thành công"));
    }

    @Operation(summary = "Cập nhật điểm dừng")
    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<RouteStopDTO>> updateRouteStop(
            @Parameter(description = "ID của điểm dừng")
            @PathVariable Long id,
            @Valid @RequestBody RouteStopDTO routeStopDTO) {

        RouteStopDTO updatedStop = routeStopService.updateRouteStop(id, routeStopDTO);
        return ResponseEntity.ok(ApiResponse.success(updatedStop, "Cập nhật điểm dừng thành công"));
    }

    @Operation(summary = "Xóa điểm dừng (soft delete)")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<String>> deleteRouteStop(
            @Parameter(description = "ID của điểm dừng")
            @PathVariable Long id) {

        routeStopService.deleteRouteStop(id);
        return ResponseEntity.ok(ApiResponse.success(null, "Xóa điểm dừng thành công"));
    }

    @Operation(summary = "Sắp xếp lại thứ tự các điểm dừng")
    @PutMapping("/reorder")
    public ResponseEntity<ApiResponse<List<RouteStopDTO>>> reorderRouteStops(
            @Parameter(description = "ID của tuyến xe buýt")
            @RequestParam Long busRouteId,
            @Parameter(description = "Danh sách ID điểm dừng theo thứ tự mới")
            @RequestBody List<Long> stopIds) {

        // Logic sắp xếp lại thứ tự
        List<RouteStopDTO> reorderedStops = routeStopService.getRouteStopsByBusRouteId(busRouteId);
        // TODO: Implement reorder logic if needed

        return ResponseEntity.ok(ApiResponse.success(reorderedStops, "Sắp xếp lại thứ tự điểm dừng thành công"));
    }

    @Operation(summary = "Lấy chi tiết điểm dừng theo ID")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<RouteStopDTO>> getRouteStopById(
            @Parameter(description = "ID của điểm dừng")
            @PathVariable Long id) {

        RouteStopDTO routeStop = routeStopService.getRouteStopById(id);

        return routeStop != null
                ? ResponseEntity.ok(ApiResponse.success(routeStop, "Lấy thông tin điểm dừng thành công"))
                : ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(ApiResponse.error(404, "Không tìm thấy điểm dừng với ID: " + id));
    }

    @Operation(summary = "Tìm kiếm điểm dừng theo từ khóa")
    @GetMapping("/search")
    public ResponseEntity<ApiResponse<List<RouteStopDTO>>> searchRouteStops(
            @Parameter(description = "Từ khóa tìm kiếm", example = "Bến xe")
            @RequestParam String keyword) {

        List<RouteStopDTO> routeStops = routeStopService.searchRouteStopsByKeyword(keyword);

        String message = routeStops.isEmpty()
                ? "Không tìm thấy điểm dừng nào với từ khóa: " + keyword
                : String.format("Tìm thấy %d điểm dừng với từ khóa: %s", routeStops.size(), keyword);

        return ResponseEntity.ok(ApiResponse.success(routeStops, message));
    }

    @Operation(summary = "Bật/tắt trạng thái hoạt động của điểm dừng")
    @PatchMapping("/{id}/toggle-status")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<RouteStopDTO>> toggleRouteStopStatus(
            @Parameter(description = "ID của điểm dừng")
            @PathVariable Long id) {

        RouteStopDTO updatedStop = routeStopService.toggleRouteStopStatus(id);

        return updatedStop != null
                ? ResponseEntity.ok(ApiResponse.success(updatedStop, "Thay đổi trạng thái điểm dừng thành công"))
                : ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(ApiResponse.error(404, "Không tìm thấy điểm dừng với ID: " + id));
    }

    @Operation(summary = "Xuất danh sách điểm dừng của tuyến")
    @GetMapping("/export/{busRouteId}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<String>> exportRouteStops(
            @Parameter(description = "ID của tuyến xe buýt")
            @PathVariable Long busRouteId,
            @Parameter(description = "Định dạng file xuất", example = "csv")
            @RequestParam(defaultValue = "csv") String format) {

        String exportResult = routeStopService.exportRouteStops(busRouteId, format);

        return ResponseEntity.ok(ApiResponse.success(exportResult,
                "Xuất danh sách điểm dừng thành công"));
    }
}
