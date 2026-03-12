package vn.dktn.vts.dto.passengerbusstation;

import lombok.*;

import java.time.LocalTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Getter
@Setter
public class DepartureScheduleDTO {
    private Long id;
    private LocalTime departureTime; // Giờ xuất phát
    private String note; // Ghi chú (nếu có)
    private Long passengerRouteId; // ID của tuyến xe
}
