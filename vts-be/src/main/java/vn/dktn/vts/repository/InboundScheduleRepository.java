package vn.dktn.vts.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.InboundSchedule;

import java.time.LocalTime;
import java.util.List;

@Repository
public interface InboundScheduleRepository extends JpaRepository<InboundSchedule, Long> {

    // Tìm lịch trình chiều về theo tuyến xe
    List<InboundSchedule> findByBusRouteIdAndIsActiveTrue(Long busRouteId);

    // Tìm lịch trình chiều về theo mã tuyến
    @Query("SELECT is FROM InboundSchedule is JOIN is.busRoute br WHERE br.routeCode = :routeCode AND is.isActive = true")
    List<InboundSchedule> findByRouteCodeAndIsActiveTrue(@Param("routeCode") String routeCode);

    // Tìm lịch trình chiều về theo khoảng thời gian
    @Query("SELECT is FROM InboundSchedule is WHERE is.busRoute.id = :busRouteId AND is.departureTime BETWEEN :startTime AND :endTime AND is.isActive = true")
    List<InboundSchedule> findByBusRouteIdAndTimeRange(
        @Param("busRouteId") Long busRouteId,
        @Param("startTime") LocalTime startTime,
        @Param("endTime") LocalTime endTime
    );

    // Tìm lịch trình chiều về theo ngày trong tuần
    @Query("SELECT is FROM InboundSchedule is WHERE is.busRoute.id = :busRouteId AND is.applicableDays LIKE %:dayOfWeek% AND is.isActive = true")
    List<InboundSchedule> findByBusRouteIdAndDayOfWeek(
        @Param("busRouteId") Long busRouteId,
        @Param("dayOfWeek") String dayOfWeek
    );

    // Xóa tất cả lịch trình chiều về của một tuyến
    void deleteByBusRouteId(Long busRouteId);

    // Đếm số lịch trình chiều về của một tuyến
    long countByBusRouteIdAndIsActiveTrue(Long busRouteId);
}
