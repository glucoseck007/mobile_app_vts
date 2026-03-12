package vn.dktn.vts.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.PassengerRoute;

import java.util.List;

@Repository
public interface PassengerRouteRepository extends JpaRepository<PassengerRoute, Long>, JpaSpecificationExecutor<PassengerRoute> {

    /**
     * Tìm kiếm tuyến xe khách theo tên tuyến, bến đi, bến đến hoặc tỉnh
     * @param keyword từ khóa tìm kiếm
     * @return danh sách tuyến xe khách phù hợp
     */
    @Query("SELECT r FROM PassengerRoute r WHERE " +
           "LOWER(r.routeName) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(r.departureStation) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(r.arrivalStation) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(r.province) LIKE LOWER(CONCAT('%', :keyword, '%'))")
    List<PassengerRoute> search(@Param("keyword") String keyword);

    /**
     * Tìm kiếm tuyến xe khách theo từ khóa với phân trang
     * @param keyword từ khóa tìm kiếm
     * @param pageable phân trang
     * @return trang kết quả tuyến xe khách
     */
    @Query("SELECT r FROM PassengerRoute r WHERE " +
           "LOWER(r.routeName) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(r.departureStation) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(r.arrivalStation) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(r.province) LIKE LOWER(CONCAT('%', :keyword, '%'))")
    Page<PassengerRoute> searchWithPagination(@Param("keyword") String keyword, Pageable pageable);

    /**
     * Tìm tuyến xe khách theo bến đi và bến đến
     * @param departureStationId ID bến đi
     * @param arrivalStationId ID bến đến
     * @return danh sách tuyến xe khách phù hợp
     */
    @Query("SELECT r FROM PassengerRoute r WHERE " +
           "r.departureStationObj.id = :departureStationId AND " +
           "r.arrivalStationObj.id = :arrivalStationId")
    List<PassengerRoute> findRoutesByStations(@Param("departureStationId") Long departureStationId,
                                            @Param("arrivalStationId") Long arrivalStationId);

    /**
     * Tìm tuyến xe khách theo tỉnh
     * @param province tên tỉnh
     * @return danh sách tuyến xe khách trong tỉnh
     */
    List<PassengerRoute> findByProvinceContainingIgnoreCase(String province);

    /**
     * Tìm tuyến xe khách theo bến đi
     * @param departureStationId ID bến đi
     * @return danh sách tuyến xe khách từ bến đi
     */
    @Query("SELECT r FROM PassengerRoute r WHERE r.departureStationObj.id = :departureStationId")
    List<PassengerRoute> findByDepartureStationId(@Param("departureStationId") Long departureStationId);

    /**
     * Tìm tuyến xe khách theo bến đi với phân trang
     * @param departureStationId ID bến đi
     * @param pageable phân trang
     * @return trang kết quả tuyến xe khách từ bến đi
     */
    @Query("SELECT r FROM PassengerRoute r WHERE r.departureStationObj.id = :departureStationId")
    Page<PassengerRoute> findByDepartureStationId(@Param("departureStationId") Long departureStationId, Pageable pageable);

    /**
     * Tìm tuyến xe khách theo bến đến
     * @param arrivalStationId ID bến đến
     * @return danh sách tuyến xe khách đến bến
     */
    @Query("SELECT r FROM PassengerRoute r WHERE r.arrivalStationObj.id = :arrivalStationId")
    List<PassengerRoute> findByArrivalStationId(@Param("arrivalStationId") Long arrivalStationId);

    /**
     * Tìm tuyến xe khách theo khoảng cách
     * @param minDistance khoảng cách tối thiểu
     * @param maxDistance khoảng cách tối đa
     * @return danh sách tuyến xe khách trong khoảng cách
     */
    @Query("SELECT r FROM PassengerRoute r WHERE r.distance BETWEEN :minDistance AND :maxDistance")
    List<PassengerRoute> findByDistanceBetween(@Param("minDistance") Integer minDistance,
                                             @Param("maxDistance") Integer maxDistance);

    /**
     * Đếm số tuyến xe khách theo tỉnh
     * @param province tên tỉnh
     * @return số lượng tuyến xe trong tỉnh
     */
    long countByProvinceContainingIgnoreCase(String province);
}
