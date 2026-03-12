package vn.dktn.vts.dto.passengerbusstation;

import lombok.*;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Getter
@Setter
@Builder
public class PassengerRouteDTO {
    private Long id;
    private String routeCode; // Mã tuyến
    private String routeName; // Tên tuyến
    private String departureStation; // Bến đi
    private String arrivalStation; // Bến đến
    private String province; // Tỉnh
    private String plateNumber; // Biển số xe
    private String phoneNumber; // Số điện thoại liên hệ
    private String departureSchedule; // Giờ chạy xe (dạng văn bản - giữ lại cho tương thích ngược)
    private Integer distance; // Chiều dài tuyến (km)
    private String routeDetails; // Hành trình chạy

    // Thông tin về bến đi và bến đến
    private Long departureStationId;
    private Long arrivalStationId;
    private PassengerBusStationDTO departureStationObj;
    private PassengerBusStationDTO arrivalStationObj;

}
