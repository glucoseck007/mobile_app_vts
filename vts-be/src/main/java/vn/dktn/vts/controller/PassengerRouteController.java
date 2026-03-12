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
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.passengerbusstation.DepartureScheduleDTO;
import vn.dktn.vts.dto.passengerbusstation.PassengerRouteDTO;
import vn.dktn.vts.service.PassengerRouteService;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Tag(name = "Passenger Route", description = "Quản lý tuyến xe khách")
@RestController
@RequestMapping("/api/passenger-routes")
@RequiredArgsConstructor
public class PassengerRouteController {

    private final PassengerRouteService passengerRouteService;

    /**
     * API quản lý tuyến xe khách
     * GET: lấy danh sách hoặc tìm kiếm
     * GET với id: lấy chi tiết
     * POST: tạo mới (id phải null)
     * PUT /{id}: cập nhật tuyến xe
     * DELETE: xóa tuyến xe
     */

    /**
     * Lấy danh sách hoặc tìm kiếm tuyến xe khách
     */
    @Operation(summary = "Lấy danh sách tuyến xe khách", description = "API đa năng cho quản lý tuyến xe khách - lấy danh sách hoặc tìm kiếm")
    @GetMapping
    public ResponseEntity<ApiResponse<List<PassengerRouteDTO>>> getAllOrSearchPassengerRoutes(
            @Parameter(description = "Từ khóa tìm kiếm") @RequestParam(required = false) String keyword,
            @Parameter(description = "Tỉnh thành phố") @RequestParam(required = false) String province,
            @Parameter(description = "ID bến xe khởi hành") @RequestParam(required = false) Long departureStationId,
            @Parameter(description = "ID bến xe kết thúc") @RequestParam(required = false) Long arrivalStationId,
            @Parameter(description = "Khoảng cách tối thiểu") @RequestParam(required = false) Integer minDistance,
            @Parameter(description = "Khoảng cách tối đa") @RequestParam(required = false) Integer maxDistance,
            @Parameter(description = "Số trang", example = "0") @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "Kích thước trang", example = "10") @RequestParam(defaultValue = "10") int size,
            @Parameter(description = "Sắp xếp theo trường", example = "id") @RequestParam(defaultValue = "id") String sort,
            @Parameter(description = "Hướng sắp xếp (asc/desc)", example = "desc") @RequestParam(defaultValue = "desc") String sortDirection) {

        // Tạo Pageable với sort direction
        Sort.Direction direction = sortDirection.equalsIgnoreCase("desc") ? Sort.Direction.DESC : Sort.Direction.ASC;
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sort));

        Page<PassengerRouteDTO> routesPage;
        String message;

        // Xác định nếu cần áp dụng bộ lọc đầy đủ
        boolean hasAdvancedFilters = departureStationId != null || arrivalStationId != null ||
                                   minDistance != null || maxDistance != null;

        if (hasAdvancedFilters || (keyword != null && !keyword.trim().isEmpty()) ||
            (province != null && !province.trim().isEmpty())) {

            // Tạo bộ lọc từ các tham số
            Map<String, Object> filters = new HashMap<>();
            if (keyword != null && !keyword.trim().isEmpty()) {
                filters.put("keyword", keyword);
            }
            if (province != null && !province.trim().isEmpty()) {
                filters.put("province", province);
            }
            if (departureStationId != null) {
                filters.put("departureStationId", departureStationId);
            }
            if (arrivalStationId != null) {
                filters.put("arrivalStationId", arrivalStationId);
            }
            if (minDistance != null) {
                filters.put("minDistance", minDistance);
            }
            if (maxDistance != null) {
                filters.put("maxDistance", maxDistance);
            }

            // Sử dụng API lọc nâng cao
            routesPage = passengerRouteService.filterPassengerRoutes(filters, pageable);
            message = "Lọc tuyến xe khách thành công";
        } else {
            // Lấy tất cả nếu không có bộ lọc nào được áp dụng
            routesPage = passengerRouteService.getAllPassengerRoutesWithPagination(pageable);
            message = "Lấy danh sách tuyến xe khách thành công";
        }

        ApiResponse<List<PassengerRouteDTO>> response = ApiResponse.success(
                routesPage.getContent(), message);

        // Thêm thông tin phân trang vào meta
        response.getMeta().setPage(page);
        response.getMeta().setSize(size);
        response.getMeta().setTotalElements(routesPage.getTotalElements());
        response.getMeta().setTotalPages(routesPage.getTotalPages());

        return ResponseEntity.ok(response);
    }

    /**
     * Lấy chi tiết tuyến xe khách theo ID
     */
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<PassengerRouteDTO>> getPassengerRouteById(@PathVariable Long id) {
        return passengerRouteService.getPassengerRouteById(id)
                .map(route -> ResponseEntity.ok(ApiResponse.success(route, "Lấy thông tin tuyến xe khách thành công")))
                .orElse(ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(ApiResponse.error(HttpStatus.NOT_FOUND.value(), "Không tìm thấy tuyến xe khách với ID: " + id)));
    }

    /**
     * Lấy danh sách tuyến xe theo ID bến xe khởi hành
     */
    @Operation(summary = "Lấy danh sách tuyến xe theo bến khởi hành",
               description = "Lấy tất cả tuyến xe khách từ một bến xe khởi hành cụ thể")
    @GetMapping("/departure-station/{stationId}")
    public ResponseEntity<ApiResponse<List<PassengerRouteDTO>>> getRoutesByDepartureStationId(
            @Parameter(description = "ID bến xe khởi hành") @PathVariable Long stationId,
            @Parameter(description = "Số trang", example = "0") @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "Kích thước trang", example = "10") @RequestParam(defaultValue = "10") int size,
            @Parameter(description = "Sắp xếp theo trường", example = "id") @RequestParam(defaultValue = "id") String sort,
            @Parameter(description = "Hướng sắp xếp (asc/desc)", example = "desc") @RequestParam(defaultValue = "desc") String sortDirection) {

        // Tạo Pageable với sort direction
        Sort.Direction direction = sortDirection.equalsIgnoreCase("desc") ? Sort.Direction.DESC : Sort.Direction.ASC;
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sort));

        Page<PassengerRouteDTO> routesPage = passengerRouteService.findRoutesByDepartureStationIdWithPagination(stationId, pageable);

        String message;
        if (routesPage.isEmpty()) {
            message = "Không tìm thấy tuyến xe nào từ bến xe khởi hành với ID: " + stationId;
        } else {
            message = "Tìm thấy " + routesPage.getTotalElements() + " tuyến xe từ bến xe khởi hành";
        }

        ApiResponse<List<PassengerRouteDTO>> response = ApiResponse.success(routesPage.getContent(), message);

        // Thêm thông tin phân trang vào meta
        response.getMeta().setPage(page);
        response.getMeta().setSize(size);
        response.getMeta().setTotalElements(routesPage.getTotalElements());
        response.getMeta().setTotalPages(routesPage.getTotalPages());

        return ResponseEntity.ok(response);
    }

    /**
     * Tìm kiếm tuyến xe theo điểm đi và điểm đến
     */
    @Operation(summary = "Tìm kiếm tuyến xe theo điểm đi và điểm đến",
               description = "API tìm kiếm tuyến xe khách dựa theo điểm đi và điểm đến")
    @GetMapping("/search")
    public ResponseEntity<ApiResponse<List<PassengerRouteDTO>>> searchRoutesByPoints(
            @Parameter(description = "Điểm đi (tên bến xe hoặc địa điểm)", required = false)
            @RequestParam(required = false) String departure,
            @Parameter(description = "Điểm đến (tên bến xe hoặc địa điểm)", required = false)
            @RequestParam(required = false) String arrival,
            @Parameter(description = "ID bến xe khởi hành", required = false)
            @RequestParam(required = false) Long departureStationId,
            @Parameter(description = "ID bến xe kết thúc", required = false)
            @RequestParam(required = false) Long arrivalStationId,
            @Parameter(description = "Tỉnh thành phố", required = false)
            @RequestParam(required = false) String province,
            @Parameter(description = "Số trang", example = "0")
            @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "Kích thước trang", example = "10")
            @RequestParam(defaultValue = "10") int size,
            @Parameter(description = "Sắp xếp theo trường", example = "id")
            @RequestParam(defaultValue = "id") String sort,
            @Parameter(description = "Hướng sắp xếp (asc/desc)", example = "desc")
            @RequestParam(defaultValue = "desc") String sortDirection) {

        // Tạo Pageable với sort direction
        Sort.Direction direction = sortDirection.equalsIgnoreCase("desc") ? Sort.Direction.DESC : Sort.Direction.ASC;
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sort));

        // Tạo bộ lọc cho tìm kiếm theo điểm đi và điểm đến
        Map<String, Object> filters = new HashMap<>();

        // Xử lý tìm kiếm theo tên điểm đi
        if (departure != null && !departure.trim().isEmpty()) {
            filters.put("departure", departure.trim());
        }

        // Xử lý tìm kiếm theo tên điểm đến
        if (arrival != null && !arrival.trim().isEmpty()) {
            filters.put("arrival", arrival.trim());
        }

        // Xử lý tìm kiếm theo ID bến đi
        if (departureStationId != null) {
            filters.put("departureStationId", departureStationId);
        }

        // Xử lý tìm kiếm theo ID bến đến
        if (arrivalStationId != null) {
            filters.put("arrivalStationId", arrivalStationId);
        }

        // Xử lý tìm kiếm theo tỉnh
        if (province != null && !province.trim().isEmpty()) {
            filters.put("province", province.trim());
        }

        // Gọi service để tìm kiếm
        Page<PassengerRouteDTO> routesPage = passengerRouteService.filterPassengerRoutes(filters, pageable);

        String message = "Tìm kiếm tuyến xe thành công";
        if (routesPage.isEmpty()) {
            message = "Không tìm thấy tuyến xe phù hợp với tiêu chí tìm kiếm";
        } else {
            message = "Tìm thấy " + routesPage.getTotalElements() + " tuyến xe phù hợp";
        }

        ApiResponse<List<PassengerRouteDTO>> response = ApiResponse.success(
                routesPage.getContent(), message);

        // Thêm thông tin phân trang vào meta
        response.getMeta().setPage(page);
        response.getMeta().setSize(size);
        response.getMeta().setTotalElements(routesPage.getTotalElements());
        response.getMeta().setTotalPages(routesPage.getTotalPages());

        return ResponseEntity.ok(response);
    }

    /**
     * Tạo mới tuyến xe khách
     */
    @PostMapping
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<PassengerRouteDTO>> savePassengerRoute(
            @RequestBody PassengerRouteDTO passengerRouteDTO) {

        // Khi tạo mới, ID phải null — nếu client gửi ID trả về BAD_REQUEST
        if (passengerRouteDTO.getId() != null) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(ApiResponse.error(HttpStatus.BAD_REQUEST.value(),
                            "ID phải để trống khi tạo mới tuyến xe khách"));
        }

        PassengerRouteDTO createdRoute = passengerRouteService.createPassengerRoute(passengerRouteDTO);
        return new ResponseEntity<>(ApiResponse.created(createdRoute,
                "Tạo tuyến xe khách thành công"), HttpStatus.CREATED);
    }

    /**
     * Cập nhật tuyến xe khách (tách riêng endpoint)
     */
    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<PassengerRouteDTO>> updatePassengerRoute(
            @PathVariable Long id,
            @RequestBody PassengerRouteDTO passengerRouteDTO) {
        return passengerRouteService.updatePassengerRoute(id, passengerRouteDTO)
                .map(route -> ResponseEntity.ok(ApiResponse.success(route, "Cập nhật tuyến xe khách thành công")))
                .orElse(ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(ApiResponse.error(HttpStatus.NOT_FOUND.value(), "Không tìm thấy tuyến xe khách với ID: " + id)));
    }

    /**
     * Xóa tuyến xe khách
     */
    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<Void>> deletePassengerRoute(@PathVariable Long id) {
        boolean deleted = passengerRouteService.deletePassengerRoute(id);
        if (deleted) {
            return ResponseEntity.ok(ApiResponse.success(null,
                    "Xóa tuyến xe khách thành công"));
        } else {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(ApiResponse.error(HttpStatus.NOT_FOUND.value(),
                            "Không tìm thấy tuyến xe khách với ID: " + id));
        }
    }

    // Các API quản lý lịch trình xuất phát

    /**
     * Lấy tất cả lịch trình xuất phát của một tuyến xe
     */
    @GetMapping("/{routeId}/schedules")
    public ResponseEntity<ApiResponse<List<DepartureScheduleDTO>>> getSchedulesByRouteId(
            @PathVariable Long routeId) {

        List<DepartureScheduleDTO> schedules = passengerRouteService.getSchedulesByRouteId(routeId);
        return ResponseEntity.ok(ApiResponse.success(schedules,
                "Lấy danh sách lịch trình xuất phát thành công"));
    }

    /**
     * Thêm lịch trình xuất phát vào tuyến xe
     */
    @PostMapping("/{routeId}/schedules")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<DepartureScheduleDTO>> addScheduleToRoute(
            @PathVariable Long routeId,
            @RequestBody DepartureScheduleDTO scheduleDTO) {

        DepartureScheduleDTO createdSchedule = passengerRouteService.addScheduleToRoute(routeId, scheduleDTO);
        if (createdSchedule != null) {
            return new ResponseEntity<>(ApiResponse.created(createdSchedule,
                    "Thêm lịch trình xuất phát thành công"), HttpStatus.CREATED);
        } else {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(ApiResponse.error(HttpStatus.NOT_FOUND.value(),
                            "Không tìm thấy tuyến xe khách với ID: " + routeId));
        }
    }

    /**
     * Xóa lịch trình xuất phát
     */
    @DeleteMapping("/schedules/{scheduleId}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<Void>> deleteSchedule(@PathVariable Long scheduleId) {
        boolean deleted = passengerRouteService.deleteSchedule(scheduleId);
        if (deleted) {
            return ResponseEntity.ok(ApiResponse.success(null,
                    "Xóa lịch trình xuất phát thành công"));
        } else {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(ApiResponse.error(HttpStatus.NOT_FOUND.value(),
                            "Không tìm thấy lịch trình xuất phát với ID: " + scheduleId));
        }
    }
}
