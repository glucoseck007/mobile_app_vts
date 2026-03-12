package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.bus.BusRouteDTO;
import vn.dktn.vts.service.BusRouteService;

import jakarta.validation.Valid;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/bus-routes")
@RequiredArgsConstructor
@Tag(name = "Bus Route Management", description = "API quản lý tuyến xe buýt Thái Nguyên")
@CrossOrigin(origins = "*")
public class BusRouteController {

    private final BusRouteService busRouteService;

    @Operation(summary = "Lấy tất cả danh sách các tuyến xe buýt có phân trang")
    @GetMapping
    public ResponseEntity<ApiResponse<List<BusRouteDTO>>> getAllBusRoutes(
            @Parameter(description = "Số trang (bắt đầu từ 0)")
            @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "Số lượng bản ghi trên một trang")
            @RequestParam(defaultValue = "15") int size,
            @Parameter(description = "Trường sắp xếp (id, routeName, routeCode...)")
            @RequestParam(defaultValue = "id") String sortBy,
            @Parameter(description = "Hướng sắp xếp (asc hoặc desc)")
            @RequestParam(defaultValue = "asc") String sortDir) {

        Sort sort = sortDir.equalsIgnoreCase("desc") ?
            Sort.by(sortBy).descending() :
            Sort.by(sortBy).ascending();

        Pageable pageable = PageRequest.of(page, size, sort);
        Page<BusRouteDTO> routesPage = busRouteService.getAllBusRoutesWithPagination(pageable);

        return ResponseEntity.ok(ApiResponse.successWithPagination(
            routesPage.getContent(),
            "Lấy danh sách tuyến xe thành công",
            routesPage.getNumber(),
            routesPage.getSize(),
            routesPage.getTotalElements(),
            routesPage.getTotalPages()
        ));
    }

    @Operation(summary = "Lấy thông tin tuyến xe theo ID")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<BusRouteDTO>> getBusRouteById(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable Long id) {

        return busRouteService.getBusRouteById(id)
            .map(route -> ResponseEntity.ok(ApiResponse.success(route, "Lấy thông tin tuyến xe thành công")))
            .orElse(ResponseEntity.notFound().build());
    }

    @Operation(summary = "Lấy thông tin tuyến xe theo mã số")
    @GetMapping("/code/{routeCode}")
    public ResponseEntity<ApiResponse<BusRouteDTO>> getBusRouteByCode(
            @Parameter(description = "Mã số tuyến xe (VD: Tuyến số 01)")
            @PathVariable String routeCode) {

        return busRouteService.getBusRouteByCode(routeCode)
            .map(route -> ResponseEntity.ok(ApiResponse.success(route, "Lấy thông tin tuyến xe thành công")))
            .orElse(ResponseEntity.notFound().build());
    }

    @Operation(summary = "Tìm kiếm tuyến xe nâng cao theo nhiều tiêu chí")
    @GetMapping("/search")
    public ResponseEntity<ApiResponse<List<BusRouteDTO>>> advancedSearchBusRoutes(
            @Parameter(description = "Từ khóa tìm kiếm chung")
            @RequestParam(required = false) String keyword,
            @Parameter(description = "Tên tuyến xe")
            @RequestParam(required = false) String routeName,
            @Parameter(description = "Điểm đầu")
            @RequestParam(required = false) String startPoint,
            @Parameter(description = "Điểm cuối")
            @RequestParam(required = false) String endPoint,
            @Parameter(description = "Giờ khởi hành (định dạng HH:mm)")
            @RequestParam(required = false) String departureTime,
            @Parameter(description = "Chỉ lấy tuyến đang hoạt động")
            @RequestParam(defaultValue = "true") Boolean activeOnly) {

        List<BusRouteDTO> routes = busRouteService.advancedSearchBusRoutes(
            keyword, routeName, startPoint, endPoint, departureTime, activeOnly);

        String message = String.format("Tìm thấy %d tuyến xe phù hợp với tiêu chí tìm kiếm", routes.size());
        return ResponseEntity.ok(ApiResponse.success(routes, message));
    }

    @Operation(summary = "Tạo tuyến xe mới")
    @PostMapping
    public ResponseEntity<ApiResponse<BusRouteDTO>> createBusRoute(
            @Valid @RequestBody BusRouteDTO routeDTO) {

        try {
            BusRouteDTO createdRoute = busRouteService.createBusRoute(routeDTO);
            return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success(createdRoute, "Tạo tuyến xe mới thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Cập nhật thông tin tuyến xe")
    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<BusRouteDTO>> updateBusRoute(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable Long id,
            @Valid @RequestBody BusRouteDTO routeDTO) {

        try {
            BusRouteDTO updatedRoute = busRouteService.updateBusRoute(id, routeDTO);
            return ResponseEntity.ok(ApiResponse.success(updatedRoute, "Cập nhật tuyến xe thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Xóa tuyến xe")
    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteBusRoute(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable Long id) {

        try {
            busRouteService.deleteBusRoute(id);
            return ResponseEntity.ok(ApiResponse.success(null, "Xóa tuyến xe thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Bật/tắt trạng thái hoạt động của tuyến xe")
    @PatchMapping("/{id}/toggle-status")
    public ResponseEntity<ApiResponse<Void>> toggleBusRouteStatus(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable Long id) {

        try {
            busRouteService.toggleBusRouteStatus(id);
            return ResponseEntity.ok(ApiResponse.success(null, "Thay đổi trạng thái tuyến xe thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Lấy thống kê tổng quan về tuyến xe buýt")
    @GetMapping("/statistics")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getBusRouteStatistics() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalActiveRoutes", busRouteService.getTotalActiveRoutes());
        stats.put("totalDailyTrips", busRouteService.getTotalDailyTrips());
        stats.put("totalRoutes", busRouteService.getAllBusRoutes().size());

        return ResponseEntity.ok(ApiResponse.success(stats, "Lấy thống kê thành công"));
    }


}
