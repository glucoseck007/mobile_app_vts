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
@Table(name = "bus_routes")
public class BusRoute {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // Số hiệu tuyến (Tuyến số 01, 02, etc.)
    @Column(unique = true, nullable = false)
    private String routeCode;

    // Tên tuyến (Tân Long- Phổ Yên, etc.)
    @Column(nullable = false)
    private String routeName;

    // Điểm đầu
    @Column(nullable = false, columnDefinition = "TEXT")
    private String startPoint;

    // Điểm cuối
    @Column(nullable = false, columnDefinition = "TEXT")
    private String endPoint;

    // Cự ly (km)
    private Double distance;

    // Tần suất (lượt/ngày)
    private Integer dailyTrips;

    // Tần suất (phút/lượt) - format như "10-25p"
    private String tripInterval;

    // Hành trình chạy xe (chi tiết đường đi)
    @Column(columnDefinition = "TEXT")
    private String journeyDescription;

    // Thời gian hoạt động (VD: 5h20 đến 20h30)
    private String operatingHours;

    // Thời gian thực hiện một hành trình (phút)
    private Integer tripDurationMinutes;

    // Trạng thái hoạt động
    @Builder.Default
    private Boolean isActive = true;

    // Chi tiết tuyến đường
    @Column(columnDefinition = "TEXT")
    private String routeDetails;

    // Danh sách lịch trình chiều đi (từ điểm đầu đến điểm cuối)
    @OneToMany(mappedBy = "busRoute", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
    @Builder.Default
    private List<OutboundSchedule> outboundSchedules = new ArrayList<>();

    // Danh sách lịch trình chiều về (từ điểm cuối về điểm đầu)
    @OneToMany(mappedBy = "busRoute", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
    @Builder.Default
    private List<InboundSchedule> inboundSchedules = new ArrayList<>();

    // Danh sách điểm dừng trên tuyến
    @OneToMany(mappedBy = "busRoute", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
    @Builder.Default
    private List<RouteStop> routeStops = new ArrayList<>();

    // Danh sách các địa điểm trên tuyến (để hỗ trợ tìm kiếm)
    @OneToMany(mappedBy = "busRoute", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
    @Builder.Default
    private List<BusLocation> busLocations = new ArrayList<>();

    // Phương thức tiện ích cho lịch trình chiều đi
    public void addOutboundSchedule(OutboundSchedule schedule) {
        outboundSchedules.add(schedule);
        schedule.setBusRoute(this);
    }

    public void removeOutboundSchedule(OutboundSchedule schedule) {
        outboundSchedules.remove(schedule);
        schedule.setBusRoute(null);
    }

    // Phương thức tiện ích cho lịch trình chiều về
    public void addInboundSchedule(InboundSchedule schedule) {
        inboundSchedules.add(schedule);
        schedule.setBusRoute(this);
    }

    public void removeInboundSchedule(InboundSchedule schedule) {
        inboundSchedules.remove(schedule);
        schedule.setBusRoute(null);
    }

    // Phương thức tiện ích cho route stops
    public void addRouteStop(RouteStop routeStop) {
        routeStops.add(routeStop);
        routeStop.setBusRoute(this);
    }

    public void removeRouteStop(RouteStop routeStop) {
        routeStops.remove(routeStop);
        routeStop.setBusRoute(null);
    }

    // Phương thức tiện ích cho bus locations
    public void addBusLocation(BusLocation busLocation) {
        busLocations.add(busLocation);
        busLocation.setBusRoute(this);
    }

    public void removeBusLocation(BusLocation busLocation) {
        busLocations.remove(busLocation);
        busLocation.setBusRoute(null);
    }

    // Lấy route stop theo thứ tự
    public RouteStop getRouteStopByOrder(Integer order) {
        return routeStops.stream()
                .filter(stop -> stop.getStopOrder().equals(order))
                .findFirst()
                .orElse(null);
    }

    // Lấy tổng số điểm dừng
    public int getTotalStops() {
        return routeStops.size();
    }
}
