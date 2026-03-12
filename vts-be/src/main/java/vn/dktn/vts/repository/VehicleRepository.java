package vn.dktn.vts.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.Vehicle;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.enums.LicenseType;

import java.util.List;
import java.util.Optional;

@Repository
public interface VehicleRepository extends JpaRepository<Vehicle, Long> {

//       List<Vehicle> findByUser(User user);

       List<Vehicle> findByUserOrderByCreatedAtDesc(User user);

       Optional<Vehicle> findByIdAndUser(Long id, User user);

       boolean existsByPlateNumber(String plateNumber);

       boolean existsByPlateNumberAndIdNot(String plateNumber, Long id);

       Optional<Vehicle> findByPlateNumber(String plateNumber);

//       List<Vehicle> findByVehicleType(LicenseType vehicleType);

       long countByUser(User user);

       // Find user's first (oldest) vehicle
       Optional<Vehicle> findFirstByUserOrderByCreatedAtAsc(User user);

       // Find vehicles by many params for admin
       @Query("SELECT v FROM Vehicle v WHERE v.user = :user AND " +
                     "(:plateNumber IS NULL OR :plateNumber = '' OR LOWER(v.plateNumber) LIKE LOWER(CONCAT('%', :plateNumber, '%'))) AND " +
                     "(:chassisNumber IS NULL OR :chassisNumber = '' OR v.chassisNumber LIKE CONCAT('%', :chassisNumber)) AND " +
                     "(:brand IS NULL OR :brand = '' OR LOWER(v.brand) LIKE LOWER(CONCAT('%', :brand, '%'))) AND " +
                     "(:vehicleType IS NULL OR v.vehicleType = :vehicleType) AND " +
                     "(:manufactureYear IS NULL OR v.manufactureYear = :manufactureYear) " +
                     "ORDER BY v.createdAt DESC")
       List<Vehicle> searchVehicles(
                     @Param("user") User user,
                     @Param("plateNumber") String plateNumber,
                     @Param("chassisNumber") String chassisNumber,
                     @Param("brand") String brand,
                     @Param("vehicleType") LicenseType vehicleType,
                     @Param("manufactureYear") Integer manufactureYear);

       @Query("SELECT v FROM Vehicle v WHERE " +
                     "(:userId IS NULL OR v.user.id = :userId) AND " +
                     "(:plateNumber IS NULL OR :plateNumber = '' OR LOWER(v.plateNumber) LIKE LOWER(CONCAT('%', :plateNumber, '%'))) AND " +
                     "(:chassisNumber IS NULL OR :chassisNumber = '' OR v.chassisNumber LIKE CONCAT('%', :chassisNumber)) AND " +
                     "(:brand IS NULL OR :brand = '' OR LOWER(v.brand) LIKE LOWER(CONCAT('%', :brand, '%'))) AND " +
                     "(:vehicleType IS NULL OR v.vehicleType = :vehicleType) AND " +
                     "(:manufactureYear IS NULL OR v.manufactureYear = :manufactureYear) " +
                     "ORDER BY v.createdAt DESC")
       List<Vehicle> searchVehiclesForAdmin(
                     @Param("plateNumber") String plateNumber,
                     @Param("chassisNumber") String chassisNumber,
                     @Param("brand") String brand,
                     @Param("vehicleType") LicenseType vehicleType,
                     @Param("manufactureYear") Integer manufactureYear,
                     @Param("userId") Long userId);

       // Enterprise vehicle management
       List<Vehicle> findByEnterpriseOwnerId(Long enterpriseOwnerId);

    Optional<Vehicle> findByIdAndEnterpriseOwnerId(Long vehicleId, Long enterpriseOwnerId);

    // Find vehicles by registration center
    @Query("SELECT DISTINCT v FROM Vehicle v " +
            "JOIN VehicleRegistrationPlan vrp ON vrp.vehicle = v " +
            "WHERE vrp.center.id = :centerId")
    List<Vehicle> findByRegistrationCenterId(@Param("centerId") Long centerId);

           @Query("select v from Vehicle v " +
              "where v.enterpriseOwner.id = :enterpriseOwnerId " +
              "and (:plateNumber is null or lower(v.plateNumber) like lower(concat('%', :plateNumber, '%'))) " +
              "and (:brand is null or lower(v.brand) like lower(concat('%', :brand, '%'))) " +
              "and (:vehicleType is null or v.vehicleType = :vehicleType)")
       Page<Vehicle> findByEnterpriseOwnerIdAndPlateNumberAndBrandAndVehicleType(
               @Param("enterpriseOwnerId") Long enterpriseOwnerId,
               @Param("plateNumber") String plateNumber,
               @Param("brand") String brand,
               @Param("vehicleType") LicenseType vehicleType,
               Pageable pageable);

}
