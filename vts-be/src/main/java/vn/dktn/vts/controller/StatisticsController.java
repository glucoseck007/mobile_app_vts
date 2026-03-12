package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.statistics.SystemStatisticsDTO;
import vn.dktn.vts.service.StatisticsService;

@Slf4j
@Tag(name = "Statistics", description = "Thống kê hệ thống")
@RestController
@RequestMapping("/api/admin/statistics")
@RequiredArgsConstructor
@SecurityRequirement(name = "Bearer Authentication")
@PreAuthorize("hasRole('ADMIN')")
public class StatisticsController {

    private final StatisticsService statisticsService;

    @Operation(summary = "Lấy thống kê tổng quan hệ thống",
               description = "Trả về tổng số lượng của các đối tượng trong hệ thống quản lý vận tải số")
    @GetMapping("/overview")
    public ResponseEntity<ApiResponse<SystemStatisticsDTO>> getSystemStatistics() {
        log.info("Fetching system statistics overview");

        try {
            SystemStatisticsDTO statistics = statisticsService.getSystemStatistics();
            return ResponseEntity.ok(ApiResponse.success(statistics, "Lấy thống kê hệ thống thành công"));
        } catch (Exception e) {
            log.error("Error fetching system statistics: {}", e.getMessage(), e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                .body(ApiResponse.error(500, "Lỗi khi lấy thống kê hệ thống: " + e.getMessage()));
        }
    }
}
