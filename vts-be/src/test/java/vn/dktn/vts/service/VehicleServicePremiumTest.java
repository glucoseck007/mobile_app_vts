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
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import vn.dktn.vts.dto.vehicle.VehicleRequest;
import vn.dktn.vts.dto.vehicle.VehicleResponse;
import vn.dktn.vts.entity.Role;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.Vehicle;
import vn.dktn.vts.enums.LicenseType;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.repository.*;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
@DisplayName("VehicleService Premium Feature Tests")
class VehicleServicePremiumTest {

    @Mock
    private VehicleRepository vehicleRepository;

    @Mock
    private UserRepository userRepository;

    @Mock
    private VehicleInsuranceRepository vehicleInsuranceRepository;

    @Mock
    private VehicleRegistrationRepository vehicleRegistrationRepository;

    @Mock
    private VehicleMaintenanceRepository vehicleMaintenanceRepository;

    @Mock
    private RegistrationCenterRepository registrationCenterRepository;

    @Mock
    private S3FileStorageService s3FileStorageService;

    @Mock
    private S3PresignService s3PresignService;

    @Mock
    private VehicleRegistrationPlanService planService;

    @Mock
    private SecurityContext securityContext;

    @Mock
    private Authentication authentication;

    @InjectMocks
    private VehicleService vehicleService;

    private User freeUser;
    private User premiumUser;
    private Role testRole;
    private Vehicle firstVehicle;
    private Vehicle secondVehicle;

    @BeforeEach
    void setUp() {
        testRole = new Role();
        testRole.setId(1L);
        testRole.setName(Role.RoleName.ROLE_USER);

        // Free user (no premium)
        freeUser = User.builder()
                .id(1L)
                .email("free@example.com")
                .passwordHash("hashedPassword")
                .active(true)
                .role(testRole)
                .premiumExpiryDate(null)
                .build();

        // Premium user (premium until future date)
        premiumUser = User.builder()
                .id(2L)
                .email("premium@example.com")
                .passwordHash("hashedPassword")
                .active(true)
                .role(testRole)
                .premiumExpiryDate(LocalDateTime.now().plusDays(30))
                .build();

        // First vehicle (oldest)
        firstVehicle = Vehicle.builder()
                .id(1L)
                .user(freeUser)
                .plateNumber("30A-11111")
                .vehicleType(LicenseType.CAR)
                .createdAt(LocalDateTime.now().minusDays(10))
                .build();

        // Second vehicle (newer)
        secondVehicle = Vehicle.builder()
                .id(2L)
                .user(freeUser)
                .plateNumber("30A-22222")
                .vehicleType(LicenseType.MOTORBIKE)
                .createdAt(LocalDateTime.now().minusDays(5))
                .build();

        // Set up security context
        when(authentication.getName()).thenReturn("1");
        when(securityContext.getAuthentication()).thenReturn(authentication);
        SecurityContextHolder.setContext(securityContext);
    }

    private void setupMocksForUser(User user) {
        when(authentication.getName()).thenReturn(user.getId().toString());
        when(userRepository.findById(user.getId())).thenReturn(Optional.of(user));
    }

    @Nested
    @DisplayName("createVehicle Tests")
    class CreateVehicleTests {

        @Test
        @DisplayName("Free user can create first vehicle")
        void createVehicle_freeUser_firstVehicle_shouldSucceed() {
            setupMocksForUser(freeUser);
            when(vehicleRepository.countByUser(freeUser)).thenReturn(0L);
            when(vehicleRepository.existsByPlateNumber(any())).thenReturn(false);
            when(vehicleRepository.save(any(Vehicle.class))).thenAnswer(i -> {
                Vehicle v = i.getArgument(0);
                v.setId(1L);
                return v;
            });
            when(vehicleInsuranceRepository.save(any())).thenReturn(null);
            when(vehicleRegistrationRepository.save(any())).thenReturn(null);
            when(vehicleMaintenanceRepository.save(any())).thenReturn(null);

            VehicleRequest request = new VehicleRequest();
            request.setPlateNumber("30A-33333");
            request.setVehicleType(LicenseType.CAR);

            VehicleResponse response = vehicleService.createVehicle(request);

            assertThat(response).isNotNull();
            verify(vehicleRepository).save(any(Vehicle.class));
        }

        @Test
        @DisplayName("Free user blocked from creating second vehicle")
        void createVehicle_freeUser_secondVehicle_shouldThrowException() {
            setupMocksForUser(freeUser);
            when(vehicleRepository.countByUser(freeUser)).thenReturn(1L);

            VehicleRequest request = new VehicleRequest();
            request.setPlateNumber("30A-44444");
            request.setVehicleType(LicenseType.CAR);

            assertThatThrownBy(() -> vehicleService.createVehicle(request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.VEHICLE_LIMIT_EXCEEDED.getCode());

            verify(vehicleRepository, never()).save(any(Vehicle.class));
        }

        @Test
        @DisplayName("Premium user can create multiple vehicles")
        void createVehicle_premiumUser_multipleVehicles_shouldSucceed() {
            setupMocksForUser(premiumUser);
            when(vehicleRepository.countByUser(premiumUser)).thenReturn(5L);
            when(vehicleRepository.existsByPlateNumber(any())).thenReturn(false);
            when(vehicleRepository.save(any(Vehicle.class))).thenAnswer(i -> {
                Vehicle v = i.getArgument(0);
                v.setId(10L);
                return v;
            });
            when(vehicleInsuranceRepository.save(any())).thenReturn(null);
            when(vehicleRegistrationRepository.save(any())).thenReturn(null);
            when(vehicleMaintenanceRepository.save(any())).thenReturn(null);

            VehicleRequest request = new VehicleRequest();
            request.setPlateNumber("30A-55555");
            request.setVehicleType(LicenseType.CAR);

            VehicleResponse response = vehicleService.createVehicle(request);

            assertThat(response).isNotNull();
            verify(vehicleRepository).save(any(Vehicle.class));
        }
    }

    @Nested
    @DisplayName("getVehicleById Tests")
    class GetVehicleByIdTests {

        @Test
        @DisplayName("Free user can access first vehicle")
        void getVehicleById_freeUser_firstVehicle_shouldSucceed() {
            setupMocksForUser(freeUser);
            when(vehicleRepository.findByIdAndUser(1L, freeUser)).thenReturn(Optional.of(firstVehicle));
            when(vehicleRepository.findFirstByUserOrderByCreatedAtAsc(freeUser)).thenReturn(Optional.of(firstVehicle));
            when(vehicleRegistrationRepository.findByVehicleId(1L)).thenReturn(List.of());
            when(vehicleInsuranceRepository.findByVehicleId(1L)).thenReturn(List.of());
            when(vehicleMaintenanceRepository.findByVehicleId(1L)).thenReturn(List.of());

            VehicleResponse response = vehicleService.getVehicleById(1L);

            assertThat(response).isNotNull();
            assertThat(response.getId()).isEqualTo(1L);
        }

        @Test
        @DisplayName("Free user blocked from accessing second vehicle")
        void getVehicleById_freeUser_secondVehicle_shouldThrowException() {
            setupMocksForUser(freeUser);
            when(vehicleRepository.findByIdAndUser(2L, freeUser)).thenReturn(Optional.of(secondVehicle));
            when(vehicleRepository.findFirstByUserOrderByCreatedAtAsc(freeUser)).thenReturn(Optional.of(firstVehicle));

            assertThatThrownBy(() -> vehicleService.getVehicleById(2L))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.VEHICLE_NOT_ACCESSIBLE.getCode());
        }

        @Test
        @DisplayName("Premium user can access any vehicle")
        void getVehicleById_premiumUser_anyVehicle_shouldSucceed() {
            setupMocksForUser(premiumUser);
            secondVehicle.setUser(premiumUser);
            when(vehicleRepository.findByIdAndUser(2L, premiumUser)).thenReturn(Optional.of(secondVehicle));
            when(vehicleRegistrationRepository.findByVehicleId(2L)).thenReturn(List.of());
            when(vehicleInsuranceRepository.findByVehicleId(2L)).thenReturn(List.of());
            when(vehicleMaintenanceRepository.findByVehicleId(2L)).thenReturn(List.of());

            VehicleResponse response = vehicleService.getVehicleById(2L);

            assertThat(response).isNotNull();
            // Premium user should NOT call findFirstByUserOrderByCreatedAtAsc
            verify(vehicleRepository, never()).findFirstByUserOrderByCreatedAtAsc(any());
        }
    }

    @Nested
    @DisplayName("getUserVehicles Tests")
    class GetUserVehiclesTests {

        @Test
        @DisplayName("Free user should return only first vehicle")
        void getUserVehicles_freeUser_shouldReturnOnlyFirstVehicle() {
            setupMocksForUser(freeUser);
            when(vehicleRepository.findFirstByUserOrderByCreatedAtAsc(freeUser)).thenReturn(Optional.of(firstVehicle));
            when(vehicleRegistrationRepository.findByVehicleId(1L)).thenReturn(List.of());
            when(vehicleInsuranceRepository.findByVehicleId(1L)).thenReturn(List.of());
            when(vehicleMaintenanceRepository.findByVehicleId(1L)).thenReturn(List.of());

            List<VehicleResponse> vehicles = vehicleService.getUserVehicles();

            assertThat(vehicles).hasSize(1);
            assertThat(vehicles.get(0).getId()).isEqualTo(1L);
            verify(vehicleRepository, never()).findByUserOrderByCreatedAtDesc(any());
        }

        @Test
        @DisplayName("Premium user should return all vehicles")
        void getUserVehicles_premiumUser_shouldReturnAllVehicles() {
            setupMocksForUser(premiumUser);
            Vehicle v1 = Vehicle.builder().id(1L).user(premiumUser).plateNumber("30A-11111")
                    .vehicleType(LicenseType.CAR).createdAt(LocalDateTime.now()).build();
            Vehicle v2 = Vehicle.builder().id(2L).user(premiumUser).plateNumber("30A-22222")
                    .vehicleType(LicenseType.CAR).createdAt(LocalDateTime.now()).build();
            when(vehicleRepository.findByUserOrderByCreatedAtDesc(premiumUser)).thenReturn(List.of(v1, v2));
            when(vehicleRegistrationRepository.findByVehicleId(any())).thenReturn(List.of());
            when(vehicleInsuranceRepository.findByVehicleId(any())).thenReturn(List.of());
            when(vehicleMaintenanceRepository.findByVehicleId(any())).thenReturn(List.of());

            List<VehicleResponse> vehicles = vehicleService.getUserVehicles();

            assertThat(vehicles).hasSize(2);
            verify(vehicleRepository).findByUserOrderByCreatedAtDesc(premiumUser);
            verify(vehicleRepository, never()).findFirstByUserOrderByCreatedAtAsc(any());
        }
    }

    @Nested
    @DisplayName("updateVehicle Tests")
    class UpdateVehicleTests {

        @Test
        @DisplayName("Free user blocked from updating non-first vehicle")
        void updateVehicle_freeUser_nonFirstVehicle_shouldThrowException() {
            setupMocksForUser(freeUser);
            when(vehicleRepository.findByIdAndUser(2L, freeUser)).thenReturn(Optional.of(secondVehicle));
            when(vehicleRepository.findFirstByUserOrderByCreatedAtAsc(freeUser)).thenReturn(Optional.of(firstVehicle));

            VehicleRequest request = new VehicleRequest();
            request.setPlateNumber("30A-99999");
            request.setVehicleType(LicenseType.CAR);

            assertThatThrownBy(() -> vehicleService.updateVehicle(2L, request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.VEHICLE_NOT_ACCESSIBLE.getCode());
        }
    }

    @Nested
    @DisplayName("deleteVehicle Tests")
    class DeleteVehicleTests {

        @Test
        @DisplayName("Free user blocked from deleting non-first vehicle")
        void deleteVehicle_freeUser_nonFirstVehicle_shouldThrowException() {
            setupMocksForUser(freeUser);
            when(vehicleRepository.findByIdAndUser(2L, freeUser)).thenReturn(Optional.of(secondVehicle));
            when(vehicleRepository.findFirstByUserOrderByCreatedAtAsc(freeUser)).thenReturn(Optional.of(firstVehicle));

            assertThatThrownBy(() -> vehicleService.deleteVehicle(2L))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.VEHICLE_NOT_ACCESSIBLE.getCode());

            verify(vehicleRepository, never()).delete(any(Vehicle.class));
        }
    }

    @Nested
    @DisplayName("Expired Premium Tests")
    class ExpiredPremiumTests {

        @Test
        @DisplayName("Expired premium user should only access first vehicle")
        void expiredPremiumUser_shouldOnlyAccessFirstVehicle() {
            // User with expired premium
            User expiredPremiumUser = User.builder()
                    .id(3L)
                    .email("expired@example.com")
                    .passwordHash("hashedPassword")
                    .active(true)
                    .role(testRole)
                    .premiumExpiryDate(LocalDateTime.now().minusDays(5))
                    .build();

            Vehicle expiredUserVehicle1 = Vehicle.builder()
                    .id(10L).user(expiredPremiumUser).plateNumber("30A-10101")
                    .vehicleType(LicenseType.CAR).createdAt(LocalDateTime.now().minusDays(20)).build();
            Vehicle expiredUserVehicle2 = Vehicle.builder()
                    .id(11L).user(expiredPremiumUser).plateNumber("30A-11111")
                    .vehicleType(LicenseType.CAR).createdAt(LocalDateTime.now().minusDays(10)).build();

            setupMocksForUser(expiredPremiumUser);
            when(vehicleRepository.findByIdAndUser(11L, expiredPremiumUser))
                    .thenReturn(Optional.of(expiredUserVehicle2));
            when(vehicleRepository.findFirstByUserOrderByCreatedAtAsc(expiredPremiumUser))
                    .thenReturn(Optional.of(expiredUserVehicle1));

            assertThatThrownBy(() -> vehicleService.getVehicleById(11L))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.VEHICLE_NOT_ACCESSIBLE.getCode());
        }
    }
}
