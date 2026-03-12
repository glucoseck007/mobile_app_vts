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
@DisplayName("VehicleMaintenanceRepository Tests")
class VehicleMaintenanceRepositoryTest {

    @Autowired
    private TestEntityManager entityManager;

    @Autowired
    private VehicleMaintenanceRepository vehicleMaintenanceRepository;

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
    @DisplayName("Should delete all maintenances by vehicle id")
    void deleteByVehicleId_Success() {
        // Given
        VehicleMaintenance maintenance1 = VehicleMaintenance.builder()
                .vehicle(testVehicle)
                .serviceDate(LocalDate.now())
                .serviceType("Oil change")
                .build();
        entityManager.persist(maintenance1);

        VehicleMaintenance maintenance2 = VehicleMaintenance.builder()
                .vehicle(testVehicle)
                .serviceDate(LocalDate.now().minusMonths(3))
                .serviceType("Tire rotation")
                .build();
        entityManager.persist(maintenance2);

        entityManager.flush();

        assertThat(vehicleMaintenanceRepository.findByVehicleId(testVehicle.getId())).hasSize(2);

        // When
        vehicleMaintenanceRepository.deleteByVehicleId(testVehicle.getId());
        entityManager.flush();

        // Then
        List<VehicleMaintenance> remaining = vehicleMaintenanceRepository.findByVehicleId(testVehicle.getId());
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

        VehicleMaintenance maintenance1 = VehicleMaintenance.builder()
                .vehicle(testVehicle)
                .serviceDate(LocalDate.now())
                .serviceType("Oil change")
                .build();
        entityManager.persist(maintenance1);

        VehicleMaintenance maintenance2 = VehicleMaintenance.builder()
                .vehicle(otherVehicle)
                .serviceDate(LocalDate.now())
                .serviceType("Brake inspection")
                .build();
        entityManager.persist(maintenance2);

        entityManager.flush();

        // When
        vehicleMaintenanceRepository.deleteByVehicleId(testVehicle.getId());
        entityManager.flush();

        // Then
        assertThat(vehicleMaintenanceRepository.findByVehicleId(testVehicle.getId())).isEmpty();
        assertThat(vehicleMaintenanceRepository.findByVehicleId(otherVehicle.getId())).hasSize(1);
    }

    @Test
    @DisplayName("Should find maintenances with pagination")
    void findByVehicleId_WithPagination() {
        // Given
        for (int i = 0; i < 12; i++) {
            VehicleMaintenance maintenance = VehicleMaintenance.builder()
                    .vehicle(testVehicle)
                    .serviceDate(LocalDate.now().minusMonths(i))
                    .serviceType("Service " + i)
                    .build();
            entityManager.persist(maintenance);
        }
        entityManager.flush();

        // When
        org.springframework.data.domain.Page<VehicleMaintenance> page1 = vehicleMaintenanceRepository.findByVehicleId(
                testVehicle.getId(),
                org.springframework.data.domain.PageRequest.of(0, 5));
        org.springframework.data.domain.Page<VehicleMaintenance> page2 = vehicleMaintenanceRepository.findByVehicleId(
                testVehicle.getId(),
                org.springframework.data.domain.PageRequest.of(1, 5));

        // Then
        assertThat(page1.getContent()).hasSize(5);
        assertThat(page1.getTotalElements()).isEqualTo(12);
        assertThat(page1.getTotalPages()).isEqualTo(3);
        assertThat(page2.getContent()).hasSize(5);
    }

    @Test
    @DisplayName("Should find maintenances with service type filter and pagination")
    void findByVehicleIdAndServiceTypeContainingIgnoreCase_WithPagination() {
        // Given
        for (int i = 0; i < 5; i++) {
            VehicleMaintenance maintenance = VehicleMaintenance.builder()
                    .vehicle(testVehicle)
                    .serviceDate(LocalDate.now().minusMonths(i))
                    .serviceType("Oil Change")
                    .build();
            entityManager.persist(maintenance);
        }
        for (int i = 0; i < 3; i++) {
            VehicleMaintenance maintenance = VehicleMaintenance.builder()
                    .vehicle(testVehicle)
                    .serviceDate(LocalDate.now().minusMonths(i + 5))
                    .serviceType("Tire Rotation")
                    .build();
            entityManager.persist(maintenance);
        }
        entityManager.flush();

        // When
        org.springframework.data.domain.Page<VehicleMaintenance> result = vehicleMaintenanceRepository
                .findByVehicleIdAndServiceTypeContainingIgnoreCase(
                        testVehicle.getId(), "oil",
                        org.springframework.data.domain.PageRequest.of(0, 10));

        // Then
        assertThat(result.getContent()).hasSize(5);
        assertThat(result.getTotalElements()).isEqualTo(5);
    }
}
