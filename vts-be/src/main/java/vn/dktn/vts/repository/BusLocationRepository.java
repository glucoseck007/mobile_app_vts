package vn.dktn.vts.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.BusLocation;
import vn.dktn.vts.entity.BusRoute;

import java.util.List;
import java.util.Optional;

@Repository
public interface BusLocationRepository extends JpaRepository<BusLocation, Long> {

    // Tìm tuyến xe theo tên địa điểm - chức năng chính
    @Query("SELECT DISTINCT br FROM BusRoute br " +
           "JOIN BusLocation bl ON br.routeCode = bl.routeCode " +
           "WHERE LOWER(bl.locationName) LIKE LOWER(CONCAT('%', :locationName, '%')) " +
           "ORDER BY br.routeCode")
    List<BusRoute> findBusRoutesByLocationName(@Param("locationName") String locationName);

    // Tìm tất cả địa điểm theo routeCode

    // Tìm địa điểm theo routeCode và tên
    Optional<BusLocation> findByRouteCodeAndLocationName(String routeCode, String locationName);
    List<BusLocation> findByRouteCode(String routeCode);
}
