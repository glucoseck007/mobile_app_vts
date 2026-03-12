package vn.dktn.vts.dto.bus;

import lombok.*;

import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BusRouteDTO {
    private Long id;

    // Số hiệu tuyến
    private String routeCode;

    // Tên tuyến
    private String routeName;

    // Điểm đầu
    private String startPoint;

    // Điểm cuối
    private String endPoint;

    // Cự ly (km)
    private Double distance;

    // Tần suất (lượt/ngày)
    private Integer dailyTrips;

    // Tần suất (phút/lượt)
    private String tripInterval;

    // Danh sách các điểm dừng trong hành trình
//    private List<RouteStopDTO> routeStops;

    // Thời gian hoạt động
    private String operatingHours;

    // Thời gian một hành trình (phút)
    private Integer tripDurationMinutes;

    // Trạng thái
    private Boolean isActive;

    // Chi tiết tuyến đường
    private String routeDetails;

    // Danh sách lịch trình chiều đi (từ điểm đầu đến điểm cuối)
//    private List<OutboundScheduleDTO> outboundSchedules;

    // Danh sách lịch trình chiều về (từ điểm cuối về điểm đầu)
//    private List<InboundScheduleDTO> inboundSchedules;

    // Statistics
    private Integer totalScheduleEntries;
    private Integer activeScheduleEntries;
}
