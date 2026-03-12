package vn.dktn.vts.dto.passengerbusstation;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PassengerBusStationDTO {
    private Long id;
    private String name;
    private String stationType;  // Loại bến: 1, 3, 4, 5, 6, <6
    private String operator;     // Đơn vị khai thác/Quản lý
    private String address;
    private Integer totalRoutes; // Tổng số tuyến
}
