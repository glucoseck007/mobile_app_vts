package vn.dktn.vts.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "departure_schedules")
public class DepartureSchedule {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private LocalTime departureTime; // Giờ xuất phát

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "passenger_route_id", nullable = false)
    private PassengerRoute passengerRoute; // Tuyến xe liên kết

    @Column
    private String note; // Ghi chú (nếu có)
}
