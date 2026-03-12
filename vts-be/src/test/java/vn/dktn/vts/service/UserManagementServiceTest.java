package vn.dktn.vts.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.crypto.password.PasswordEncoder;
import vn.dktn.vts.dto.user.UserResponse;
import vn.dktn.vts.entity.Role;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.UserProfile;
import vn.dktn.vts.repository.DriverLicenseRepository;
import vn.dktn.vts.repository.RegistrationCenterRepository;
import vn.dktn.vts.repository.RoleRepository;
import vn.dktn.vts.repository.UserProfileRepository;
import vn.dktn.vts.repository.UserRepository;

import java.time.LocalDateTime;
import java.util.Collections;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("UserManagementService Tests")
class UserManagementServiceTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private UserProfileRepository userProfileRepository;

    @Mock
    private RoleRepository roleRepository;

    @Mock
    private PasswordEncoder passwordEncoder;

    @Mock
    private RegistrationCenterRepository registrationCenterRepository;

    @Mock
    private DriverLicenseRepository driverLicenseRepository;

    @InjectMocks
    private UserManagementService userManagementService;

    private User testUser;
    private Role testRole;
    private UserProfile testProfile;

    @BeforeEach
    void setUp() {
        testRole = new Role();
        testRole.setId(1L);
        testRole.setName(Role.RoleName.ROLE_USER);

        testUser = User.builder()
                .id(1L)
                .email("test@example.com")
                .passwordHash("hashedPassword")
                .active(true)
                .role(testRole)
                .premiumExpiryDate(null)
                .build();

        testProfile = UserProfile.builder()
                .id(1L)
                .user(testUser)
                .username("testuser")
                .phone("0123456789")
                .fullName("Test User")
                .build();
    }

    @Nested
    @DisplayName("getUserById Premium Info Tests")
    class GetUserByIdPremiumInfoTests {

        @Test
        @DisplayName("Should return isPremium=false for non-premium user")
        void shouldReturnFalseForNonPremiumUser() {
            testUser.setPremiumExpiryDate(null);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(userProfileRepository.findByUser(testUser)).thenReturn(Optional.empty());

            UserResponse response = userManagementService.getUserById(1L);

            assertNotNull(response);
            assertFalse(response.getIsPremium());
            assertNull(response.getPremiumExpiryDate());
            assertEquals(0L, response.getRemainingPremiumDays());
        }

        @Test
        @DisplayName("Should return isPremium=true for active premium user")
        void shouldReturnTrueForActivePremiumUser() {
            LocalDateTime expiryDate = LocalDateTime.now().plusDays(30);
            testUser.setPremiumExpiryDate(expiryDate);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(userProfileRepository.findByUser(testUser)).thenReturn(Optional.empty());

            UserResponse response = userManagementService.getUserById(1L);

            assertNotNull(response);
            assertTrue(response.getIsPremium());
            assertEquals(expiryDate, response.getPremiumExpiryDate());
            assertTrue(response.getRemainingPremiumDays() >= 29 && response.getRemainingPremiumDays() <= 30);
        }

        @Test
        @DisplayName("Should return isPremium=false for expired premium user")
        void shouldReturnFalseForExpiredPremiumUser() {
            LocalDateTime expiredDate = LocalDateTime.now().minusDays(5);
            testUser.setPremiumExpiryDate(expiredDate);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(userProfileRepository.findByUser(testUser)).thenReturn(Optional.empty());

            UserResponse response = userManagementService.getUserById(1L);

            assertNotNull(response);
            assertFalse(response.getIsPremium());
            assertEquals(expiredDate, response.getPremiumExpiryDate());
            assertEquals(0L, response.getRemainingPremiumDays());
        }

        @Test
        @DisplayName("Should include user profile with premium info")
        void shouldIncludeUserProfileWithPremiumInfo() {
            LocalDateTime expiryDate = LocalDateTime.now().plusDays(15);
            testUser.setPremiumExpiryDate(expiryDate);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(userProfileRepository.findByUser(testUser)).thenReturn(Optional.of(testProfile));
            when(driverLicenseRepository.findByUserProfileId(testProfile.getId())).thenReturn(Collections.emptyList());

            UserResponse response = userManagementService.getUserById(1L);

            assertNotNull(response);
            assertEquals("testuser", response.getUsername());
            assertEquals("Test User", response.getFullName());
            assertTrue(response.getIsPremium());
            assertEquals(expiryDate, response.getPremiumExpiryDate());
            assertTrue(response.getRemainingPremiumDays() >= 14 && response.getRemainingPremiumDays() <= 15);
        }
    }

    @Nested
    @DisplayName("RemainingPremiumDays Calculation Tests")
    class RemainingPremiumDaysTests {

        @Test
        @DisplayName("Should calculate correct remaining days for 1 day premium")
        void shouldCalculateOneDayRemaining() {
            testUser.setPremiumExpiryDate(LocalDateTime.now().plusDays(1));
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(userProfileRepository.findByUser(testUser)).thenReturn(Optional.empty());

            UserResponse response = userManagementService.getUserById(1L);

            assertTrue(response.getRemainingPremiumDays() >= 0 && response.getRemainingPremiumDays() <= 1);
        }

        @Test
        @DisplayName("Should return 0 for premium expiring today")
        void shouldReturnZeroForExpiringToday() {
            testUser.setPremiumExpiryDate(LocalDateTime.now().plusHours(1));
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(userProfileRepository.findByUser(testUser)).thenReturn(Optional.empty());

            UserResponse response = userManagementService.getUserById(1L);

            assertEquals(0L, response.getRemainingPremiumDays());
        }

        @Test
        @DisplayName("Should return 0 for negative days (expired)")
        void shouldReturnZeroForNegativeDays() {
            testUser.setPremiumExpiryDate(LocalDateTime.now().minusDays(10));
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(userProfileRepository.findByUser(testUser)).thenReturn(Optional.empty());

            UserResponse response = userManagementService.getUserById(1L);

            assertEquals(0L, response.getRemainingPremiumDays());
        }
    }
}
