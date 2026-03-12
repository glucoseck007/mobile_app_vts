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
@DisplayName("VehicleRegistrationRepository Tests")
class VehicleRegistrationRepositoryTest {

    @Autowired
    private TestEntityManager entityManager;

    @Autowired
    private VehicleRegistrationRepository vehicleRegistrationRepository;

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
    @DisplayName("Should delete all registrations by vehicle id")
    void deleteByVehicleId_Success() {
        // Given
        VehicleRegistration registration1 = new VehicleRegistration();
        registration1.setVehicle(testVehicle);
        registration1.setRegistrationDate(LocalDate.now());
        registration1.setExpiryDate(LocalDate.now().plusYears(1));
        entityManager.persist(registration1);

        VehicleRegistration registration2 = new VehicleRegistration();
        registration2.setVehicle(testVehicle);
        registration2.setRegistrationDate(LocalDate.now().minusYears(1));
        registration2.setExpiryDate(LocalDate.now());
        entityManager.persist(registration2);

        entityManager.flush();

        assertThat(vehicleRegistrationRepository.findByVehicleId(testVehicle.getId())).hasSize(2);

        // When
        vehicleRegistrationRepository.deleteByVehicleId(testVehicle.getId());
        entityManager.flush();

        // Then
        List<VehicleRegistration> remaining = vehicleRegistrationRepository.findByVehicleId(testVehicle.getId());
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

        VehicleRegistration registration1 = new VehicleRegistration();
        registration1.setVehicle(testVehicle);
        registration1.setRegistrationDate(LocalDate.now());
        registration1.setExpiryDate(LocalDate.now().plusYears(1));
        entityManager.persist(registration1);

        VehicleRegistration registration2 = new VehicleRegistration();
        registration2.setVehicle(otherVehicle);
        registration2.setRegistrationDate(LocalDate.now());
        registration2.setExpiryDate(LocalDate.now().plusYears(1));
        entityManager.persist(registration2);

        entityManager.flush();

        // When
        vehicleRegistrationRepository.deleteByVehicleId(testVehicle.getId());
        entityManager.flush();

        // Then
        assertThat(vehicleRegistrationRepository.findByVehicleId(testVehicle.getId())).isEmpty();
        assertThat(vehicleRegistrationRepository.findByVehicleId(otherVehicle.getId())).hasSize(1);
    }

    @Test
    @DisplayName("Should find registrations with pagination")
    void findByVehicleId_WithPagination() {
        // Given
        for (int i = 0; i < 15; i++) {
            VehicleRegistration registration = new VehicleRegistration();
            registration.setVehicle(testVehicle);
            registration.setRegistrationDate(LocalDate.now().minusDays(i));
            registration.setExpiryDate(LocalDate.now().plusYears(1).minusDays(i));
            entityManager.persist(registration);
        }
        entityManager.flush();

        // When
        org.springframework.data.domain.Page<VehicleRegistration> page1 = vehicleRegistrationRepository.findByVehicleId(
                testVehicle.getId(),
                org.springframework.data.domain.PageRequest.of(0, 5));
        org.springframework.data.domain.Page<VehicleRegistration> page2 = vehicleRegistrationRepository.findByVehicleId(
                testVehicle.getId(),
                org.springframework.data.domain.PageRequest.of(1, 5));

        // Then
        assertThat(page1.getContent()).hasSize(5);
        assertThat(page1.getTotalElements()).isEqualTo(15);
        assertThat(page1.getTotalPages()).isEqualTo(3);
        assertThat(page2.getContent()).hasSize(5);
    }

    @Test
    @DisplayName("Should find registrations with date filter and pagination")
    void findByVehicleIdAndRegistrationDateBetween_WithPagination() {
        // Given
        LocalDate startDate = LocalDate.now().minusDays(10);
        LocalDate endDate = LocalDate.now().minusDays(5);

        for (int i = 0; i < 15; i++) {
            VehicleRegistration registration = new VehicleRegistration();
            registration.setVehicle(testVehicle);
            registration.setRegistrationDate(LocalDate.now().minusDays(i));
            registration.setExpiryDate(LocalDate.now().plusYears(1).minusDays(i));
            entityManager.persist(registration);
        }
        entityManager.flush();

        // When
        org.springframework.data.domain.Page<VehicleRegistration> result = vehicleRegistrationRepository
                .findByVehicleIdAndRegistrationDateBetween(
                        testVehicle.getId(), startDate, endDate,
                        org.springframework.data.domain.PageRequest.of(0, 10));

        // Then - should contain registrations between day 5 and day 10 (6
        // registrations)
        assertThat(result.getContent()).hasSizeBetween(4, 7);
    }
}
