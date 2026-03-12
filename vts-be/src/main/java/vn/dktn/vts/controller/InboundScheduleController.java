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
import vn.dktn.vts.dto.bus.InboundScheduleDTO;
import vn.dktn.vts.service.InboundScheduleService;

import jakarta.validation.Valid;
import java.time.LocalTime;
import java.util.List;

@RestController
@RequestMapping("/api/inbound-schedules")
@RequiredArgsConstructor
@Tag(name = "Inbound Schedule Management", description = "API quản lý lịch trình chiều về xe buýt")
@CrossOrigin(origins = "*")
public class InboundScheduleController {

    private final InboundScheduleService inboundScheduleService;

    @Operation(summary = "Lấy lịch trình chiều về theo tuyến xe")
    @GetMapping("/route/{routeId}")
    public ResponseEntity<ApiResponse<List<InboundScheduleDTO>>> getSchedulesByRoute(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable Long routeId) {

        List<InboundScheduleDTO> schedules = inboundScheduleService.getSchedulesByRoute(routeId);
        return ResponseEntity.ok(ApiResponse.success(schedules,
            String.format("Lấy %d lịch trình chiều về thành công", schedules.size())));
    }

    @Operation(summary = "Lấy lịch trình chiều về theo mã tuyến")
    @GetMapping("/route-code/{routeCode}")
    public ResponseEntity<ApiResponse<List<InboundScheduleDTO>>> getSchedulesByRouteCode(
            @Parameter(description = "Mã tuyến xe (VD: Tuyến số 01)")
            @PathVariable String routeCode) {

        List<InboundScheduleDTO> schedules = inboundScheduleService.getSchedulesByRouteCode(routeCode);
        return ResponseEntity.ok(ApiResponse.success(schedules,
            String.format("Lấy %d lịch trình chiều về của tuyến %s thành công", schedules.size(), routeCode)));
    }

    @Operation(summary = "Lấy lịch trình chiều về trong khoảng thời gian")
    @GetMapping("/route/{routeId}/time-range")
    public ResponseEntity<ApiResponse<List<InboundScheduleDTO>>> getSchedulesByTimeRange(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable Long routeId,
            @Parameter(description = "Thời gian bắt đầu (HH:mm)")
            @RequestParam @DateTimeFormat(pattern = "HH:mm") LocalTime startTime,
            @Parameter(description = "Thời gian kết thúc (HH:mm)")
            @RequestParam @DateTimeFormat(pattern = "HH:mm") LocalTime endTime) {

        List<InboundScheduleDTO> schedules = inboundScheduleService.getSchedulesByTimeRange(routeId, startTime, endTime);
        return ResponseEntity.ok(ApiResponse.success(schedules,
            String.format("Lấy %d lịch trình chiều về từ %s đến %s thành công", schedules.size(), startTime, endTime)));
    }

    @Operation(summary = "Lấy lịch trình chiều về theo ngày trong tuần")
    @GetMapping("/route/{routeId}/day/{dayOfWeek}")
    public ResponseEntity<ApiResponse<List<InboundScheduleDTO>>> getSchedulesByDayOfWeek(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable Long routeId,
            @Parameter(description = "Ngày trong tuần (1=CN, 2=T2, ..., 7=T7)")
            @PathVariable String dayOfWeek) {

        List<InboundScheduleDTO> schedules = inboundScheduleService.getSchedulesByDayOfWeek(routeId, dayOfWeek);
        return ResponseEntity.ok(ApiResponse.success(schedules,
            String.format("Lấy %d lịch trình chiều về cho ngày %s thành công", schedules.size(), dayOfWeek)));
    }

    @Operation(summary = "Lấy thông tin lịch trình chiều về theo ID")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<InboundScheduleDTO>> getScheduleById(
            @Parameter(description = "ID của lịch trình")
            @PathVariable Long id) {

        return inboundScheduleService.getScheduleById(id)
            .map(schedule -> ResponseEntity.ok(ApiResponse.success(schedule, "Lấy thông tin lịch trình chiều về thành công")))
            .orElse(ResponseEntity.notFound().build());
    }

    @Operation(summary = "Tạo lịch trình chiều về mới")
    @PostMapping
    public ResponseEntity<ApiResponse<InboundScheduleDTO>> createSchedule(
            @Valid @RequestBody InboundScheduleDTO scheduleDTO) {

        try {
            InboundScheduleDTO createdSchedule = inboundScheduleService.createSchedule(scheduleDTO);
            return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success(createdSchedule, "Tạo lịch trình chiều về mới thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Tạo nhiều lịch trình chiều về cùng lúc")
    @PostMapping("/bulk")
    public ResponseEntity<ApiResponse<List<InboundScheduleDTO>>> createBulkSchedules(
            @Valid @RequestBody List<InboundScheduleDTO> scheduleDTOs) {

        try {
            List<InboundScheduleDTO> createdSchedules = inboundScheduleService.createBulkSchedules(scheduleDTOs);
            return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success(createdSchedules,
                    String.format("Tạo %d lịch trình chiều về mới thành công", createdSchedules.size())));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Cập nhật lịch trình chiều về")
    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<InboundScheduleDTO>> updateSchedule(
            @Parameter(description = "ID của lịch trình")
            @PathVariable Long id,
            @Valid @RequestBody InboundScheduleDTO scheduleDTO) {

        try {
            InboundScheduleDTO updatedSchedule = inboundScheduleService.updateSchedule(id, scheduleDTO);
            return ResponseEntity.ok(ApiResponse.success(updatedSchedule, "Cập nhật lịch trình chiều về thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Xóa lịch trình chiều về")
    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteSchedule(
            @Parameter(description = "ID của lịch trình")
            @PathVariable Long id) {

        try {
            inboundScheduleService.deleteSchedule(id);
            return ResponseEntity.ok(ApiResponse.success(null, "Xóa lịch trình chiều về thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Bật/tắt trạng thái lịch trình chiều về")
    @PatchMapping("/{id}/toggle-status")
    public ResponseEntity<ApiResponse<Void>> toggleScheduleStatus(
            @Parameter(description = "ID của lịch trình")
            @PathVariable Long id) {

        try {
            inboundScheduleService.toggleScheduleStatus(id);
            return ResponseEntity.ok(ApiResponse.success(null, "Thay đổi trạng thái lịch trình chiều về thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }

    @Operation(summary = "Xóa tất cả lịch trình chiều về của một tuyến")
    @DeleteMapping("/route/{routeId}/all")
    public ResponseEntity<ApiResponse<Void>> deleteAllSchedulesByRoute(
            @Parameter(description = "ID của tuyến xe")
            @PathVariable Long routeId) {

        try {
            inboundScheduleService.deleteAllSchedulesByRoute(routeId);
            return ResponseEntity.ok(ApiResponse.success(null, "Xóa tất cả lịch trình chiều về của tuyến xe thành công"));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest()
                .body(ApiResponse.error(400, e.getMessage()));
        }
    }
}
