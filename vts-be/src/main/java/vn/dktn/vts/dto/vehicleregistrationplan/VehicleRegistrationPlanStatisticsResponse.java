package vn.dktn.vts.dto.vehicleregistrationplan;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import vn.dktn.vts.entity.MonthlyStatistic;

import java.util.List;
import java.util.Map;

/**
 * DTO cho thống kê kế hoạch đăng kiểm
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Schema(description = "Thống kê kế hoạch đăng kiểm")
public class VehicleRegistrationPlanStatisticsResponse {

    @Schema(description = "Tổng số kế hoạch", example = "150")
    private Long totalPlans;

    @Schema(description = "Số kế hoạch đang chờ duyệt (PENDING)", example = "25")
    private Long pendingPlans;

    @Schema(description = "Số kế hoạch đã chấp nhận (ACCEPTED)", example = "80")
    private Long acceptedPlans;

    @Schema(description = "Số kế hoạch đã từ chối (REJECTED)", example = "20")
    private Long rejectedPlans;

    @Schema(description = "Số kế hoạch đã hoàn thành (COMPLETED)", example = "25")
    private Long completedPlans;

    @Schema(description = "Số kế hoạch hôm nay", example = "5")
    private Long todayPlans;

    @Schema(description = "Số kế hoạch trong tuần này", example = "15")
    private Long thisWeekPlans;

    @Schema(description = "Số kế hoạch trong tháng này", example = "45")
    private Long thisMonthPlans;

    @Schema(description = "Thống kê theo trạng thái (status -> count)")
    private Map<String, Long> statusBreakdown;

    @Schema(description = "Thống kê theo tháng (month -> {completed, accepted, pending, rejected})")
    private List<MonthlyStatistic> monthlyBreakdown;

    @Schema(description = "Tỷ lệ chấp nhận (%)", example = "80.0")
    private Double acceptanceRate;

    @Schema(description = "Tỷ lệ từ chối (%)", example = "20.0")
    private Double rejectionRate;
}

