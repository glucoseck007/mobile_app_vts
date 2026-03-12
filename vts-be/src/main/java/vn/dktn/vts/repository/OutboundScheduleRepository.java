package vn.dktn.vts.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.OutboundSchedule;

import java.time.LocalTime;
import java.util.List;

@Repository
public interface OutboundScheduleRepository extends JpaRepository<OutboundSchedule, Long> {

    // Tìm lịch trình chiều đi theo tuyến xe
    List<OutboundSchedule> findByBusRouteIdAndIsActiveTrue(Long busRouteId);

    // Tìm lịch trình chiều đi theo mã tuyến
    @Query("SELECT os FROM OutboundSchedule os JOIN os.busRoute br WHERE br.routeCode = :routeCode AND os.isActive = true")
    List<OutboundSchedule> findByRouteCodeAndIsActiveTrue(@Param("routeCode") String routeCode);

    // Tìm lịch trình chiều đi theo khoảng thời gian
    @Query("SELECT os FROM OutboundSchedule os WHERE os.busRoute.id = :busRouteId AND os.departureTime BETWEEN :startTime AND :endTime AND os.isActive = true")
    List<OutboundSchedule> findByBusRouteIdAndTimeRange(
        @Param("busRouteId") Long busRouteId,
        @Param("startTime") LocalTime startTime,
        @Param("endTime") LocalTime endTime
    );

    // Tìm lịch trình chiều đi theo ngày trong tuần
    @Query("SELECT os FROM OutboundSchedule os WHERE os.busRoute.id = :busRouteId AND os.applicableDays LIKE %:dayOfWeek% AND os.isActive = true")
    List<OutboundSchedule> findByBusRouteIdAndDayOfWeek(
        @Param("busRouteId") Long busRouteId,
        @Param("dayOfWeek") String dayOfWeek
    );

    // Xóa tất cả lịch trình chiều đi của một tuyến
    void deleteByBusRouteId(Long busRouteId);

    // Đếm số lịch trình chiều đi của một tuyến
    long countByBusRouteIdAndIsActiveTrue(Long busRouteId);
}
