package vn.dktn.vts.entity;

import jakarta.persistence.*;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "bus_locations", indexes = {
    @Index(name = "idx_location_name", columnList = "locationName"),
    @Index(name = "idx_route_code", columnList = "routeCode")
})
public class BusLocation {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // Tên địa điểm/điểm dừng (ví dụ: "Trạm Y tế Tân Long", "Khách sạn Mimosa", etc.)
    @Column(nullable = false, columnDefinition = "TEXT")
    private String locationName;

    // Mã tuyến xe (01, 02, etc.)
    @Column(nullable = false)
    private String routeCode;

    // Liên kết với tuyến xe buýt qua routeCode
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "routeCode", referencedColumnName = "routeCode", insertable = false, updatable = false)
    private BusRoute busRoute;

}
