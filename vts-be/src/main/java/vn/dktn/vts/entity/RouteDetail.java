package vn.dktn.vts.entity;

import jakarta.persistence.*;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "route_details")
public class RouteDetail {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Integer sequenceOrder; // Thứ tự trong hành trình

    @Column(nullable = false, length = 500)
    private String locationName; // Tên điểm trên hành trình (VD: BX trung tâm TP Thái Nguyên, QL3, Cầu Thanh Trì)

    @Column(length = 1000)
    private String description; // Mô tả chi tiết (nếu cần)

    // Mối quan hệ nhiều-một với PassengerRoute
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "passenger_route_id", nullable = false)
    private PassengerRoute passengerRoute;
}
