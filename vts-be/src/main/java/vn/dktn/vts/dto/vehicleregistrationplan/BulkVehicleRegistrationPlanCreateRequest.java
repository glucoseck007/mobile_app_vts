package vn.dktn.vts.dto.vehicleregistrationplan;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "Request tạo kế hoạch đăng kiểm cho nhiều phương tiện cùng lúc")
public class BulkVehicleRegistrationPlanCreateRequest {

    @NotEmpty(message = "Danh sách ID phương tiện không được để trống")
    @Schema(description = "Danh sách ID các xe cần tạo kế hoạch đăng kiểm",
            example = "[1, 2, 3, 4, 5]",
            requiredMode = Schema.RequiredMode.REQUIRED)
    private List<Long> vehicleIds;

    @NotNull(message = "Ngày dự kiến đăng kiểm không được để trống")
    @Schema(description = "Ngày dự kiến đăng kiểm chung cho tất cả xe",
            example = "2026-02-15",
            requiredMode = Schema.RequiredMode.REQUIRED)
    private LocalDate plannedDate;

    @NotNull(message = "ID trung tâm đăng kiểm không được để trống")
    @Schema(description = "ID của trung tâm đăng kiểm",
            example = "1",
            requiredMode = Schema.RequiredMode.REQUIRED)
    private Long centerId;

    @Schema(description = "Ghi chú chung cho tất cả kế hoạch (tùy chọn)",
            example = "Đăng kiểm định kỳ cho đội xe công ty")
    private String note;
}

