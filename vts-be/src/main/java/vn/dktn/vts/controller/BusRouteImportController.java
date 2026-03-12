package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.dto.busroute.BusRouteImportResponse;
import vn.dktn.vts.service.BusRouteImportService;

@Tag(name = "Bus Route Import", description = """
        API quản lý import các điểm của tuyến bus từ file Excel.
        
        **Chức năng:**
        - Import điểm dừng và địa điểm tham khảo từ file Excel
        - Tải xuống template Excel mẫu
        - Hỗ trợ 3 loại điểm: STOP (điểm dừng chính), LOCATION (địa điểm tham khảo), PASS (điểm đi qua)
        
        **Yêu cầu phân quyền:** ADMIN hoặc MODERATOR
        """)
@Slf4j
@RestController
@RequestMapping("/api/bus-routes/import")
@RequiredArgsConstructor
@SecurityRequirement(name = "Bearer Authentication")
public class BusRouteImportController {

    private final BusRouteImportService busRouteImportService;

    @Operation(summary = "Import các điểm của tuyến bus", description = """
            **Yêu cầu xác thực**: Bearer JWT Token (ROLE_ADMIN hoặc ROLE_MODERATOR)
            
            Import danh sách điểm dừng và địa điểm tham khảo cho các tuyến bus từ file Excel.
            
            **Format Excel:**
            - Cột 1: Mã tuyến xe (VD: 01, 02, 03...)
            - Cột 2: Tên điểm dừng/địa điểm (VD: "Bến xe Tân Long", "Khách sạn Mimosa")
            - Cột 3: Thứ tự (1, 2, 3... - dành cho điểm dừng)
            - Cột 4: Loại điểm (STOP/LOCATION/PASS)
            - Cột 5: Mô tả (không bắt buộc)
            
            **Loại điểm:**
            - **STOP**: Điểm dừng chính thức của tuyến
            - **LOCATION**: Địa điểm tham khảo để tìm kiếm tuyến
            - **PASS**: Điểm đi qua, không phải điểm dừng chính thức
            
            **Lưu ý:**
            - Tuyến xe phải tồn tại trước khi import điểm
            - Hệ thống sẽ tự động cập nhật nếu điểm đã tồn tại
            - File Excel phải có đúng định dạng, sử dụng template được cung cấp
            """)
    @ApiResponses(value = {
            @ApiResponse(responseCode = "200", description = "Import hoàn tất (kiểm tra response để biết số lượng thành công/thất bại)"),
            @ApiResponse(responseCode = "400", description = "File không hợp lệ hoặc định dạng Excel sai"),
            @ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
            @ApiResponse(responseCode = "403", description = "Không có quyền - Chỉ ADMIN hoặc MODERATOR được phép")
    })
    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<vn.dktn.vts.dto.ApiResponse<BusRouteImportResponse>> importBusRouteStops(
            @Parameter(description = "File Excel (.xlsx) chứa dữ liệu điểm tuyến bus", required = true)
            @RequestParam("file") MultipartFile file) {

        log.info("REST request to import bus route stops from Excel file: {}", file.getOriginalFilename());

        BusRouteImportResponse response = busRouteImportService.importBusRouteStops(file);

        String message;
        if (response.getFailureCount() == 0) {
            message = String.format("Import hoàn tất thành công cho tất cả %d điểm", response.getSuccessCount());
        } else if (response.getSuccessCount() == 0) {
            message = String.format("Không thể import tất cả %d điểm", response.getFailureCount());
        } else {
            message = String.format("Import hoàn tất: %d thành công, %d thất bại trong tổng số %d điểm",
                    response.getSuccessCount(), response.getFailureCount(), response.getTotalRows());
        }

        return ResponseEntity.ok(vn.dktn.vts.dto.ApiResponse.success(response, message));
    }

    @Operation(summary = "Tải xuống template import tuyến bus", description = """
            **Yêu cầu xác thực**: Bearer JWT Token (ROLE_ADMIN hoặc ROLE_MODERATOR)
            
            Tải xuống file Excel template mẫu để import các điểm của tuyến bus.
            
            **Template bao gồm:**
            - Header các cột với tên tiếng Việt
            - Dữ liệu mẫu minh họa
            - Hướng dẫn chi tiết cách điền dữ liệu
            - Giải thích các loại điểm (STOP, LOCATION, PASS)
            
            **Sử dụng:**
            1. Tải xuống template này
            2. Điền dữ liệu theo hướng dẫn
            3. Upload lại qua API import
            """)
    @ApiResponses(value = {
            @ApiResponse(responseCode = "200", description = "Tải template thành công"),
            @ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
            @ApiResponse(responseCode = "403", description = "Không có quyền - Chỉ ADMIN hoặc MODERATOR được phép"),
            @ApiResponse(responseCode = "500", description = "Lỗi tạo file template")
    })
    @GetMapping(value = "/template", produces = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<byte[]> downloadTemplate() {
        log.info("REST request to download bus route import template");

        byte[] template = busRouteImportService.generateBusRouteImportTemplate();

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"));
        headers.setContentDispositionFormData("attachment", "mau_import_diem_tuyen_bus.xlsx");
        headers.setContentLength(template.length);

        return new ResponseEntity<>(template, headers, HttpStatus.OK);
    }
}
