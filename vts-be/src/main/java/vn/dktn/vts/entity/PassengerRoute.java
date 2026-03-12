package vn.dktn.vts.entity;

import jakarta.persistence.*;
import lombok.*;
import java.util.ArrayList;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "passenger_routes")
public class PassengerRoute {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true)
    private String routeCode; // Mã tuyến

    @Column(nullable = false)
    private String routeName; // Tên tuyến

    @Column(nullable = false)
    private String departureStation; // Bến đi

    @Column(nullable = false)
    private String arrivalStation; // Bến đến

    @Column(nullable = false)
    private String province; // Tỉnh

    @Column(length = 20)
    private String plateNumber; // Biển số xe

    @Column(length = 15)
    private String phoneNumber; // Số điện thoại liên hệ

    @Column(columnDefinition = "TEXT")
    private String departureSchedule; // Giờ chạy xe (dạng văn bản - giữ lại cho tương thích ngược)

    private Integer distance; // Chiều dài tuyến (km)

    @Column(columnDefinition = "TEXT")
    private String routeDetails; // Hành trình chạy

    // Mối quan hệ với PassengerBusStation - bến đi
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "departure_station_id")
    private PassengerBusStation departureStationObj;

    // Mối quan hệ với PassengerBusStation - bến đến
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "arrival_station_id")
    private PassengerBusStation arrivalStationObj;

    // Mối quan hệ một-nhiều với lịch trình xuất phát
    @OneToMany(mappedBy = "passengerRoute", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<DepartureSchedule> schedules = new ArrayList<>();

    // Phương thức tiện ích để thêm lịch trình xuất phát
    public void addSchedule(DepartureSchedule schedule) {
        schedules.add(schedule);
        schedule.setPassengerRoute(this);
    }

    // Phương thức tiện ích để xóa lịch trình xuất phát
    public void removeSchedule(DepartureSchedule schedule) {
        schedules.remove(schedule);
        schedule.setPassengerRoute(null);
    }
}

