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
import vn.dktn.vts.dto.passengerbusstation.PassengerBusStationDTO;
import vn.dktn.vts.service.PassengerBusStationService;

import java.util.List;

@Tag(name = "Passenger Bus Station", description = "Quản lý bến xe khách")
@RestController
@RequestMapping("/api/passenger-bus-stations")
@RequiredArgsConstructor
public class PassengerBusStationController {

    private final PassengerBusStationService passengerBusStationService;

    /**
     * API lấy tất cả bến xe khách hoặc tìm kiếm theo từ khóa
     * Hỗ trợ phân trang và lọc theo loại bến
     */
    @Operation(summary = "Lấy danh sách bến xe khách", description = "Lấy tất cả bến xe khách hoặc tìm kiếm theo từ khóa với hỗ trợ phân trang và lọc theo loại bến")
    @GetMapping
    public ResponseEntity<ApiResponse<List<PassengerBusStationDTO>>> getAllOrSearchPassengerBusStations(
            @Parameter(description = "Từ khóa tìm kiếm") @RequestParam(required = false) String keyword,
            @Parameter(description = "Loại bến xe khách") @RequestParam(required = false) String stationType,
            @Parameter(description = "Số trang", example = "0") @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "Kích thước trang", example = "10") @RequestParam(defaultValue = "10") int size,
            @Parameter(description = "Sắp xếp theo trường", example = "id") @RequestParam(defaultValue = "id") String sort) {

        Pageable pageable = PageRequest.of(page, size, Sort.by(sort).ascending());
        Page<PassengerBusStationDTO> stationsPage;
        String message;

        // Xác định loại truy vấn dựa trên tham số đầu vào
        if (keyword != null && !keyword.trim().isEmpty()) {
            // Tìm kiếm theo keyword (tên, địa chỉ, đơn vị quản lý)
            stationsPage = passengerBusStationService.searchPassengerBusStationsWithPagination(keyword, pageable);
            message = "Tìm kiếm bến xe khách thành công";
        } else if (stationType != null && !stationType.trim().isEmpty()) {
            // Lọc theo loại bến
            stationsPage = passengerBusStationService.getPassengerBusStationsByTypeWithPagination(stationType, pageable);
            message = "Lấy danh sách bến xe khách theo loại thành công";
        } else {
            // Lấy tất cả
            stationsPage = passengerBusStationService.getAllPassengerBusStationsWithPagination(pageable);
            message = "Lấy danh sách bến xe khách thành công";
        }

        ApiResponse<List<PassengerBusStationDTO>> response = ApiResponse.success(
                stationsPage.getContent(), message);

        // Thêm thông tin phân trang vào meta
        response.getMeta().setPage(page);
        response.getMeta().setSize(size);
        response.getMeta().setTotalElements(stationsPage.getTotalElements());
        response.getMeta().setTotalPages(stationsPage.getTotalPages());

        return ResponseEntity.ok(response);
    }

    /**
     * API tìm kiếm bến xe khách theo từ khóa (endpoint riêng biệt)
     */
    @Operation(summary = "Tìm kiếm bến xe khách", description = "Tìm kiếm bến xe khách theo từ khóa với hỗ trợ phân trang")
    @GetMapping("/search")
    public ResponseEntity<ApiResponse<List<PassengerBusStationDTO>>> searchPassengerBusStations(
            @Parameter(description = "Từ khóa tìm kiếm") @RequestParam String keyword,
            @Parameter(description = "Số trang", example = "0") @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "Kích thước trang", example = "10") @RequestParam(defaultValue = "10") int size,
            @Parameter(description = "Sắp xếp theo trường", example = "id") @RequestParam(defaultValue = "id") String sort) {

        Pageable pageable = PageRequest.of(page, size, Sort.by(sort).descending());
        Page<PassengerBusStationDTO> stationsPage = passengerBusStationService.searchPassengerBusStationsWithPagination(keyword, pageable);

        ApiResponse<List<PassengerBusStationDTO>> response = ApiResponse.success(
                stationsPage.getContent(), "Tìm kiếm bến xe khách thành công");

        // Thêm thông tin phân trang vào meta
        response.getMeta().setPage(page);
        response.getMeta().setSize(size);
        response.getMeta().setTotalElements(stationsPage.getTotalElements());
        response.getMeta().setTotalPages(stationsPage.getTotalPages());

        return ResponseEntity.ok(response);
    }

    /**
     * API lấy chi tiết một bến xe khách theo ID
     */
    @Operation(summary = "Lấy thông tin bến xe khách theo ID", description = "Lấy chi tiết một bến xe khách dựa trên ID")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<PassengerBusStationDTO>> getPassengerBusStationById(@PathVariable Long id) {
        return passengerBusStationService.getPassengerBusStationById(id)
                .map(station -> ResponseEntity.ok(ApiResponse.success(station, "Lấy thông tin bến xe khách thành công")))
                .orElse(ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(ApiResponse.error(HttpStatus.NOT_FOUND.value(), "Không tìm thấy bến xe khách với ID: " + id)));
    }

    /**
     * API tạo mới bến xe khách
     */
    @Operation(summary = "Tạo mới bến xe khách", description = "Thêm một bến xe khách mới vào hệ thống")
    @PostMapping
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<PassengerBusStationDTO>> createPassengerBusStation(
            @RequestBody PassengerBusStationDTO passengerBusStationDTO) {
        PassengerBusStationDTO createdStation = passengerBusStationService.createPassengerBusStation(passengerBusStationDTO);
        return new ResponseEntity<>(ApiResponse.created(createdStation, "Tạo bến xe khách thành công"), HttpStatus.CREATED);
    }

    /**
     * API cập nhật thông tin bến xe khách
     */
    @Operation(summary = "Cập nhật thông tin bến xe khách", description = "Cập nhật thông tin bến xe khách theo ID")
    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<PassengerBusStationDTO>> updatePassengerBusStation(
            @PathVariable Long id,
            @RequestBody PassengerBusStationDTO passengerBusStationDTO) {
        return passengerBusStationService.updatePassengerBusStation(id, passengerBusStationDTO)
                .map(station -> ResponseEntity.ok(ApiResponse.success(station, "Cập nhật bến xe khách thành công")))
                .orElse(ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(ApiResponse.error(HttpStatus.NOT_FOUND.value(), "Không tìm thấy bến xe khách với ID: " + id)));
    }

    /**
     * API xóa bến xe khách
     */
    @Operation(summary = "Xóa bến xe khách", description = "Xóa một bến xe khách khỏi hệ thống")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<Void>> deletePassengerBusStation(@PathVariable Long id) {
        boolean deleted = passengerBusStationService.deletePassengerBusStation(id);
        if (deleted) {
            return ResponseEntity.ok(ApiResponse.success(null, "Xóa bến xe khách thành công"));
        } else {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(ApiResponse.error(HttpStatus.NOT_FOUND.value(), "Không tìm thấy bến xe khách với ID: " + id));
        }
    }
}
