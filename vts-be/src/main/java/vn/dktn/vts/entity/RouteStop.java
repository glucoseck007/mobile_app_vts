package vn.dktn.vts.entity;

import jakarta.persistence.*;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "route_stops")
public class RouteStop {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // Tên điểm dừng/đoạn đường
    @Column(nullable = false, columnDefinition = "TEXT")
    private String stopName;

    // Thứ tự trong hành trình (1, 2, 3, ...)
    @Column(nullable = false)
    private Integer stopOrder;

    // Mô tả thêm về điểm dừng (nếu có)
    @Column(columnDefinition = "TEXT")
    private String description;

    // Liên kết với tuyến xe buýt
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "bus_route_id", nullable = false)
    private BusRoute busRoute;

    // Có phải điểm dừng chính thức không (true) hay chỉ là điểm đi qua (false)
    @Builder.Default
    private Boolean isOfficialStop = false;

    // Trạng thái hoạt động
    @Builder.Default
    private Boolean isActive = true;
}
