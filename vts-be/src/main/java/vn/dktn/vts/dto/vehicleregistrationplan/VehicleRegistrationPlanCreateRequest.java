package vn.dktn.vts.dto.vehicleregistrationplan;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "Request tạo kế hoạch đăng kiểm xe")
public class VehicleRegistrationPlanCreateRequest {

    @NotNull(message = "ID phương tiện không được để trống")
    @Schema(description = "ID của xe cần đăng kiểm", example = "1", requiredMode = Schema.RequiredMode.REQUIRED)
    private Long vehicleId;

    @NotNull(message = "Ngày dự kiến đăng kiểm không được để trống")
    @Schema(description = "Ngày dự kiến đăng kiểm", example = "2026-02-15", requiredMode = Schema.RequiredMode.REQUIRED)
    private LocalDate plannedDate;

    @NotNull(message = "ID trung tâm đăng kiểm không được để trống")
    @Schema(description = "ID của trung tâm đăng kiểm", example = "1", requiredMode = Schema.RequiredMode.REQUIRED)
    private Long centerId;
}
