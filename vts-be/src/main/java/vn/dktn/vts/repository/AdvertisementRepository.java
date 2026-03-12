package vn.dktn.vts.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.Advertisement;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface AdvertisementRepository extends JpaRepository<Advertisement, Long> {

    /**
     * Tìm quảng cáo theo vị trí
     */
    List<Advertisement> findByPosition(String position);

    /**
     * Tìm quảng cáo đang hoạt động trong khoảng thời gian hiện tại
     */
    @Query("SELECT a FROM Advertisement a WHERE a.startDate <= :currentDate AND a.endDate >= :currentDate")
    List<Advertisement> findActiveAdvertisements(LocalDate currentDate);

    /**
     * Tìm quảng cáo đang hoạt động theo vị trí
     */
    @Query("SELECT a FROM Advertisement a WHERE a.position = :position AND a.startDate <= :currentDate AND a.endDate >= :currentDate")
    List<Advertisement> findActiveAdvertisementsByPosition(String position, LocalDate currentDate);

    /**
     * Tìm quảng cáo theo tiêu đề (tìm kiếm tương đối)
     */
    List<Advertisement> findByTitleContainingIgnoreCase(String title);

    /**
     * Tìm quảng cáo trong khoảng thời gian
     */
    @Query("SELECT a FROM Advertisement a WHERE a.startDate >= :startDate AND a.endDate <= :endDate")
    List<Advertisement> findByDateRange(LocalDate startDate, LocalDate endDate);
}
