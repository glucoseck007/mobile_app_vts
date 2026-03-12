package vn.dktn.vts.dto.passengerbusstation;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class RouteDetailDTO {
    private Long id;
    private Integer sequenceOrder; // Thứ tự trong hành trình
    private String locationName; // Tên điểm trên hành trình
    private String description; // Mô tả chi tiết (nếu cần)
    private Long passengerRouteId; // ID của passenger route (chỉ dùng khi cần)
}
