package vn.dktn.vts.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.DepartureSchedule;

import java.time.LocalTime;
import java.util.List;

@Repository
public interface DepartureScheduleRepository extends JpaRepository<DepartureSchedule, Long> {

    /**
     * Tìm kiếm lịch trình theo ID tuyến xe
     */
    List<DepartureSchedule> findByPassengerRouteId(Long passengerRouteId);

    /**
     * Tìm kiếm lịch trình theo ID tuyến xe với phân trang
     */
    Page<DepartureSchedule> findByPassengerRouteId(Long passengerRouteId, Pageable pageable);

    /**
     * Tìm kiếm lịch trình theo khoảng thời gian
     */
    @Query("SELECT ds FROM DepartureSchedule ds WHERE ds.departureTime BETWEEN :startTime AND :endTime")
    List<DepartureSchedule> findByDepartureTimeBetween(@Param("startTime") LocalTime startTime,
                                                       @Param("endTime") LocalTime endTime);

    /**
     * Tìm kiếm lịch trình theo khoảng thời gian với phân trang
     */
    @Query("SELECT ds FROM DepartureSchedule ds WHERE ds.departureTime BETWEEN :startTime AND :endTime")
    Page<DepartureSchedule> findByDepartureTimeBetween(@Param("startTime") LocalTime startTime,
                                                       @Param("endTime") LocalTime endTime,
                                                       Pageable pageable);

    /**
     * Tìm kiếm lịch trình theo ID tuyến và khoảng thời gian
     */
    @Query("SELECT ds FROM DepartureSchedule ds WHERE ds.passengerRoute.id = :routeId AND ds.departureTime BETWEEN :startTime AND :endTime")
    List<DepartureSchedule> findByRouteIdAndTimeRange(@Param("routeId") Long routeId,
                                                      @Param("startTime") LocalTime startTime,
                                                      @Param("endTime") LocalTime endTime);

    /**
     * Xóa tất cả lịch trình theo ID tuyến xe
     */
    void deleteByPassengerRouteId(Long passengerRouteId);
}
