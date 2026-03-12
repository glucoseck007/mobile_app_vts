package vn.dktn.vts.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.Vehicle;
import vn.dktn.vts.entity.VehicleRegistrationPlan;
import vn.dktn.vts.enums.VehicleRegistrationPlanStatus;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Repository
public interface VehicleRegistrationPlanRepository extends JpaRepository<VehicleRegistrationPlan, Long> {

    List<VehicleRegistrationPlan> findByUserOrderByCreatedAtDesc(User user);

    List<VehicleRegistrationPlan> findByVehicle(Vehicle vehicle);

    void deleteByVehicleId(Long vehicleId);

    /**
     * Lấy tất cả kế hoạch của một xe cụ thể, sắp xếp theo thời gian tạo giảm dần
     */
    List<VehicleRegistrationPlan> findByVehicleOrderByCreatedAtDesc(Vehicle vehicle);

    Optional<VehicleRegistrationPlan> findByIdAndUser(Long id, User user);

    Optional<VehicleRegistrationPlan> findById(Long id);
    /**
     * Lấy danh sách kế hoạch của các xe mà user là enterprise owner
     * Sử dụng nested property: vehicle.enterpriseOwner
     */
    List<VehicleRegistrationPlan> findByVehicle_EnterpriseOwnerOrderByCreatedAtDesc(User enterpriseOwner);

    /**
     * Tìm kiếm kế hoạch đăng kiểm cho moderator với các bộ lọc
     */
    @Query("SELECT p FROM VehicleRegistrationPlan p " +
            "WHERE (:status IS NULL OR p.status = :status) " +
            "AND (:pendingOnly = false OR p.status IS NULL) " +
            "AND (:vehicleId IS NULL OR p.vehicle.id = :vehicleId) " +
            "AND (:plateNumber IS NULL OR LOWER(p.vehicle.plateNumber) LIKE LOWER(CONCAT('%', :plateNumber, '%'))) "
            +
            "AND (:fromDate IS NULL OR p.plannedDate >= :fromDate) " +
            "AND (:toDate IS NULL OR p.plannedDate <= :toDate) " +
            "ORDER BY p.createdAt DESC")
    Page<VehicleRegistrationPlan> searchPlans(
            @Param("status") VehicleRegistrationPlanStatus status,
            @Param("pendingOnly") boolean pendingOnly,
            @Param("vehicleId") Long vehicleId,
            @Param("plateNumber") String plateNumber,
            @Param("fromDate") LocalDate fromDate,
            @Param("toDate") LocalDate toDate,
            Pageable pageable);

    /**
     * Tìm kiếm kế hoạch đăng kiểm cho nhân viên trung tâm đăng kiểm
     * (REGISTRATION_STAFF)
     * Chỉ trả về các kế hoạch thuộc trung tâm của nhân viên
     */
    @Query("SELECT p FROM VehicleRegistrationPlan p " +
            "WHERE p.center.id = :centerId " +
            "AND (:status IS NULL OR p.status = :status) " +
            "AND (:pendingOnly = false OR p.status IS NULL) " +
            "AND (:plateNumber IS NULL OR LOWER(p.vehicle.plateNumber) LIKE LOWER(CONCAT('%', :plateNumber, '%'))) "
            +
            "AND (:fromDate IS NULL OR p.plannedDate >= :fromDate) " +
            "AND (:toDate IS NULL OR p.plannedDate <= :toDate) " +
            "ORDER BY p.createdAt DESC")
    Page<VehicleRegistrationPlan> searchPlansByCenter(
            @Param("centerId") Long centerId,
            @Param("status") VehicleRegistrationPlanStatus status,
            @Param("pendingOnly") boolean pendingOnly,
            @Param("plateNumber") String plateNumber,
            @Param("fromDate") LocalDate fromDate,
            @Param("toDate") LocalDate toDate,
            Pageable pageable);

    /**
     * Tìm kiếm kế hoạch đăng kiểm cho doanh nghiệp
     * Chỉ trả về các kế hoạch của xe mà user là enterprise owner
     */
    @Query("SELECT p FROM VehicleRegistrationPlan p " +
            "WHERE p.vehicle.enterpriseOwner.id = :enterpriseOwnerId " +
            "AND (:status IS NULL OR p.status = :status) " +
            "AND (:pendingOnly = false OR p.status IS NULL) " +
            "AND (:plateNumber IS NULL OR LOWER(p.vehicle.plateNumber) LIKE LOWER(CONCAT('%', :plateNumber, '%'))) "
            +
            "AND (:fromDate IS NULL OR p.plannedDate >= :fromDate) " +
            "AND (:toDate IS NULL OR p.plannedDate <= :toDate) " +
            "ORDER BY p.createdAt DESC")
    Page<VehicleRegistrationPlan> searchPlansByEnterpriseOwner(
            @Param("enterpriseOwnerId") Long enterpriseOwnerId,
            @Param("status") VehicleRegistrationPlanStatus status,
            @Param("pendingOnly") boolean pendingOnly,
            @Param("plateNumber") String plateNumber,
            @Param("fromDate") LocalDate fromDate,
            @Param("toDate") LocalDate toDate,
            Pageable pageable);

    // Statistics queries

    /**
     * Đếm tổng số kế hoạch
     */
    long count();

    /**
     * Đếm số kế hoạch theo trạng thái
     */
    long countByStatus(VehicleRegistrationPlanStatus status);

    /**
     * Đếm số kế hoạch theo trung tâm
     */
    long countByCenterId(Long centerId);

    /**
     * Đếm số kế hoạch theo trung tâm và trạng thái
     */
    long countByCenterIdAndStatus(Long centerId, VehicleRegistrationPlanStatus status);

    /**
     * Đếm số kế hoạch trong khoảng thời gian
     */
    long countByPlannedDateBetween(LocalDate startDate, LocalDate endDate);

    /**
     * Đếm số kế hoạch theo trung tâm trong khoảng thời gian
     */
    long countByCenterIdAndPlannedDateBetween(Long centerId, LocalDate startDate, LocalDate endDate);

    /**
     * Đếm số kế hoạch pending (status = null)
     */
    @Query("SELECT COUNT(p) FROM VehicleRegistrationPlan p WHERE p.status IS NULL")
    long countPendingPlans();

    /**
     * Đếm số kế hoạch pending theo trung tâm
     */
    @Query("SELECT COUNT(p) FROM VehicleRegistrationPlan p WHERE p.center.id = :centerId AND p.status IS NULL")
    long countPendingPlansByCenter(@Param("centerId") Long centerId);

    //  Đếm số kế hoạch pending theo tháng, trung tâm
    @Query("SELECT COUNT(p) FROM VehicleRegistrationPlan p WHERE p.center.id = :centerId AND p.status IS NULL AND p.plannedDate between :startDate and :endDate")
    long countPendingPlansByPlannedDateBetweenAndCenterId(
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate,
            @Param("centerId") Long centerId
    );

    @Query("SELECT COUNT(p) FROM VehicleRegistrationPlan p WHERE p.status IS NULL AND p.plannedDate between :startDate and :endDate")
    long countPendingPlansByPlannedDateBetween(
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate
    );

    /**
     * Lấy danh sách tất cả kế hoạch trong khoảng thời gian (cho thống kê)
     */
    List<VehicleRegistrationPlan> findByPlannedDateBetween(LocalDate startDate, LocalDate endDate);

    /**
     * Lấy danh sách kế hoạch theo trung tâm trong khoảng thời gian
     */
    List<VehicleRegistrationPlan> findByCenterIdAndPlannedDateBetween(Long centerId, LocalDate startDate,
                                                                      LocalDate endDate);

    /**
     * Kiểm tra xem xe đã có kế hoạch đăng kiểm nào trong ngày cụ thể chưa
     */
    boolean existsByVehicleIdAndPlannedDate(Long vehicleId, LocalDate plannedDate);

    long countByPlannedDateBetweenAndCenterIdAndStatus(LocalDate startDate, LocalDate endDate, Long centerId, VehicleRegistrationPlanStatus status);

    long countByPlannedDateBetweenAndStatus(LocalDate startDate, LocalDate endDate, VehicleRegistrationPlanStatus status);
}