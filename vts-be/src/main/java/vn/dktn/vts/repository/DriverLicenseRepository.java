package vn.dktn.vts.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.DriverLicense;
import vn.dktn.vts.enums.LicenseType;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Repository
public interface DriverLicenseRepository extends JpaRepository<DriverLicense, Long> {
    List<DriverLicense> findByUserProfileId(Long userProfileId);

    Optional<DriverLicense> findByUserProfileIdAndType(Long userProfileId, LicenseType type);

    List<DriverLicense> findByExpiryDateBetween(LocalDate startDate, LocalDate endDate);

    // Check if license number already exists (for uniqueness validation)
    boolean existsByLicenseNumber(String licenseNumber);

    // Check if license number exists excluding specific license ID (for updates)
    boolean existsByLicenseNumberAndIdNot(String licenseNumber, Long id);
}
