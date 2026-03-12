package vn.dktn.vts.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.MockedStatic;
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
import org.springframework.security.crypto.password.PasswordEncoder;
import vn.dktn.vts.dto.enterprise.*;
import vn.dktn.vts.entity.*;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.repository.*;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
class EnterpriseUserServiceTest {

    @Mock
    private UserRepository userRepository;
    @Mock
    private UserProfileRepository userProfileRepository;
    @Mock
    private RoleRepository roleRepository;
    @Mock
    private VehicleRepository vehicleRepository;
    @Mock
    private VehicleRegistrationInfoRepository vehicleRegistrationInfoRepository;
    @Mock
    private PasswordEncoder passwordEncoder;

    @InjectMocks
    private EnterpriseUserService enterpriseUserService;

    private User enterpriseUser;
    private User managedUser;
    private Role enterpriseRole;
    private Role userRole;
    private UserProfile managedUserProfile;

    @BeforeEach
    void setUp() {
        enterpriseRole = new Role(Role.RoleName.ROLE_ENTERPRISE_USER);
        enterpriseRole.setId(5L);

        userRole = new Role(Role.RoleName.ROLE_USER);
        userRole.setId(1L);

        enterpriseUser = User.builder()
                .id(100L)
                .email("enterprise@test.com")
                .active(true)
                .role(enterpriseRole)
                .build();

        managedUserProfile = UserProfile.builder()
                .id(201L)
                .phone("0901234567")
                .fullName("Test User")
                .build();

        managedUser = User.builder()
                .id(200L)
                .email("managed@test.com")
                .active(true)
                .role(userRole)
                .managedBy(enterpriseUser)
                .userProfile(managedUserProfile)
                .build();
        managedUserProfile.setUser(managedUser);
    }

    private void mockSecurityContext() {
        Authentication authentication = mock(Authentication.class);
        SecurityContext securityContext = mock(SecurityContext.class);
        when(securityContext.getAuthentication()).thenReturn(authentication);
        when(authentication.getName()).thenReturn(String.valueOf(enterpriseUser.getId()));
        SecurityContextHolder.setContext(securityContext);
    }

    @Nested
    @DisplayName("getManagedUsers tests")
    class GetManagedUsersTests {

        @Test
        @DisplayName("Should return paginated managed users")
        void shouldReturnPaginatedManagedUsers() {
            mockSecurityContext();
            when(userRepository.findById(enterpriseUser.getId())).thenReturn(Optional.of(enterpriseUser));

            Pageable pageable = PageRequest.of(0, 10);
            Page<User> userPage = new PageImpl<>(List.of(managedUser), pageable, 1);
            when(userRepository.findByManagedById(enterpriseUser.getId(), pageable)).thenReturn(userPage);
            when(vehicleRepository.countByUser(managedUser)).thenReturn(2L);

            Page<ManagedUserResponse> result = enterpriseUserService.getManagedUsers(pageable);

            assertThat(result.getContent()).hasSize(1);
            assertThat(result.getContent().get(0).getId()).isEqualTo(managedUser.getId());
            assertThat(result.getContent().get(0).getPhone()).isEqualTo(managedUserProfile.getPhone());
        }

        @Test
        @DisplayName("Should return all managed users without pagination")
        void shouldReturnAllManagedUsersWithoutPagination() {
            mockSecurityContext();
            when(userRepository.findById(enterpriseUser.getId())).thenReturn(Optional.of(enterpriseUser));
            when(userRepository.findByManagedById(enterpriseUser.getId())).thenReturn(List.of(managedUser));
            when(vehicleRepository.countByUser(managedUser)).thenReturn(1L);

            List<ManagedUserResponse> result = enterpriseUserService.getManagedUsers();

            assertThat(result).hasSize(1);
            assertThat(result.get(0).getId()).isEqualTo(managedUser.getId());
        }
    }

    @Nested
    @DisplayName("createManagedUser tests")
    class CreateManagedUserTests {

        @Test
        @DisplayName("Should create managed user successfully")
        void shouldCreateManagedUserSuccessfully() {
            mockSecurityContext();
            when(userRepository.findById(enterpriseUser.getId())).thenReturn(Optional.of(enterpriseUser));
            when(userRepository.existsByPhone("0909999888")).thenReturn(false);
            when(roleRepository.findByName(Role.RoleName.ROLE_USER)).thenReturn(Optional.of(userRole));
            when(passwordEncoder.encode(any())).thenReturn("encodedPassword");

            User savedUser = User.builder()
                    .id(300L)
                    .email("new@test.com")
                    .active(true)
                    .role(userRole)
                    .managedBy(enterpriseUser)
                    .build();
            when(userRepository.save(any(User.class))).thenReturn(savedUser);
            when(userProfileRepository.save(any(UserProfile.class))).thenAnswer(inv -> {
                UserProfile p = inv.getArgument(0);
                p.setId(301L);
                savedUser.setUserProfile(p);
                return p;
            });
            when(vehicleRepository.countByUser(any())).thenReturn(0L);

            ManagedUserCreateRequest request = ManagedUserCreateRequest.builder()
                    .phone("0909999888")
                    .email("new@test.com")
                    .fullName("New User")
                    .build();

            ManagedUserResponse result = enterpriseUserService.createManagedUser(request);

            assertThat(result.getId()).isEqualTo(300L);
            verify(userRepository).save(any(User.class));
            verify(userProfileRepository).save(any(UserProfile.class));
        }

        @Test
        @DisplayName("Should throw exception when phone exists")
        void shouldThrowExceptionWhenPhoneExists() {
            mockSecurityContext();
            when(userRepository.findById(enterpriseUser.getId())).thenReturn(Optional.of(enterpriseUser));
            when(userRepository.existsByPhone("0901234567")).thenReturn(true);

            ManagedUserCreateRequest request = ManagedUserCreateRequest.builder()
                    .phone("0901234567")
                    .build();

            assertThatThrownBy(() -> enterpriseUserService.createManagedUser(request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.PHONE_EXIST.getCode());
        }
    }

    @Nested
    @DisplayName("updateManagedUser tests")
    class UpdateManagedUserTests {

        @Test
        @DisplayName("Should update managed user successfully")
        void shouldUpdateManagedUserSuccessfully() {
            mockSecurityContext();
            when(userRepository.findById(enterpriseUser.getId())).thenReturn(Optional.of(enterpriseUser));
            when(userRepository.findById(managedUser.getId())).thenReturn(Optional.of(managedUser));
            when(userRepository.save(any(User.class))).thenReturn(managedUser);
            when(userProfileRepository.save(any(UserProfile.class))).thenReturn(managedUserProfile);
            when(vehicleRepository.countByUser(managedUser)).thenReturn(1L);

            ManagedUserUpdateRequest request = ManagedUserUpdateRequest.builder()
                    .fullName("Updated Name")
                    .build();

            ManagedUserResponse result = enterpriseUserService.updateManagedUser(managedUser.getId(), request);

            assertThat(result.getId()).isEqualTo(managedUser.getId());
            verify(userRepository).save(managedUser);
        }

        @Test
        @DisplayName("Should throw exception when user not managed")
        void shouldThrowExceptionWhenUserNotManaged() {
            mockSecurityContext();
            User otherEnterpriseUser = User.builder().id(999L).build();
            User unmanagedUser = User.builder()
                    .id(500L)
                    .managedBy(otherEnterpriseUser)
                    .build();

            when(userRepository.findById(enterpriseUser.getId())).thenReturn(Optional.of(enterpriseUser));
            when(userRepository.findById(500L)).thenReturn(Optional.of(unmanagedUser));

            ManagedUserUpdateRequest request = ManagedUserUpdateRequest.builder().build();

            assertThatThrownBy(() -> enterpriseUserService.updateManagedUser(500L, request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.USER_NOT_MANAGED.getCode());
        }
    }

    @Nested
    @DisplayName("Vehicle management tests")
    class VehicleManagementTests {

        private Vehicle enterpriseVehicle;

        @BeforeEach
        void setUp() {
            enterpriseVehicle = Vehicle.builder()
                    .id(1000L)
                    .plateNumber("51A-12345")
                    .user(managedUser)
                    .enterpriseOwner(enterpriseUser)
                    .build();
        }

        @Test
        @DisplayName("Should get enterprise vehicles")
        void shouldGetEnterpriseVehicles() {
            mockSecurityContext();
            when(userRepository.findById(enterpriseUser.getId())).thenReturn(Optional.of(enterpriseUser));
            when(vehicleRepository.findByEnterpriseOwnerId(enterpriseUser.getId()))
                    .thenReturn(List.of(enterpriseVehicle));

            List<EnterpriseVehicleResponse> result = enterpriseUserService.getEnterpriseVehicles();

            assertThat(result).hasSize(1);
            assertThat(result.get(0).getPlateNumber()).isEqualTo("51A-12345");
        }

        @Test
        @DisplayName("Should reassign vehicle to existing user")
        void shouldReassignVehicleToExistingUser() {
            mockSecurityContext();

            User newAssignee = User.builder()
                    .id(400L)
                    .managedBy(enterpriseUser)
                    .userProfile(UserProfile.builder().phone("0912345678").fullName("New Operator").build())
                    .build();

            when(userRepository.findById(enterpriseUser.getId())).thenReturn(Optional.of(enterpriseUser));
            when(vehicleRepository.findByIdAndEnterpriseOwnerId(1000L, enterpriseUser.getId()))
                    .thenReturn(Optional.of(enterpriseVehicle));
            when(userRepository.findById(400L)).thenReturn(Optional.of(newAssignee));
            when(vehicleRepository.save(any(Vehicle.class))).thenReturn(enterpriseVehicle);

            VehicleReassignRequest request = VehicleReassignRequest.builder()
                    .createNewUser(false)
                    .newUserId(400L)
                    .build();

            EnterpriseVehicleResponse result = enterpriseUserService.reassignVehicle(1000L, request);

            verify(vehicleRepository).save(enterpriseVehicle);
            assertThat(enterpriseVehicle.getUser()).isEqualTo(newAssignee);
        }

        @Test
        @DisplayName("Should throw exception when vehicle not owned")
        void shouldThrowExceptionWhenVehicleNotOwned() {
            mockSecurityContext();
            when(userRepository.findById(enterpriseUser.getId())).thenReturn(Optional.of(enterpriseUser));
            when(vehicleRepository.findByIdAndEnterpriseOwnerId(999L, enterpriseUser.getId()))
                    .thenReturn(Optional.empty());

            VehicleReassignRequest request = VehicleReassignRequest.builder()
                    .newUserId(400L)
                    .build();

            assertThatThrownBy(() -> enterpriseUserService.reassignVehicle(999L, request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.VEHICLE_NOT_OWNED.getCode());
        }

        @Test
        @DisplayName("Should create enterprise vehicle with brand and model")
        void shouldCreateEnterpriseVehicleWithBrandAndModel() {
            mockSecurityContext();
            when(userRepository.findById(enterpriseUser.getId())).thenReturn(Optional.of(enterpriseUser));
            when(userRepository.findById(managedUser.getId())).thenReturn(Optional.of(managedUser));
            when(vehicleRepository.existsByPlateNumber("51B-99999")).thenReturn(false);

            Vehicle savedVehicle = Vehicle.builder()
                    .id(2000L)
                    .plateNumber("51B-99999")
                    .user(managedUser)
                    .enterpriseOwner(enterpriseUser)
                    .brand("Toyota")
                    .model("Camry")
                    .build();
            when(vehicleRepository.save(any(Vehicle.class))).thenReturn(savedVehicle);

            EnterpriseVehicleCreateRequest request = EnterpriseVehicleCreateRequest.builder()
                    .userId(managedUser.getId())
                    .plateNumber("51B-99999")
                    .vehicleType(vn.dktn.vts.enums.LicenseType.CAR)
                    .brand("Toyota")
                    .model("Camry")
                    .manufactureYear(2023)
                    .color("White")
                    .build();

            EnterpriseVehicleResponse result = enterpriseUserService.createEnterpriseVehicle(request);

            assertThat(result.getBrand()).isEqualTo("Toyota");
            assertThat(result.getModel()).isEqualTo("Camry");
            assertThat(result.getPlateNumber()).isEqualTo("51B-99999");
            verify(vehicleRepository).save(any(Vehicle.class));
        }
    }

    @Nested
    @DisplayName("Authorization tests")
    class AuthorizationTests {

        @Test
        @DisplayName("Should throw exception when user is not enterprise user")
        void shouldThrowExceptionWhenNotEnterpriseUser() {
            User regularUser = User.builder()
                    .id(50L)
                    .role(userRole)
                    .build();

            Authentication authentication = mock(Authentication.class);
            SecurityContext securityContext = mock(SecurityContext.class);
            when(securityContext.getAuthentication()).thenReturn(authentication);
            when(authentication.getName()).thenReturn("50");
            SecurityContextHolder.setContext(securityContext);

            when(userRepository.findById(50L)).thenReturn(Optional.of(regularUser));

            assertThatThrownBy(() -> enterpriseUserService.getManagedUsers())
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.ENTERPRISE_USER_REQUIRED.getCode());
        }
    }
}
