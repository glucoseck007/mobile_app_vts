package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.bus.BusLocationDTO;
import vn.dktn.vts.dto.bus.RouteSuggestionDTO;
import vn.dktn.vts.service.BusLocationService;

import java.util.List;

@Slf4j
@RestController
@RequestMapping("/api/bus-locations")
@RequiredArgsConstructor
@Tag(name = "Bus Location Search", description = "API tìm kiếm và đề xuất tuyến xe buýt theo địa điểm")
@CrossOrigin(origins = "*")
public class BusLocationController {

    private final BusLocationService busLocationService;

    @Operation(summary = "Đề xuất tuyến xe dựa trên địa điểm",
               description = "API chính để đề xuất tuyến xe khi người dùng nhập địa điểm như 'Trạm Y tế Tân Long'")
    @GetMapping("/suggest-routes")
    public ResponseEntity<ApiResponse<List<RouteSuggestionDTO>>> suggestRoutesByLocation(
            @Parameter(description = "Tên địa điểm cần tìm tuyến xe", example = "Trạm Y tế Tân Long")
            @RequestParam String location) {

        List<RouteSuggestionDTO> suggestions = busLocationService.suggestRoutesByLocation(location);

        String message = suggestions.isEmpty()
            ? "Không tìm thấy tuyến xe nào đi qua địa điểm: " + location
            : String.format("Tìm thấy %d tuyến xe đi qua địa điểm: %s", suggestions.size(), location);

        return ResponseEntity.ok(ApiResponse.success(suggestions, message));
    }

    @Operation(summary = "Tải xuống template import điểm dừng",
               description = "API để tải xuống file Excel mẫu cho việc import hàng loạt điểm dừng")
    @GetMapping(value = "/import/template", produces = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
    public ResponseEntity<byte[]> downloadImportTemplate() {
        log.info("REST request to download bus location import template");

        byte[] template = busLocationService.generateImportTemplate();

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"));
        headers.setContentDispositionFormData("attachment", "mau_import_diem_dung.xlsx");
        headers.setContentLength(template.length);

        return new ResponseEntity<>(template, headers, HttpStatus.OK);
    }

    @Operation(summary = "Import hàng loạt địa điểm cho một tuyến xe")
    @PostMapping("/import/{routeCode}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<String>> importLocationsForRoute(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable String routeCode,
            @RequestBody List<String> locationNames) {

        try {
            busLocationService.importLocationsForRoute(routeCode, locationNames);

            String message = String.format("Import thành công %d địa điểm cho tuyến xe", locationNames.size());
            return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("OK", message));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Lấy tất cả điểm dừng xe buýt",
               description = "API lấy danh sách tất cả các điểm dừng của xe buýt trong hệ thống")
    @GetMapping
    public ResponseEntity<ApiResponse<List<BusLocationDTO>>> getAllBusLocations() {
        List<BusLocationDTO> locations = busLocationService.getAllLocations();

        String message = locations.isEmpty()
            ? "Không có điểm dừng nào trong hệ thống"
            : String.format("Lấy thành công %d điểm dừng", locations.size());

        return ResponseEntity.ok(ApiResponse.success(locations, message));
    }

    @Operation(summary = "Lấy điểm dừng theo mã tuyến xe",
               description = "API lấy danh sách các điểm dừng của một tuyến xe cụ thể")
    @GetMapping("/route/{routeCode}")
    public ResponseEntity<ApiResponse<List<BusLocationDTO>>> getLocationsByRouteCode(
            @Parameter(description = "Mã tuyến xe", example = "01")
            @PathVariable String routeCode) {

        List<BusLocationDTO> locations = busLocationService.getLocationsByRouteCode(routeCode);

        String message = locations.isEmpty()
            ? "Không tìm thấy điểm dừng nào cho tuyến xe: " + routeCode
            : String.format("Tìm thấy %d điểm dừng cho tuyến xe %s", locations.size(), routeCode);

        return ResponseEntity.ok(ApiResponse.success(locations, message));
    }

    @Operation(summary = "Lấy thông tin điểm dừng xe buýt theo ID",
               description = "API lấy thông tin chi tiết của một điểm dừng xe buýt")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<BusLocationDTO>> getBusLocationById(
            @Parameter(description = "ID của điểm dừng xe buýt")
            @PathVariable String id) {

        BusLocationDTO location = busLocationService.getLocationById(id);

        return location != null
            ? ResponseEntity.ok(ApiResponse.success(location, "Lấy thông tin điểm dừng thành công"))
            : ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(ApiResponse.error(404, "Không tìm thấy điểm dừng xe buýt với ID: " + id));
    }

    @Operation(summary = "Thêm mới một điểm dừng xe buýt",
               description = "API để thêm mới một điểm dừng xe buýt vào hệ thống")
    @PostMapping
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<BusLocationDTO>> createBusLocation(
            @Parameter(description = "Thông tin điểm dừng xe buýt")
            @Valid @RequestBody BusLocationDTO busLocationDTO) {

        BusLocationDTO createdLocation = busLocationService.createLocation(busLocationDTO);

        return ResponseEntity.status(HttpStatus.CREATED)
            .body(ApiResponse.success(createdLocation, "Thêm mới điểm dừng xe buýt thành công"));
    }

    @Operation(summary = "Cập nhật thông tin một điểm dừng xe buýt",
               description = "API để cập nhật thông tin của một điểm dừng xe buýt đã có")
    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<BusLocationDTO>> updateBusLocation(
            @Parameter(description = "ID của điểm dừng xe buýt")
            @PathVariable String id,
            @Parameter(description = "Thông tin cập nhật cho điểm dừng xe buýt")
            @Valid @RequestBody BusLocationDTO busLocationDTO) {

        BusLocationDTO updatedLocation = busLocationService.updateLocation(id, busLocationDTO);

        return updatedLocation != null
            ? ResponseEntity.ok(ApiResponse.success(updatedLocation, "Cập nhật điểm dừng xe buýt thành công"))
            : ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(ApiResponse.error(404, "Không tìm thấy điểm dừng xe buýt với ID: " + id));
    }

    @Operation(summary = "Xóa một điểm dừng xe buýt",
               description = "API để xóa một điểm dừng xe buýt khỏi hệ thống")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<ApiResponse<String>> deleteBusLocation(
            @Parameter(description = "ID của điểm dừng xe buýt")
            @PathVariable String id) {

        boolean isDeleted = busLocationService.deleteLocation(id);

        return isDeleted
            ? ResponseEntity.ok(ApiResponse.success("OK", "Xóa điểm dừng xe buýt thành công"))
            : ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(ApiResponse.error(404, "Không tìm thấy điểm dừng xe buýt với ID: " + id));
    }

    @Operation(summary = "Tìm kiếm điểm dừng xe buýt theo từ khóa",
               description = "API tìm kiếm điểm dừng xe buýt theo tên hoặc từ khóa")
    @GetMapping("/search")
    public ResponseEntity<ApiResponse<List<BusLocationDTO>>> searchBusLocations(
            @Parameter(description = "Từ khóa tìm kiếm", example = "Bến xe")
            @RequestParam String keyword) {

        List<BusLocationDTO> locations = busLocationService.searchLocationsByKeyword(keyword);

        String message = locations.isEmpty()
            ? "Không tìm thấy điểm dừng nào với từ khóa: " + keyword
            : String.format("Tìm thấy %d điểm dừng với từ khóa: %s", locations.size(), keyword);

        return ResponseEntity.ok(ApiResponse.success(locations, message));
    }

    @Operation(summary = "Xuất danh sách điểm dừng xe buýt",
               description = "API xuất danh sách tất cả điểm dừng xe buýt ra file Excel")
    @GetMapping(value = "/export", produces = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    @SecurityRequirement(name = "Bearer Authentication")
    public ResponseEntity<byte[]> exportBusLocations() {
        log.info("REST request to export all bus locations");

        byte[] exportData = busLocationService.exportLocations();

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"));
        headers.setContentDispositionFormData("attachment", "danh_sach_diem_dung.xlsx");
        headers.setContentLength(exportData.length);

        return new ResponseEntity<>(exportData, headers, HttpStatus.OK);
    }
}
