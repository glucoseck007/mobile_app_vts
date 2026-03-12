package vn.dktn.vts.repository;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.jdbc.AutoConfigureTestDatabase;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.boot.test.autoconfigure.orm.jpa.TestEntityManager;
import org.springframework.test.context.ActiveProfiles;
import vn.dktn.vts.entity.*;

import java.time.LocalDate;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@ActiveProfiles("test")
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
@DisplayName("VehicleInsuranceRepository Tests")
class VehicleInsuranceRepositoryTest {

    @Autowired
    private TestEntityManager entityManager;

    @Autowired
    private VehicleInsuranceRepository vehicleInsuranceRepository;

    private User testUser;
    private Vehicle testVehicle;

    @BeforeEach
    void setUp() {
        Role userRole = new Role();
        userRole.setName(Role.RoleName.ROLE_USER);
        entityManager.persist(userRole);

        testUser = new User();
        testUser.setEmail("test@example.com");
        testUser.setPasswordHash("password");
        testUser.setRole(userRole);
        entityManager.persist(testUser);

        testVehicle = new Vehicle();
        testVehicle.setUser(testUser);
        testVehicle.setPlateNumber("30A-12345");
        testVehicle.setVehicleType(vn.dktn.vts.enums.LicenseType.CAR);
        entityManager.persist(testVehicle);

        entityManager.flush();
    }

    @Test
    @DisplayName("Should delete all insurances by vehicle id")
    void deleteByVehicleId_Success() {
        // Given
        VehicleInsurance insurance1 = new VehicleInsurance();
        insurance1.setVehicle(testVehicle);
        insurance1.setIssueDate(LocalDate.now());
        insurance1.setExpiryDate(LocalDate.now().plusYears(1));
        entityManager.persist(insurance1);

        VehicleInsurance insurance2 = new VehicleInsurance();
        insurance2.setVehicle(testVehicle);
        insurance2.setIssueDate(LocalDate.now().minusYears(1));
        insurance2.setExpiryDate(LocalDate.now());
        entityManager.persist(insurance2);

        entityManager.flush();

        assertThat(vehicleInsuranceRepository.findByVehicleId(testVehicle.getId())).hasSize(2);

        // When
        vehicleInsuranceRepository.deleteByVehicleId(testVehicle.getId());
        entityManager.flush();

        // Then
        List<VehicleInsurance> remaining = vehicleInsuranceRepository.findByVehicleId(testVehicle.getId());
        assertThat(remaining).isEmpty();
    }

    @Test
    @DisplayName("Should not affect other vehicles when deleting by vehicle id")
    void deleteByVehicleId_DoesNotAffectOtherVehicles() {
        // Given
        Vehicle otherVehicle = new Vehicle();
        otherVehicle.setUser(testUser);
        otherVehicle.setPlateNumber("51B-67890");
        otherVehicle.setVehicleType(vn.dktn.vts.enums.LicenseType.MOTORBIKE);
        entityManager.persist(otherVehicle);

        VehicleInsurance insurance1 = new VehicleInsurance();
        insurance1.setVehicle(testVehicle);
        insurance1.setIssueDate(LocalDate.now());
        insurance1.setExpiryDate(LocalDate.now().plusYears(1));
        entityManager.persist(insurance1);

        VehicleInsurance insurance2 = new VehicleInsurance();
        insurance2.setVehicle(otherVehicle);
        insurance2.setIssueDate(LocalDate.now());
        insurance2.setExpiryDate(LocalDate.now().plusYears(1));
        entityManager.persist(insurance2);

        entityManager.flush();

        // When
        vehicleInsuranceRepository.deleteByVehicleId(testVehicle.getId());
        entityManager.flush();

        // Then
        assertThat(vehicleInsuranceRepository.findByVehicleId(testVehicle.getId())).isEmpty();
        assertThat(vehicleInsuranceRepository.findByVehicleId(otherVehicle.getId())).hasSize(1);
    }
}
