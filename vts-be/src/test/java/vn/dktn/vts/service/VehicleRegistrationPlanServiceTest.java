package vn.dktn.vts.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mockito.junit.jupiter.MockitoSettings;
import org.mockito.quality.Strictness;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanCreateRequest;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanModeratorRequest;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanResponse;
import vn.dktn.vts.entity.*;
import vn.dktn.vts.enums.LicenseType;
import vn.dktn.vts.enums.VehicleRegistrationPlanStatus;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.repository.*;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
@DisplayName("VehicleRegistrationPlanService Tests")
class VehicleRegistrationPlanServiceTest {

    @Mock
    private VehicleRegistrationPlanRepository planRepository;

    @Mock
    private VehicleRepository vehicleRepository;

    @Mock
    private UserRepository userRepository;

    @Mock
    private RegistrationCenterRepository registrationCenterRepository;

    @Mock
    private VehicleRegistrationRepository vehicleRegistrationRepository;

    @Mock
    private VehicleInsuranceRepository vehicleInsuranceRepository;

    @Mock
    private NotificationService notificationService;

    @Mock
    private SecurityContext securityContext;

    @Mock
    private Authentication authentication;

    @InjectMocks
    private VehicleRegistrationPlanService planService;

    private User testUser;
    private User testStaffUser;
    private UserProfile testUserProfile;
    private UserProfile testStaffProfile;
    private Vehicle testVehicle;
    private RegistrationCenter testCenter;
    private RegistrationCenter otherCenter;
    private VehicleRegistrationPlan testPlan;
    private VehicleInsurance testInsurance;
    private VehicleRegistration testRegistration;

    @BeforeEach
    void setUp() {
        // Setup test user
        testUser = new User();
        testUser.setId(1L);
        testUser.setEmail("test@example.com");

        // Setup test user profile
        testUserProfile = new UserProfile();
        testUserProfile.setId(1L);
        testUserProfile.setUser(testUser);
        testUserProfile.setPhone("0912345678");
        testUserProfile.setFullName("Test User");
        testUser.setUserProfile(testUserProfile);

        // Setup test registration center
        testCenter = new RegistrationCenter();
        testCenter.setId(1L);
        testCenter.setName("Trung tâm đăng kiểm 1");
        testCenter.setAddress("123 Đường ABC");

        // Setup other center
        otherCenter = new RegistrationCenter();
        otherCenter.setId(2L);
        otherCenter.setName("Trung tâm đăng kiểm 2");
        otherCenter.setAddress("456 Đường XYZ");

        // Setup test staff user
        testStaffUser = new User();
        testStaffUser.setId(2L);
        testStaffUser.setEmail("staff@example.com");

        // Setup test staff profile with center
        testStaffProfile = new UserProfile();
        testStaffProfile.setId(2L);
        testStaffProfile.setUser(testStaffUser);
        testStaffProfile.setRegistrationCenter(testCenter);
        testStaffUser.setUserProfile(testStaffProfile);

        // Setup test vehicle
        testVehicle = new Vehicle();
        testVehicle.setId(1L);
        testVehicle.setPlateNumber("30A-12345");
        testVehicle.setVehicleType(LicenseType.CAR);
        testVehicle.setUser(testUser);
        testVehicle.setManufactureYear(2020);
        testVehicle.setColor("White");
        testVehicle.setChassisNumber("CHS123456");
        testVehicle.setEngineNumber("ENG789012");

        // Setup test plan
        testPlan = new VehicleRegistrationPlan();
        testPlan.setId(1L);
        testPlan.setVehicle(testVehicle);
        testPlan.setUser(testUser);
        testPlan.setPlannedDate(LocalDate.now().plusDays(7));
        testPlan.setStatus(null); // PENDING
        testPlan.setCenter(testCenter);
        testPlan.setCreatedAt(LocalDateTime.now());
        testPlan.setUpdatedAt(LocalDateTime.now());

        // Setup test insurance
        testInsurance = new VehicleInsurance();
        testInsurance.setId(1L);
        testInsurance.setVehicle(testVehicle);
        testInsurance.setIssueDate(LocalDate.now().minusMonths(6));
        testInsurance.setExpiryDate(LocalDate.now().plusMonths(6));

        // Setup test registration
        testRegistration = new VehicleRegistration();
        testRegistration.setId(1L);
        testRegistration.setVehicle(testVehicle);
        testRegistration.setRegistrationDate(LocalDate.now().minusMonths(12));
        testRegistration.setExpiryDate(LocalDate.now().plusMonths(12));

        // Setup SecurityContext mock
        when(securityContext.getAuthentication()).thenReturn(authentication);
        SecurityContextHolder.setContext(securityContext);
    }

    private void mockCurrentUser() {
        when(authentication.getName()).thenReturn("1");
        when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
    }

    private void mockCurrentStaffUser() {
        when(authentication.getName()).thenReturn("2");
        when(userRepository.findById(2L)).thenReturn(Optional.of(testStaffUser));
    }

    @Nested
    @DisplayName("createPlan Tests")
    class CreatePlanTests {

        @Test
        @DisplayName("Should create plan successfully with center")
        void createPlan_Success() {
            // Given
            mockCurrentUser();
            VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                    .vehicleId(1L)
                    .plannedDate(LocalDate.now().plusDays(7))
                    .centerId(1L)
                    .build();

            testPlan.setCenter(testCenter);
            when(vehicleRepository.findByIdAndUser(1L, testUser)).thenReturn(Optional.of(testVehicle));
            // Mock for premium check - return this vehicle as the first vehicle
            when(vehicleRepository.findFirstByUserOrderByCreatedAtAsc(testUser)).thenReturn(Optional.of(testVehicle));
            when(registrationCenterRepository.findById(1L)).thenReturn(Optional.of(testCenter));
            when(planRepository.save(any(VehicleRegistrationPlan.class))).thenReturn(testPlan);

            // When
            VehicleRegistrationPlanResponse response = planService.createPlan(request);

            // Then
            assertThat(response).isNotNull();
            assertThat(response.getVehicle().getId()).isEqualTo(1L);
            assertThat(response.getVehicle().getPlateNumber()).isEqualTo("30A-12345");
            assertThat(response.getStatus()).isEqualTo("PENDING");
            assertThat(response.getCenter().getId()).isEqualTo(1L);
            assertThat(response.getCenter().getName()).isEqualTo("Trung tâm đăng kiểm 1");
            verify(planRepository, times(1)).save(any(VehicleRegistrationPlan.class));
            verify(registrationCenterRepository, times(1)).findById(1L);
        }

        @Test
        @DisplayName("Should throw exception when center not found")
        void createPlan_CenterNotFound() {
            // Given
            mockCurrentUser();
            VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                    .vehicleId(1L)
                    .plannedDate(LocalDate.now().plusDays(7))
                    .centerId(999L)
                    .build();

            when(vehicleRepository.findByIdAndUser(1L, testUser)).thenReturn(Optional.of(testVehicle));
            when(vehicleRepository.findFirstByUserOrderByCreatedAtAsc(testUser)).thenReturn(Optional.of(testVehicle));
            when(registrationCenterRepository.findById(999L)).thenReturn(Optional.empty());

            // When/Then
            assertThatThrownBy(() -> planService.createPlan(request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.CENTER_NOT_FOUND.getCode());
        }

        @Test
        @DisplayName("Should throw exception when vehicle not found")
        void createPlan_VehicleNotFound() {
            // Given
            mockCurrentUser();
            VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                    .vehicleId(999L)
                    .plannedDate(LocalDate.now().plusDays(7))
                    .build();

            when(vehicleRepository.findByIdAndUser(999L, testUser)).thenReturn(Optional.empty());

            // When/Then
            assertThatThrownBy(() -> planService.createPlan(request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.VEHICLE_NOT_FOUND.getCode());
        }

        @Test
        @DisplayName("Should throw exception when user not found")
        void createPlan_UserNotFound() {
            // Given
            when(authentication.getName()).thenReturn("999");
            when(userRepository.findById(999L)).thenReturn(Optional.empty());

            VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                    .vehicleId(1L)
                    .plannedDate(LocalDate.now().plusDays(7))
                    .build();

            // When/Then
            assertThatThrownBy(() -> planService.createPlan(request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.USER_NOT_FOUND.getCode());
        }
    }

    @Nested
    @DisplayName("getUserPlans Tests")
    class GetUserPlansTests {

        @Test
        @DisplayName("Should return user's plans")
        void getUserPlans_Success() {
            // Given
            mockCurrentUser();
            List<VehicleRegistrationPlan> plans = Arrays.asList(testPlan);
            when(planRepository.findByUserOrderByCreatedAtDesc(testUser)).thenReturn(plans);

            // When
            List<VehicleRegistrationPlanResponse> response = planService.getUserPlans();

            // Then
            assertThat(response).hasSize(1);
            assertThat(response.get(0).getId()).isEqualTo(1L);
            assertThat(response.get(0).getVehicle().getPlateNumber()).isEqualTo("30A-12345");
        }

        @Test
        @DisplayName("Should return empty list when no plans")
        void getUserPlans_Empty() {
            // Given
            mockCurrentUser();
            when(planRepository.findByUserOrderByCreatedAtDesc(testUser)).thenReturn(List.of());

            // When
            List<VehicleRegistrationPlanResponse> response = planService.getUserPlans();

            // Then
            assertThat(response).isEmpty();
        }
    }

    @Nested
    @DisplayName("getPlanById Tests")
    class GetPlanByIdTests {

        @Test
        @DisplayName("Should return plan by id for owner")
        void getPlanById_Success() {
            // Given
            mockCurrentUser();
            when(planRepository.findByIdAndUser(1L, testUser)).thenReturn(Optional.of(testPlan));

            // When
            VehicleRegistrationPlanResponse response = planService.getPlanById(1L);

            // Then
            assertThat(response).isNotNull();
            assertThat(response.getId()).isEqualTo(1L);
            assertThat(response.getVehicle().getId()).isEqualTo(1L);
        }

        @Test
        @DisplayName("Should throw exception when plan not found")
        void getPlanById_NotFound() {
            // Given
            mockCurrentUser();
            when(planRepository.findByIdAndUser(999L, testUser)).thenReturn(Optional.empty());

            // When/Then
            assertThatThrownBy(() -> planService.getPlanById(999L))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.PLAN_NOT_FOUND.getCode());
        }
    }

    @Nested
    @DisplayName("searchPlans Tests")
    class SearchPlansTests {

        @Test
        @DisplayName("Should search plans with filters")
        void searchPlans_WithFilters() {
            // Given
            Pageable pageable = PageRequest.of(0, 10);
            Page<VehicleRegistrationPlan> planPage = new PageImpl<>(List.of(testPlan));
            when(planRepository.searchPlans(any(), anyBoolean(), any(), any(), any(), any(), any()))
                    .thenReturn(planPage);

            // When
            Page<VehicleRegistrationPlanResponse> response = planService.searchPlans(
                    null, true, null, "30A", null, null, pageable);

            // Then
            assertThat(response.getContent()).hasSize(1);
            assertThat(response.getTotalElements()).isEqualTo(1);
        }

        @Test
        @DisplayName("Should search pending plans only")
        void searchPlans_PendingOnly() {
            // Given
            Pageable pageable = PageRequest.of(0, 10);
            Page<VehicleRegistrationPlan> planPage = new PageImpl<>(List.of(testPlan));
            when(planRepository.searchPlans(null, true, null, null, null, null, pageable))
                    .thenReturn(planPage);

            // When
            Page<VehicleRegistrationPlanResponse> response = planService.searchPlans(
                    null, true, null, null, null, null, pageable);

            // Then
            assertThat(response.getContent()).hasSize(1);
            verify(planRepository).searchPlans(null, true, null, null, null, null, pageable);
        }
    }

    @Nested
    @DisplayName("searchPlansForStaff Tests")
    class SearchPlansForStaffTests {

        @Test
        @DisplayName("Should search plans for staff's center")
        void searchPlansForStaff_Success() {
            // Given
            mockCurrentStaffUser();
            Pageable pageable = PageRequest.of(0, 10);
            Page<VehicleRegistrationPlan> planPage = new PageImpl<>(List.of(testPlan));
            when(planRepository.searchPlansByCenter(eq(1L), any(), anyBoolean(), any(), any(), any(), any()))
                    .thenReturn(planPage);

            // When
            Page<VehicleRegistrationPlanResponse> response = planService.searchPlansForStaff(
                    null, true, null, null, null, pageable);

            // Then
            assertThat(response.getContent()).hasSize(1);
            verify(planRepository).searchPlansByCenter(eq(1L), any(), anyBoolean(), any(), any(), any(), any());
        }

        @Test
        @DisplayName("Should throw exception when staff has no center configured")
        void searchPlansForStaff_NoCenterConfigured() {
            // Given
            mockCurrentStaffUser();
            testStaffProfile.setRegistrationCenter(null); // No center configured

            // When/Then
            assertThatThrownBy(() -> planService.searchPlansForStaff(
                    null, false, null, null, null, PageRequest.of(0, 10)))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.STAFF_CENTER_NOT_CONFIGURED.getCode());
        }

        @Test
        @DisplayName("Should filter by pending only")
        void searchPlansForStaff_PendingOnly() {
            // Given
            mockCurrentStaffUser();
            Pageable pageable = PageRequest.of(0, 10);
            Page<VehicleRegistrationPlan> planPage = new PageImpl<>(List.of(testPlan));
            when(planRepository.searchPlansByCenter(1L, null, true, null, null, null, pageable))
                    .thenReturn(planPage);

            // When
            Page<VehicleRegistrationPlanResponse> response = planService.searchPlansForStaff(
                    null, true, null, null, null, pageable);

            // Then
            assertThat(response.getContent()).hasSize(1);
        }
    }

    @Nested
    @DisplayName("moderatePlanAsStaff Tests")
    class ModeratePlanAsStaffTests {

        @Test
        @DisplayName("Should accept plan as staff successfully")
        void moderatePlanAsStaff_Accept_Success() {
            // Given
            mockCurrentStaffUser();
            VehicleRegistrationPlanModeratorRequest request = VehicleRegistrationPlanModeratorRequest.builder()
                    .accept(true)
                    .note("Approved by staff")
                    .build();

            when(planRepository.findById(1L)).thenReturn(Optional.of(testPlan));
            when(planRepository.save(any(VehicleRegistrationPlan.class))).thenAnswer(invocation -> {
                VehicleRegistrationPlan saved = invocation.getArgument(0);
                saved.setStatus(VehicleRegistrationPlanStatus.ACCEPTED);
                return saved;
            });

            // When
            VehicleRegistrationPlanResponse response = planService.moderatePlanAsStaff(1L, request);

            // Then
            assertThat(response).isNotNull();
            assertThat(response.getStatus()).isEqualTo("ACCEPTED");
        }

        @Test
        @DisplayName("Should throw exception when center mismatch")
        void moderatePlanAsStaff_CenterMismatch() {
            // Given
            mockCurrentStaffUser();
            testPlan.setCenter(otherCenter); // Different center

            VehicleRegistrationPlanModeratorRequest request = VehicleRegistrationPlanModeratorRequest.builder()
                    .accept(true)
                    .build();

            when(planRepository.findById(1L)).thenReturn(Optional.of(testPlan));

            // When/Then
            assertThatThrownBy(() -> planService.moderatePlanAsStaff(1L, request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.STAFF_CENTER_MISMATCH.getCode());
        }

        @Test
        @DisplayName("Should throw exception when plan has no center")
        void moderatePlanAsStaff_NullCenter() {
            // Given
            mockCurrentStaffUser();
            testPlan.setCenter(null); // No center

            VehicleRegistrationPlanModeratorRequest request = VehicleRegistrationPlanModeratorRequest.builder()
                    .accept(true)
                    .build();

            when(planRepository.findById(1L)).thenReturn(Optional.of(testPlan));

            // When/Then
            assertThatThrownBy(() -> planService.moderatePlanAsStaff(1L, request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.STAFF_CENTER_MISMATCH.getCode());
        }

        @Test
        @DisplayName("Should reject plan as staff with note")
        void moderatePlanAsStaff_Reject_Success() {
            // Given
            mockCurrentStaffUser();
            VehicleRegistrationPlanModeratorRequest request = VehicleRegistrationPlanModeratorRequest.builder()
                    .accept(false)
                    .note("Hồ sơ không đầy đủ")
                    .build();

            when(planRepository.findById(1L)).thenReturn(Optional.of(testPlan));
            when(planRepository.save(any(VehicleRegistrationPlan.class))).thenAnswer(invocation -> {
                VehicleRegistrationPlan saved = invocation.getArgument(0);
                saved.setStatus(VehicleRegistrationPlanStatus.REJECTED);
                saved.setNote("Hồ sơ không đầy đủ");
                return saved;
            });

            // When
            VehicleRegistrationPlanResponse response = planService.moderatePlanAsStaff(1L, request);

            // Then
            assertThat(response.getStatus()).isEqualTo("REJECTED");
            assertThat(response.getNote()).isEqualTo("Hồ sơ không đầy đủ");
        }

        @Test
        @DisplayName("Should throw exception when rejecting without note")
        void moderatePlanAsStaff_Reject_RequiresNote() {
            // Given
            mockCurrentStaffUser();
            VehicleRegistrationPlanModeratorRequest request = VehicleRegistrationPlanModeratorRequest.builder()
                    .accept(false)
                    .note(null)
                    .build();

            when(planRepository.findById(1L)).thenReturn(Optional.of(testPlan));

            // When/Then
            assertThatThrownBy(() -> planService.moderatePlanAsStaff(1L, request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.PLAN_REJECTION_NOTE_REQUIRED.getCode());
        }
    }

    @Nested
    @DisplayName("getPlanDetailForStaff Tests")
    class GetPlanDetailForStaffTests {

        @Test
        @DisplayName("Should return plan detail with vehicle, insurance, and registration")
        void getPlanDetailForStaff_Success() {
            // Given
            mockCurrentStaffUser();
            when(planRepository.findById(1L)).thenReturn(Optional.of(testPlan));
            when(vehicleInsuranceRepository.findFirstByVehicleIdOrderByIssueDateDesc(1L))
                    .thenReturn(Optional.of(testInsurance));
            when(vehicleRegistrationRepository.findFirstByVehicleIdOrderByRegistrationDateDesc(1L))
                    .thenReturn(Optional.of(testRegistration));

            // When
            VehicleRegistrationPlanResponse response = planService.getPlanDetailForStaff(1L);

            // Then
            assertThat(response).isNotNull();
            assertThat(response.getPlannedDate()).isNotNull();
            // User info
            assertThat(response.getUser()).isNotNull();
            assertThat(response.getUser().getEmail()).isEqualTo("test@example.com");
            // Vehicle info
            assertThat(response.getVehicle()).isNotNull();
            assertThat(response.getVehicle().getPlateNumber()).isEqualTo("30A-12345");
            assertThat(response.getVehicle().getVehicleType()).isEqualTo("CAR");
            assertThat(response.getVehicle().getManufactureYear()).isEqualTo(2020);
            // Insurance info
            assertThat(response.getLatestInsurance()).isNotNull();
            assertThat(response.getLatestInsurance().getIssueDate()).isNotNull();
            assertThat(response.getLatestInsurance().getIsValid()).isNotNull();
            // Registration info
            assertThat(response.getLatestRegistration()).isNotNull();
            assertThat(response.getLatestRegistration().getRegistrationDate()).isNotNull();
            assertThat(response.getLatestRegistration().getIsValid()).isNotNull();
        }

        @Test
        @DisplayName("Should return plan detail without insurance")
        void getPlanDetailForStaff_NoInsurance() {
            // Given
            mockCurrentStaffUser();
            when(planRepository.findById(1L)).thenReturn(Optional.of(testPlan));
            when(vehicleInsuranceRepository.findFirstByVehicleIdOrderByIssueDateDesc(1L))
                    .thenReturn(Optional.empty());
            when(vehicleRegistrationRepository.findFirstByVehicleIdOrderByRegistrationDateDesc(1L))
                    .thenReturn(Optional.of(testRegistration));

            // When
            VehicleRegistrationPlanResponse response = planService.getPlanDetailForStaff(1L);

            // Then
            assertThat(response).isNotNull();
            assertThat(response.getLatestInsurance()).isNull();
            assertThat(response.getLatestRegistration()).isNotNull();
        }

        @Test
        @DisplayName("Should return plan detail without registration")
        void getPlanDetailForStaff_NoRegistration() {
            // Given
            mockCurrentStaffUser();
            when(planRepository.findById(1L)).thenReturn(Optional.of(testPlan));
            when(vehicleInsuranceRepository.findFirstByVehicleIdOrderByIssueDateDesc(1L))
                    .thenReturn(Optional.of(testInsurance));
            when(vehicleRegistrationRepository.findFirstByVehicleIdOrderByRegistrationDateDesc(1L))
                    .thenReturn(Optional.empty());

            // When
            VehicleRegistrationPlanResponse response = planService.getPlanDetailForStaff(1L);

            // Then
            assertThat(response).isNotNull();
            assertThat(response.getLatestInsurance()).isNotNull();
            assertThat(response.getLatestRegistration()).isNull();
        }

        @Test
        @DisplayName("Should throw exception when center mismatch")
        void getPlanDetailForStaff_CenterMismatch() {
            // Given
            mockCurrentStaffUser();
            testPlan.setCenter(otherCenter); // Different center
            when(planRepository.findById(1L)).thenReturn(Optional.of(testPlan));

            // When/Then
            assertThatThrownBy(() -> planService.getPlanDetailForStaff(1L))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.STAFF_CENTER_MISMATCH.getCode());
        }

        @Test
        @DisplayName("Should throw exception when staff has no center")
        void getPlanDetailForStaff_NoCenterConfigured() {
            // Given
            mockCurrentStaffUser();
            testStaffProfile.setRegistrationCenter(null); // No center

            // When/Then
            assertThatThrownBy(() -> planService.getPlanDetailForStaff(1L))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.STAFF_CENTER_NOT_CONFIGURED.getCode());
        }
    }
}
