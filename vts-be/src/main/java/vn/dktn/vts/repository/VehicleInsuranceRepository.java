package vn.dktn.vts.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.VehicleInsurance;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Repository
public interface VehicleInsuranceRepository extends JpaRepository<VehicleInsurance, Long> {
    List<VehicleInsurance> findByVehicleId(Long vehicleId);

    Optional<VehicleInsurance> findByVehicleIdAndId(Long vehicleId, Long id);

    /**
     * Lấy bản bảo hiểm mới nhất của xe theo ngày phát hành
     */
    Optional<VehicleInsurance> findFirstByVehicleIdOrderByIssueDateDesc(Long vehicleId);

    /**
     * Xóa tất cả bản ghi bảo hiểm của xe theo vehicleId
     */
    void deleteByVehicleId(Long vehicleId);

    /**
     * [ADMIN] Lấy danh sách bảo hiểm của xe với phân trang
     */
    Page<VehicleInsurance> findByVehicleId(Long vehicleId, Pageable pageable);

    /**
     * [ADMIN] Lấy danh sách bảo hiểm của xe với phân trang và lọc theo khoảng ngày
     */
    Page<VehicleInsurance> findByVehicleIdAndIssueDateBetween(
            Long vehicleId, LocalDate startDate, LocalDate endDate, Pageable pageable);
}
