package vn.dktn.vts.dto.vehicleregistrationplan;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotEmpty;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "Request hủy kế hoạch đăng kiểm hàng loạt")
public class BulkVehicleRegistrationPlanCancelRequest {

    @NotEmpty(message = "Danh sách ID kế hoạch không được để trống")
    @Schema(description = "Danh sách ID các kế hoạch cần hủy",
            example = "[1, 2, 3, 4, 5]",
            requiredMode = Schema.RequiredMode.REQUIRED)
    private List<Long> planIds;

    @Schema(description = "Lý do hủy (tùy chọn)",
            example = "Thay đổi kế hoạch bảo dưỡng")
    private String cancelReason;
}

