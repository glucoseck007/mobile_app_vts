package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.bus.OutboundScheduleDTO;
import vn.dktn.vts.service.OutboundScheduleService;

import jakarta.validation.Valid;
import java.time.LocalTime;
import java.util.List;

@RestController
@RequestMapping("/api/outbound-schedules")
@RequiredArgsConstructor
@Tag(name = "Outbound Schedule Management", description = "API quản lý lịch trình chiều đi xe buýt")
@CrossOrigin(origins = "*")
public class OutboundScheduleController {

    private final OutboundScheduleService outboundScheduleService;

    @Operation(summary = "Lấy lịch trình chiều đi theo tuyến xe")
    @GetMapping("/route/{routeId}")
    public ResponseEntity<ApiResponse<List<OutboundScheduleDTO>>> getSchedulesByRoute(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable Long routeId) {

        List<OutboundScheduleDTO> schedules = outboundScheduleService.getSchedulesByRoute(routeId);
        return ResponseEntity.ok(ApiResponse.success(schedules,
            String.format("Lấy %d lịch trình chiều đi thành công", schedules.size())));
    }

    @Operation(summary = "Lấy lịch trình chiều đi theo mã tuyến")
    @GetMapping("/route-code/{routeCode}")
    public ResponseEntity<ApiResponse<List<OutboundScheduleDTO>>> getSchedulesByRouteCode(
            @Parameter(description = "Mã tuyến xe (VD: Tuyến số 01)")
            @PathVariable String routeCode) {

        List<OutboundScheduleDTO> schedules = outboundScheduleService.getSchedulesByRouteCode(routeCode);
        return ResponseEntity.ok(ApiResponse.success(schedules,
            String.format("Lấy %d lịch trình chiều đi của tuyến %s thành công", schedules.size(), routeCode)));
    }

    @Operation(summary = "Lấy lịch trình chiều đi trong khoảng thời gian")
    @GetMapping("/route/{routeId}/time-range")
    public ResponseEntity<ApiResponse<List<OutboundScheduleDTO>>> getSchedulesByTimeRange(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable Long routeId,
            @Parameter(description = "Thời gian bắt đầu (HH:mm)")
            @RequestParam @DateTimeFormat(pattern = "HH:mm") LocalTime startTime,
            @Parameter(description = "Thời gian kết thúc (HH:mm)")
            @RequestParam @DateTimeFormat(pattern = "HH:mm") LocalTime endTime) {

        List<OutboundScheduleDTO> schedules = outboundScheduleService.getSchedulesByTimeRange(routeId, startTime, endTime);
        return ResponseEntity.ok(ApiResponse.success(schedules,
            String.format("Lấy %d lịch trình chiều đi từ %s đến %s thành công", schedules.size(), startTime, endTime)));
    }

    @Operation(summary = "Lấy lịch trình chiều đi theo ngày trong tuần")
    @GetMapping("/route/{routeId}/day/{dayOfWeek}")
    public ResponseEntity<ApiResponse<List<OutboundScheduleDTO>>> getSchedulesByDayOfWeek(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable Long routeId,
            @Parameter(description = "Ngày trong tuần (1=CN, 2=T2, ..., 7=T7)")
            @PathVariable String dayOfWeek) {

        List<OutboundScheduleDTO> schedules = outboundScheduleService.getSchedulesByDayOfWeek(routeId, dayOfWeek);
        return ResponseEntity.ok(ApiResponse.success(schedules,
            String.format("Lấy %d lịch trình chiều đi cho ngày %s thành công", schedules.size(), dayOfWeek)));
    }

    @Operation(summary = "Lấy thông tin lịch trình chiều đi theo ID")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<OutboundScheduleDTO>> getScheduleById(
            @Parameter(description = "ID của lịch trình")
            @PathVariable Long id) {

        return outboundScheduleService.getScheduleById(id)
            .map(schedule -> ResponseEntity.ok(ApiResponse.success(schedule, "Lấy thông tin lịch trình chiều đi thành công")))
            .orElse(ResponseEntity.notFound().build());
    }

    @Operation(summary = "Tạo lịch trình chiều đi mới")
    @PostMapping
    public ResponseEntity<ApiResponse<OutboundScheduleDTO>> createSchedule(
            @Valid @RequestBody OutboundScheduleDTO scheduleDTO) {

        try {
            OutboundScheduleDTO createdSchedule = outboundScheduleService.createSchedule(scheduleDTO);
            return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success(createdSchedule, "Tạo lịch trình chiều đi mới thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Tạo nhiều lịch trình chiều đi cùng lúc")
    @PostMapping("/bulk")
    public ResponseEntity<ApiResponse<List<OutboundScheduleDTO>>> createBulkSchedules(
            @Valid @RequestBody List<OutboundScheduleDTO> scheduleDTOs) {

        try {
            List<OutboundScheduleDTO> createdSchedules = outboundScheduleService.createBulkSchedules(scheduleDTOs);
            return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success(createdSchedules,
                    String.format("Tạo %d lịch trình chiều đi mới thành công", createdSchedules.size())));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Cập nhật lịch trình chiều đi")
    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<OutboundScheduleDTO>> updateSchedule(
            @Parameter(description = "ID của lịch trình")
            @PathVariable Long id,
            @Valid @RequestBody OutboundScheduleDTO scheduleDTO) {

        try {
            OutboundScheduleDTO updatedSchedule = outboundScheduleService.updateSchedule(id, scheduleDTO);
            return ResponseEntity.ok(ApiResponse.success(updatedSchedule, "Cập nhật lịch trình chiều đi thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Xóa lịch trình chiều đi")
    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteSchedule(
            @Parameter(description = "ID của lịch trình")
            @PathVariable Long id) {

        try {
            outboundScheduleService.deleteSchedule(id);
            return ResponseEntity.ok(ApiResponse.success(null, "Xóa lịch trình chiều đi thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Bật/tắt trạng thái lịch trình chiều đi")
    @PatchMapping("/{id}/toggle-status")
    public ResponseEntity<ApiResponse<Void>> toggleScheduleStatus(
            @Parameter(description = "ID của lịch trình")
            @PathVariable Long id) {

        try {
            outboundScheduleService.toggleScheduleStatus(id);
            return ResponseEntity.ok(ApiResponse.success(null, "Thay đổi trạng thái lịch trình chiều đi thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Xóa tất cả lịch trình chiều đi của một tuyến")
    @DeleteMapping("/route/{routeId}/all")
    public ResponseEntity<ApiResponse<Void>> deleteAllSchedulesByRoute(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable Long routeId) {

        try {
            outboundScheduleService.deleteAllSchedulesByRoute(routeId);
            return ResponseEntity.ok(ApiResponse.success(null, "Xóa tất cả lịch trình chiều đi của tuyến xe thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }
}
