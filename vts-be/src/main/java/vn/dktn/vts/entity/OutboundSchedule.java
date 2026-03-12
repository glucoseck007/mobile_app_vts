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
@Table(name = "outbound_schedules")
public class OutboundSchedule {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "bus_route_id", nullable = false)
    private BusRoute busRoute;

    // Số thứ tự chuyến (TT trong bảng lịch)
    @Column(nullable = false)
    private Integer tripNumber;

    // Giờ xuất phát từ điểm đầu
    @Column(nullable = false)
    private LocalTime departureTime;

    // Giờ đến điểm cuối
    @Column(nullable = false)
    private LocalTime arrivalTime;

    // Ngày trong tuần áp dụng (bit mask: 1234567 = Chủ Nhật đến Thứ Bảy)
    @Builder.Default
    private String applicableDays = "1234567";

    // Trạng thái hoạt động
    @Builder.Default
    private Boolean isActive = true;

    // Ghi chú (nếu có)
    private String note;
}
