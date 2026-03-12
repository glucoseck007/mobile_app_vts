package vn.dktn.vts.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.BusRoute;
import vn.dktn.vts.entity.RouteStop;

import java.util.List;
import java.util.Optional;

@Repository
public interface RouteStopRepository extends JpaRepository<RouteStop, Long> {

    // Lấy tất cả điểm dừng của một tuyến theo thứ tự
    List<RouteStop> findByBusRouteIdAndIsActiveTrueOrderByStopOrder(Long busRouteId);

    // Lấy điểm dừng theo tuyến và thứ tự
    RouteStop findByBusRouteIdAndStopOrder(Long busRouteId, Integer stopOrder);

    // Lấy các điểm dừng chính thức của một tuyến
    List<RouteStop> findByBusRouteIdAndIsOfficialStopTrueAndIsActiveTrueOrderByStopOrder(Long busRouteId);

    // Đếm số điểm dừng của một tuyến
    @Query("SELECT COUNT(rs) FROM RouteStop rs WHERE rs.busRoute.id = :busRouteId AND rs.isActive = true")
    Long countByBusRouteIdAndIsActive(@Param("busRouteId") Long busRouteId);

    // Tìm điểm dừng theo tên
    List<RouteStop> findByStopNameContainingIgnoreCaseAndIsActiveTrue(String stopName);

    // Lấy điểm dừng cuối cùng của tuyến
    @Query("SELECT rs FROM RouteStop rs WHERE rs.busRoute.id = :busRouteId AND rs.isActive = true ORDER BY rs.stopOrder DESC")
    // Tìm điểm dừng theo tuyến, tên và thứ tự
    Optional<RouteStop> findByBusRouteAndStopNameAndStopOrder(BusRoute busRoute, String stopName, Integer stopOrder);

    List<RouteStop> findLastStopByBusRouteId(@Param("busRouteId") Long busRouteId);

    // Xóa tất cả điểm dừng của một tuyến
    void deleteByBusRouteId(Long busRouteId);
}
