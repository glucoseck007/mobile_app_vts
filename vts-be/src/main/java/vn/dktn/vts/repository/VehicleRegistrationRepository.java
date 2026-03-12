package vn.dktn.vts.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.RegistrationCenter;
import vn.dktn.vts.entity.VehicleRegistration;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Repository
public interface VehicleRegistrationRepository extends JpaRepository<VehicleRegistration, Long> {
        List<VehicleRegistration> findByVehicleId(Long vehicleId);

        Optional<VehicleRegistration> findByVehicleIdAndId(Long vehicleId, Long id);

        /**
         * Lấy bản đăng kiểm mới nhất của xe theo ngày đăng kiểm
         */
        Optional<VehicleRegistration> findFirstByVehicleIdOrderByRegistrationDateDesc(Long vehicleId);

        /**
         * Xóa tất cả bản ghi đăng kiểm của xe theo vehicleId
         */
        void deleteByVehicleId(Long vehicleId);

        /**
         * [ADMIN] Lấy danh sách đăng kiểm của xe với phân trang
         */
        Page<VehicleRegistration> findByVehicleId(Long vehicleId, Pageable pageable);

        /**
         * [ADMIN] Lấy danh sách đăng kiểm của xe với phân trang và lọc theo khoảng ngày
         */
        Page<VehicleRegistration> findByVehicleIdAndRegistrationDateBetween(
                        Long vehicleId, LocalDate startDate, LocalDate endDate, Pageable pageable);

        /**
         * [STAFF] Lấy danh sách đăng kiểm tại trung tâm của nhân viên với các bộ lọc
         * - Lọc theo trung tâm đăng kiểm
         * - Lọc theo biển số xe (partial match)
         * - Lọc theo khoảng ngày đăng kiểm
         */
        @Query("SELECT vr FROM VehicleRegistration vr " +
                        "JOIN vr.vehicle v " +
                        "WHERE vr.center = :center " +
                        "AND (:plateNumber IS NULL OR v.plateNumber LIKE CONCAT('%', :plateNumber, '%')) " +
                        "AND (:fromDate IS NULL OR vr.registrationDate >= :fromDate) " +
                        "AND (:toDate IS NULL OR vr.registrationDate <= :toDate) " +
                        "ORDER BY vr.registrationDate DESC")
        Page<VehicleRegistration> findByRegistrationCenterAndFilters(
                        @Param("center") RegistrationCenter center,
                        @Param("plateNumber") String plateNumber,
                        @Param("fromDate") LocalDate fromDate,
                        @Param("toDate") LocalDate toDate,
                        Pageable pageable);

        /**
         * [STAFF] Lấy danh sách đăng kiểm theo ID trung tâm
         */
        Page<VehicleRegistration> findByCenterId(Long centerId, Pageable pageable);

}
