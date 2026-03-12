package vn.dktn.vts.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.PassengerBusStation;

import java.util.List;

@Repository
public interface PassengerBusStationRepository extends JpaRepository<PassengerBusStation, Long> {

    /**
     * Tìm kiếm bến xe khách theo tên, địa chỉ hoặc đơn vị quản lý
     * @param keyword từ khóa tìm kiếm
     * @return danh sách bến xe khách phù hợp
     */
    @Query("SELECT p FROM PassengerBusStation p WHERE " +
           "LOWER(p.name) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(p.address) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(p.operator) LIKE LOWER(CONCAT('%', :keyword, '%'))")
    List<PassengerBusStation> search(@Param("keyword") String keyword);

    /**
     * Tìm kiếm bến xe khách theo tên, địa chỉ hoặc đơn vị quản lý với phân trang
     * @param keyword từ khóa tìm kiếm
     * @param pageable thông tin phân trang
     * @return trang kết quả bến xe khách phù hợp
     */
    @Query("SELECT p FROM PassengerBusStation p WHERE " +
           "LOWER(p.name) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(p.address) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(p.operator) LIKE LOWER(CONCAT('%', :keyword, '%'))")
    Page<PassengerBusStation> searchWithPagination(@Param("keyword") String keyword, Pageable pageable);

    /**
     * Tìm kiếm bến xe khách theo loại bến
     * @param stationType loại bến xe
     * @return danh sách bến xe khách thuộc loại đã chọn
     */
    List<PassengerBusStation> findByStationType(String stationType);

    /**
     * Tìm kiếm bến xe khách theo loại bến với phân trang
     * @param stationType loại bến xe
     * @param pageable thông tin phân trang
     * @return trang kết quả bến xe khách thuộc loại đã chọn
     */
    Page<PassengerBusStation> findByStationType(String stationType, Pageable pageable);
}
