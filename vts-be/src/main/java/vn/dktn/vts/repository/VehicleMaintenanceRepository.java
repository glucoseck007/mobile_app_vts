package vn.dktn.vts.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.VehicleMaintenance;

import java.util.List;
import java.util.Optional;

@Repository
public interface VehicleMaintenanceRepository extends JpaRepository<VehicleMaintenance, Long> {
    List<VehicleMaintenance> findByVehicleId(Long vehicleId);

    List<VehicleMaintenance> findByVehicleIdOrderByIdDesc(Long vehicleId);

    Optional<VehicleMaintenance> findByVehicleIdAndId(Long vehicleId, Long id);

    /**
     * Xóa tất cả bản ghi bảo dưỡng của xe theo vehicleId
     */
    void deleteByVehicleId(Long vehicleId);

    /**
     * [ADMIN] Lấy danh sách bảo dưỡng của xe với phân trang
     */
    Page<VehicleMaintenance> findByVehicleId(Long vehicleId, Pageable pageable);

    /**
     * [ADMIN] Lấy danh sách bảo dưỡng của xe với phân trang và lọc theo loại dịch
     * vụ
     */
    Page<VehicleMaintenance> findByVehicleIdAndServiceTypeContainingIgnoreCase(
            Long vehicleId, String serviceType, Pageable pageable);
}
