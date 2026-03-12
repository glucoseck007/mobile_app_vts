package vn.dktn.vts.entity;

import jakarta.persistence.*;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "passenger_bus_stations")
public class PassengerBusStation {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private String stationType;  // Loại bến: 1, 3, 4, 5, 6, <6 hoặc có thể lưu dưới dạng số nếu cần

    @Column(nullable = false)
    private String operator;  // Đơn vị khai thác/Quản lý

    @Column(columnDefinition = "TEXT", nullable = false)
    private String address;

    private Integer totalRoutes;  // Tổng số tuyến
}
