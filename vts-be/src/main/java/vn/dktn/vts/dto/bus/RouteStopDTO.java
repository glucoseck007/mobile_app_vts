package vn.dktn.vts.dto.bus;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class RouteStopDTO {
    private Long id;

    // Tên điểm dừng/đoạn đường
    private String stopName;

    // Thứ tự trong hành trình
    private Integer stopOrder;

    // Mô tả thêm về điểm dừng
    private String description;

    // ID của tuyến xe buýt
    private Long busRouteId;

    // Có phải điểm dừng chính thức không
    private Boolean isOfficialStop;

    // Trạng thái hoạt động
    private Boolean isActive;
}
