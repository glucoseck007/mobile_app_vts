package vn.dktn.vts.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.BusRoute;

import java.util.List;
import java.util.Optional;

@Repository
public interface BusRouteRepository extends JpaRepository<BusRoute, Long> {

    Optional<BusRoute> findByRouteCode(String routeCode);

    List<BusRoute> findByIsActiveTrue();

    List<BusRoute> findByRouteNameContainingIgnoreCase(String routeName);

    @Query("SELECT br FROM BusRoute br WHERE " +
           "LOWER(br.routeName) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(br.routeCode) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(br.startPoint) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(br.endPoint) LIKE LOWER(CONCAT('%', :keyword, '%'))")
    List<BusRoute> searchByKeyword(@Param("keyword") String keyword);

    @Query("SELECT DISTINCT br FROM BusRoute br " +
           "LEFT JOIN br.outboundSchedules os " +
           "LEFT JOIN br.inboundSchedules is " +
           "WHERE (:keyword IS NULL OR " +
           "      LOWER(br.routeName) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "      LOWER(br.routeCode) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "      LOWER(br.startPoint) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "      LOWER(br.endPoint) LIKE LOWER(CONCAT('%', :keyword, '%'))) " +
           "AND (:routeName IS NULL OR LOWER(br.routeName) LIKE LOWER(CONCAT('%', :routeName, '%'))) " +
           "AND (:startPoint IS NULL OR LOWER(br.startPoint) LIKE LOWER(CONCAT('%', :startPoint, '%'))) " +
           "AND (:endPoint IS NULL OR LOWER(br.endPoint) LIKE LOWER(CONCAT('%', :endPoint, '%'))) " +
           "AND (:departureTime IS NULL OR os.departureTime = :departureTime OR is.departureTime = :departureTime) " +
           "AND (:activeOnly = false OR br.isActive = true)")
    List<BusRoute> advancedSearch(@Param("keyword") String keyword,
                                  @Param("routeName") String routeName,
                                  @Param("startPoint") String startPoint,
                                  @Param("endPoint") String endPoint,
                                  @Param("departureTime") java.time.LocalTime departureTime,
                                  @Param("activeOnly") Boolean activeOnly);

    @Query("SELECT br FROM BusRoute br WHERE br.isActive = :isActive")
    List<BusRoute> findByActiveStatus(@Param("isActive") Boolean isActive);

    // Thống kê số lượng tuyến xe buýt theo trạng thái
    long countByIsActive(Boolean isActive);

    @Query("SELECT COUNT(br) FROM BusRoute br WHERE br.isActive = true")
    Long countActiveRoutes();

    @Query("SELECT SUM(br.dailyTrips) FROM BusRoute br WHERE br.isActive = true")
    Long getTotalDailyTrips();
}
