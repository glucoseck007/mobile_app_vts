package vn.dktn.vts.dto.vehicleregistrationplan;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "Response cho việc tạo kế hoạch đăng kiểm hàng loạt")
public class BulkVehicleRegistrationPlanCreateResponse {

    @Schema(description = "Danh sách kế hoạch được tạo thành công")
    private List<VehicleRegistrationPlanResponse> successPlans;

    @Schema(description = "Danh sách xe tạo kế hoạch thất bại với lý do")
    private List<FailedVehicle> failedVehicles;

    @Schema(description = "Tổng số xe được xử lý")
    private Integer totalProcessed;

    @Schema(description = "Số xe tạo kế hoạch thành công")
    private Integer successCount;

    @Schema(description = "Số xe tạo kế hoạch thất bại")
    private Integer failedCount;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    @Schema(description = "Thông tin xe tạo kế hoạch thất bại")
    public static class FailedVehicle {
        @Schema(description = "ID của xe", example = "1")
        private Long vehicleId;

        @Schema(description = "Biển số xe (nếu có)", example = "30A-12345")
        private String plateNumber;

        @Schema(description = "Lý do thất bại", example = "Xe không thuộc quyền sở hữu")
        private String reason;

        @Schema(description = "Mã lỗi", example = "VEHICLE_NOT_FOUND")
        private String errorCode;
    }
}

