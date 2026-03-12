package vn.dktn.vts.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.VehicleRegistrationInfo;
import vn.dktn.vts.enums.LicenseType;

import java.util.List;
import java.util.Optional;

@Repository
public interface VehicleRegistrationInfoRepository extends JpaRepository<VehicleRegistrationInfo, Long> {

    // Tìm theo biển số xe
    Optional<VehicleRegistrationInfo> findByPlateNumber(String plateNumber);

    // Tìm theo số khung VIN
    Optional<VehicleRegistrationInfo> findByVinNumber(String vinNumber);

    // Tìm theo số máy
    Optional<VehicleRegistrationInfo> findByEngineNumber(String engineNumber);

    // Kiểm tra biển số đã tồn tại
    boolean existsByPlateNumber(String plateNumber);

    // Kiểm tra VIN đã tồn tại
    boolean existsByVinNumber(String vinNumber);

    // Kiểm tra số máy đã tồn tại
    boolean existsByEngineNumber(String engineNumber);

    // Tìm theo user
    List<VehicleRegistrationInfo> findByUser(User user);

    // Tìm theo user ID
    List<VehicleRegistrationInfo> findByUserId(Long userId);

    // Tìm theo loại xe
    Page<VehicleRegistrationInfo> findByVehicleType(LicenseType vehicleType, Pageable pageable);

    // Tìm theo nhãn hiệu
    Page<VehicleRegistrationInfo> findByBrandContainingIgnoreCase(String brand, Pageable pageable);

    // Tìm theo năm sản xuất
    Page<VehicleRegistrationInfo> findByManufactureYear(Integer year, Pageable pageable);

    // Tìm theo nơi sản xuất
    Page<VehicleRegistrationInfo> findByManufactureCountryContainingIgnoreCase(String country, Pageable pageable);

    // Tìm kiếm tổng hợp
    @Query("SELECT v FROM VehicleRegistrationInfo v WHERE " +
            "(:plateNumber IS NULL OR v.plateNumber LIKE %:plateNumber%) AND " +
            "(:vinNumber IS NULL OR v.vinNumber LIKE %:vinNumber%) AND " +
            "(:brand IS NULL OR LOWER(v.brand) LIKE LOWER(CONCAT('%', :brand, '%'))) AND " +
            "(:model IS NULL OR LOWER(v.model) LIKE LOWER(CONCAT('%', :model, '%'))) AND " +
            "(:vehicleType IS NULL OR v.vehicleType = :vehicleType) AND " +
            "(:userId IS NULL OR v.user.id = :userId)")
    Page<VehicleRegistrationInfo> findWithFilters(
            @Param("plateNumber") String plateNumber,
            @Param("vinNumber") String vinNumber,
            @Param("brand") String brand,
            @Param("model") String model,
            @Param("vehicleType") LicenseType vehicleType,
            @Param("userId") Long userId,
            Pageable pageable);

    // Đếm số lượng đăng ký theo user
    long countByUser(User user);

    // Enterprise user management - find all registration info for users managed by
    // an enterprise user
    @Query("SELECT v FROM VehicleRegistrationInfo v WHERE v.user.managedBy.id = :managerId")
    List<VehicleRegistrationInfo> findByUserManagedById(@Param("managerId") Long managerId);

    @Query("SELECT v FROM VehicleRegistrationInfo v WHERE v.user.managedBy.id = :managerId")
    Page<VehicleRegistrationInfo> findByUserManagedById(@Param("managerId") Long managerId, Pageable pageable);

    // Find all registrations for users associated with a specific registration center
    @Query("SELECT v FROM VehicleRegistrationInfo v WHERE v.user.userProfile.registrationCenter.id = :centerId")
    Page<VehicleRegistrationInfo> findByUserProfileRegistrationCenterId(@Param("centerId") Long centerId, Pageable pageable);
}
