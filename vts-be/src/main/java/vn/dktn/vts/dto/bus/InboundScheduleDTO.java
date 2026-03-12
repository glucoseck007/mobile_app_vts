package vn.dktn.vts.dto.bus;

import lombok.*;

import java.time.LocalTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class InboundScheduleDTO {
    private Long id;

    // ID của tuyến xe
    private Long busRouteId;

    // Thông tin tuyến xe (nếu cần)
    private String routeCode;
    private String routeName;

    // Số thứ tự chuyến
    private Integer tripNumber;

    // Giờ xuất phát từ điểm cuối về điểm đầu
    private LocalTime departureTime;

    // Giờ đến điểm đầu
    private LocalTime arrivalTime;

    // Ngày trong tuần áp dụng
    private String applicableDays;

    // Trạng thái hoạt động
    private Boolean isActive;

    // Ghi chú
    private String note;

    // Formatted times for display
    private String departureTimeFormatted;
    private String arrivalTimeFormatted;

    // Điểm xuất phát và điểm đến (để hiển thị)
    private String startPoint; // Điểm cuối trong chiều về
    private String endPoint;   // Điểm đầu trong chiều về
}
