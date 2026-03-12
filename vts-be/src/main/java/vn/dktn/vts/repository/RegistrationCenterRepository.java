package vn.dktn.vts.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.RegistrationCenter;

import java.util.List;

@Repository
public interface RegistrationCenterRepository extends JpaRepository<RegistrationCenter, Long> {

    /**
     * Tìm kiếm trung tâm đăng kiểm theo từ khóa trong địa chỉ và tỉnh thành
     * @param keyword từ khóa tìm kiếm
     * @param pageable thông tin phân trang
     * @return trang kết quả trung tâm đăng kiểm phù hợp
     */
    @Query("SELECT rc FROM RegistrationCenter rc WHERE " +
           "LOWER(rc.address) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(rc.province) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(rc.name) LIKE LOWER(CONCAT('%', :keyword, '%'))")
    Page<RegistrationCenter> searchByKeyword(@Param("keyword") String keyword, Pageable pageable);

    /**
     * Lấy tất cả trung tâm đăng kiểm để filter trong service
     * @return danh sách tất cả trung tâm đăng kiểm
     */
    @Query("SELECT rc FROM RegistrationCenter rc")
    List<RegistrationCenter> findAllCenters();

    /**
     * Tìm kiếm trung tâm đăng kiểm theo tỉnh thành
     * @param province tỉnh thành cần tìm
     * @param pageable thông tin phân trang
     * @return trang kết quả trung tâm đăng kiểm phù hợp
     */
    @Query("SELECT rc FROM RegistrationCenter rc WHERE " +
           "LOWER(rc.province) LIKE LOWER(CONCAT('%', :province, '%'))")
    Page<RegistrationCenter> searchByProvince(@Param("province") String province, Pageable pageable);

    /**
     * Lấy danh sách tất cả các tỉnh thành từ trung tâm đăng kiểm
     * @return danh sách tỉnh thành không trùng lặp, được sắp xếp theo thứ tự ABC
     */
    @Query("SELECT DISTINCT rc.province FROM RegistrationCenter rc ORDER BY rc.province ASC")
    List<String> findDistinctProvinces();

    /**
     * Lấy danh sách trung tâm đăng kiểm thuộc tỉnh Thái Nguyên và Bắc Kạn
     * @return danh sách trung tâm đăng kiểm của 2 tỉnh
     */
    @Query("SELECT rc FROM RegistrationCenter rc WHERE " +
           "LOWER(rc.province) IN ('thái nguyên', 'bắc kạn') " +
           "ORDER BY rc.province ASC, rc.name ASC")
    List<RegistrationCenter> findByThaiNguyenAndBacKan();
}
