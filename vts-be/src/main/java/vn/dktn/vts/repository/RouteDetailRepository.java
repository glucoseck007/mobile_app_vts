package vn.dktn.vts.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.RouteDetail;

import java.util.List;

@Repository
public interface RouteDetailRepository extends JpaRepository<RouteDetail, Long> {

    // Tìm tất cả chi tiết hành trình theo passenger route id, sắp xếp theo thứ tự
    @Query("SELECT rd FROM RouteDetail rd WHERE rd.passengerRoute.id = :passengerRouteId ORDER BY rd.sequenceOrder ASC")
    List<RouteDetail> findByPassengerRouteIdOrderBySequenceOrder(@Param("passengerRouteId") Long passengerRouteId);

    // Tìm chi tiết hành trình theo passenger route id và sequence order
    RouteDetail findByPassengerRouteIdAndSequenceOrder(Long passengerRouteId, Integer sequenceOrder);

    // Xóa tất cả chi tiết hành trình theo passenger route id
    void deleteByPassengerRouteId(Long passengerRouteId);

    // Đếm số lượng chi tiết hành trình theo passenger route id
    long countByPassengerRouteId(Long passengerRouteId);
}
