package vn.dktn.vts.repository;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.jdbc.AutoConfigureTestDatabase;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.boot.test.autoconfigure.orm.jpa.TestEntityManager;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.test.context.ActiveProfiles;
import vn.dktn.vts.entity.*;
import vn.dktn.vts.enums.LicenseType;
import vn.dktn.vts.enums.VehicleRegistrationPlanStatus;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@ActiveProfiles("test")
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
@DisplayName("VehicleRegistrationPlanRepository Tests")
class VehicleRegistrationPlanRepositoryTest {

    @Autowired
    private TestEntityManager entityManager;

    @Autowired
    private VehicleRegistrationPlanRepository planRepository;

    private User testUser;
    private User otherUser;
    private Vehicle testVehicle;
    private Vehicle otherVehicle;
    private RegistrationCenter testCenter;

    @BeforeEach
    void setUp() {
        // Create test role
        Role userRole = new Role();
        userRole.setName(Role.RoleName.ROLE_USER);
        entityManager.persist(userRole);

        // Create test users
        testUser = new User();
        testUser.setEmail("test@example.com");
        testUser.setPasswordHash("password");
        testUser.setRole(userRole);
        entityManager.persist(testUser);

        otherUser = new User();
        otherUser.setEmail("other@example.com");
        otherUser.setPasswordHash("password");
        otherUser.setRole(userRole);
        entityManager.persist(otherUser);

        // Create test vehicles
        testVehicle = new Vehicle();
        testVehicle.setUser(testUser);
        testVehicle.setPlateNumber("30A-12345");
        testVehicle.setVehicleType(LicenseType.CAR);
        entityManager.persist(testVehicle);

        otherVehicle = new Vehicle();
        otherVehicle.setUser(otherUser);
        otherVehicle.setPlateNumber("51B-67890");
        otherVehicle.setVehicleType(LicenseType.MOTORBIKE);
        entityManager.persist(otherVehicle);

        // Create test registration center
        testCenter = new RegistrationCenter();
        testCenter.setName("Trung tâm đăng kiểm 1");
        testCenter.setAddress("123 Đường ABC");
        testCenter.setProvince("Hà Nội");
        entityManager.persist(testCenter);

        entityManager.flush();
    }

    @Nested
    @DisplayName("findByUserOrderByCreatedAtDesc Tests")
    class FindByUserTests {

        @Test
        @DisplayName("Should return plans for specific user")
        void findByUser_Success() {
            // Given
            VehicleRegistrationPlan plan1 = createPlan(testVehicle, testUser, null, LocalDate.now().plusDays(7));
            VehicleRegistrationPlan plan2 = createPlan(testVehicle, testUser, null, LocalDate.now().plusDays(14));
            VehicleRegistrationPlan otherPlan = createPlan(otherVehicle, otherUser, null, LocalDate.now().plusDays(7));

            entityManager.persist(plan1);
            entityManager.persist(plan2);
            entityManager.persist(otherPlan);
            entityManager.flush();

            // When
            List<VehicleRegistrationPlan> result = planRepository.findByUserOrderByCreatedAtDesc(testUser);

            // Then
            assertThat(result).hasSize(2);
            assertThat(result).allMatch(p -> p.getUser().getId().equals(testUser.getId()));
        }

        @Test
        @DisplayName("Should return empty list when user has no plans")
        void findByUser_Empty() {
            // When
            List<VehicleRegistrationPlan> result = planRepository.findByUserOrderByCreatedAtDesc(testUser);

            // Then
            assertThat(result).isEmpty();
        }
    }

    @Nested
    @DisplayName("findByIdAndUser Tests")
    class FindByIdAndUserTests {

        @Test
        @DisplayName("Should find plan by id and user")
        void findByIdAndUser_Success() {
            // Given
            VehicleRegistrationPlan plan = createPlan(testVehicle, testUser, null, LocalDate.now().plusDays(7));
            entityManager.persist(plan);
            entityManager.flush();

            // When
            Optional<VehicleRegistrationPlan> result = planRepository.findByIdAndUser(plan.getId(), testUser);

            // Then
            assertThat(result).isPresent();
            assertThat(result.get().getId()).isEqualTo(plan.getId());
        }

        @Test
        @DisplayName("Should return empty when plan belongs to different user")
        void findByIdAndUser_WrongUser() {
            // Given
            VehicleRegistrationPlan plan = createPlan(testVehicle, testUser, null, LocalDate.now().plusDays(7));
            entityManager.persist(plan);
            entityManager.flush();

            // When
            Optional<VehicleRegistrationPlan> result = planRepository.findByIdAndUser(plan.getId(), otherUser);

            // Then
            assertThat(result).isEmpty();
        }

        @Test
        @DisplayName("Should return empty when plan not found")
        void findByIdAndUser_NotFound() {
            // When
            Optional<VehicleRegistrationPlan> result = planRepository.findByIdAndUser(999L, testUser);

            // Then
            assertThat(result).isEmpty();
        }
    }

    @Nested
    @DisplayName("findByVehicle Tests")
    class FindByVehicleTests {

        @Test
        @DisplayName("Should find plans by vehicle")
        void findByVehicle_Success() {
            // Given
            VehicleRegistrationPlan plan1 = createPlan(testVehicle, testUser, null, LocalDate.now().plusDays(7));
            VehicleRegistrationPlan plan2 = createPlan(testVehicle, testUser, null, LocalDate.now().plusDays(14));
            entityManager.persist(plan1);
            entityManager.persist(plan2);
            entityManager.flush();

            // When
            List<VehicleRegistrationPlan> result = planRepository.findByVehicle(testVehicle);

            // Then
            assertThat(result).hasSize(2);
        }
    }

    @Nested
    @DisplayName("searchPlans Tests")
    class SearchPlansTests {

        @Test
        @DisplayName("Should find pending plans only")
        void searchPlans_PendingOnly() {
            // Given
            VehicleRegistrationPlan pendingPlan = createPlan(testVehicle, testUser, null, LocalDate.now().plusDays(7));
            VehicleRegistrationPlan acceptedPlan = createPlan(testVehicle, testUser,
                    VehicleRegistrationPlanStatus.ACCEPTED, LocalDate.now().plusDays(14));
            entityManager.persist(pendingPlan);
            entityManager.persist(acceptedPlan);
            entityManager.flush();

            Pageable pageable = PageRequest.of(0, 10);

            // When
            Page<VehicleRegistrationPlan> result = planRepository.searchPlans(
                    null, true, null, null, null, null, pageable);

            // Then
            assertThat(result.getContent()).hasSize(1);
            assertThat(result.getContent().get(0).getStatus()).isNull();
        }

        @Test
        @DisplayName("Should filter by status")
        void searchPlans_ByStatus() {
            // Given
            VehicleRegistrationPlan pendingPlan = createPlan(testVehicle, testUser, null, LocalDate.now().plusDays(7));
            VehicleRegistrationPlan acceptedPlan = createPlan(testVehicle, testUser,
                    VehicleRegistrationPlanStatus.ACCEPTED, LocalDate.now().plusDays(14));
            VehicleRegistrationPlan rejectedPlan = createPlan(otherVehicle, otherUser,
                    VehicleRegistrationPlanStatus.REJECTED, LocalDate.now().plusDays(21));
            entityManager.persist(pendingPlan);
            entityManager.persist(acceptedPlan);
            entityManager.persist(rejectedPlan);
            entityManager.flush();

            Pageable pageable = PageRequest.of(0, 10);

            // When
            Page<VehicleRegistrationPlan> result = planRepository.searchPlans(
                    VehicleRegistrationPlanStatus.ACCEPTED, false, null, null, null, null, pageable);

            // Then
            assertThat(result.getContent()).hasSize(1);
            assertThat(result.getContent().get(0).getStatus()).isEqualTo(VehicleRegistrationPlanStatus.ACCEPTED);
        }

        @Test
        @DisplayName("Should filter by vehicle id")
        void searchPlans_ByVehicleId() {
            // Given
            VehicleRegistrationPlan plan1 = createPlan(testVehicle, testUser, null, LocalDate.now().plusDays(7));
            VehicleRegistrationPlan plan2 = createPlan(otherVehicle, otherUser, null, LocalDate.now().plusDays(7));
            entityManager.persist(plan1);
            entityManager.persist(plan2);
            entityManager.flush();

            Pageable pageable = PageRequest.of(0, 10);

            // When
            Page<VehicleRegistrationPlan> result = planRepository.searchPlans(
                    null, false, testVehicle.getId(), null, null, null, pageable);

            // Then
            assertThat(result.getContent()).hasSize(1);
            assertThat(result.getContent().get(0).getVehicle().getId()).isEqualTo(testVehicle.getId());
        }

        @Test
        @DisplayName("Should filter by plate number (partial match)")
        void searchPlans_ByPlateNumber() {
            // Given
            VehicleRegistrationPlan plan1 = createPlan(testVehicle, testUser, null, LocalDate.now().plusDays(7)); // 30A-12345
            VehicleRegistrationPlan plan2 = createPlan(otherVehicle, otherUser, null, LocalDate.now().plusDays(7)); // 51B-67890
            entityManager.persist(plan1);
            entityManager.persist(plan2);
            entityManager.flush();

            Pageable pageable = PageRequest.of(0, 10);

            // When
            Page<VehicleRegistrationPlan> result = planRepository.searchPlans(
                    null, false, null, "30A", null, null, pageable);

            // Then
            assertThat(result.getContent()).hasSize(1);
            assertThat(result.getContent().get(0).getVehicle().getPlateNumber()).contains("30A");
        }

        @Test
        @DisplayName("Should filter by date range")
        void searchPlans_ByDateRange() {
            // Given
            LocalDate today = LocalDate.now();
            VehicleRegistrationPlan plan1 = createPlan(testVehicle, testUser, null, today.plusDays(5));
            VehicleRegistrationPlan plan2 = createPlan(testVehicle, testUser, null, today.plusDays(15));
            VehicleRegistrationPlan plan3 = createPlan(testVehicle, testUser, null, today.plusDays(25));
            entityManager.persist(plan1);
            entityManager.persist(plan2);
            entityManager.persist(plan3);
            entityManager.flush();

            Pageable pageable = PageRequest.of(0, 10);

            // When
            Page<VehicleRegistrationPlan> result = planRepository.searchPlans(
                    null, false, null, null, today.plusDays(10), today.plusDays(20), pageable);

            // Then
            assertThat(result.getContent()).hasSize(1);
            assertThat(result.getContent().get(0).getPlannedDate()).isEqualTo(today.plusDays(15));
        }

        @Test
        @DisplayName("Should return all plans without filters")
        void searchPlans_NoFilters() {
            // Given
            VehicleRegistrationPlan plan1 = createPlan(testVehicle, testUser, null, LocalDate.now().plusDays(7));
            VehicleRegistrationPlan plan2 = createPlan(testVehicle, testUser, VehicleRegistrationPlanStatus.ACCEPTED,
                    LocalDate.now().plusDays(14));
            VehicleRegistrationPlan plan3 = createPlan(otherVehicle, otherUser, VehicleRegistrationPlanStatus.REJECTED,
                    LocalDate.now().plusDays(21));
            entityManager.persist(plan1);
            entityManager.persist(plan2);
            entityManager.persist(plan3);
            entityManager.flush();

            Pageable pageable = PageRequest.of(0, 10);

            // When
            Page<VehicleRegistrationPlan> result = planRepository.searchPlans(
                    null, false, null, null, null, null, pageable);

            // Then
            assertThat(result.getContent()).hasSize(3);
        }

        @Test
        @DisplayName("Should paginate results correctly")
        void searchPlans_Pagination() {
            // Given
            for (int i = 0; i < 15; i++) {
                VehicleRegistrationPlan plan = createPlan(testVehicle, testUser, null, LocalDate.now().plusDays(i));
                entityManager.persist(plan);
            }
            entityManager.flush();

            Pageable pageable = PageRequest.of(1, 5); // second page, 5 items per page

            // When
            Page<VehicleRegistrationPlan> result = planRepository.searchPlans(
                    null, false, null, null, null, null, pageable);

            // Then
            assertThat(result.getContent()).hasSize(5);
            assertThat(result.getTotalElements()).isEqualTo(15);
            assertThat(result.getTotalPages()).isEqualTo(3);
            assertThat(result.getNumber()).isEqualTo(1);
        }
    }

    private VehicleRegistrationPlan createPlan(Vehicle vehicle, User user,
            VehicleRegistrationPlanStatus status, LocalDate plannedDate) {
        VehicleRegistrationPlan plan = new VehicleRegistrationPlan();
        plan.setVehicle(vehicle);
        plan.setUser(user);
        plan.setPlannedDate(plannedDate);
        plan.setStatus(status);
        return plan;
    }
}
