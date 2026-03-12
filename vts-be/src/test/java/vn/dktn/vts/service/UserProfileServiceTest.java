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
import vn.dktn.vts.dto.user.UserProfileDetailResponse;
import vn.dktn.vts.entity.Role;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.UserProfile;
import vn.dktn.vts.repository.DriverLicenseRepository;
import vn.dktn.vts.repository.UserProfileRepository;
import vn.dktn.vts.repository.UserRepository;
import vn.dktn.vts.repository.VehicleRepository;
import vn.dktn.vts.repository.RegistrationCenterRepository;

import java.time.LocalDateTime;
import java.util.Collections;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
@DisplayName("UserProfileService Tests")
class UserProfileServiceTest {

    @Mock
    private UserProfileRepository userProfileRepository;

    @Mock
    private UserRepository userRepository;

    @Mock
    private DriverLicenseRepository driverLicenseRepository;

    @Mock
    private S3FileStorageService fileStorageService;

    @Mock
    private VehicleRepository vehicleRepository;

    @Mock
    private VehicleService vehicleService;

    @Mock
    private RegistrationCenterRepository registrationCenterRepository;

    @Mock
    private SecurityContext securityContext;

    @Mock
    private Authentication authentication;

    @InjectMocks
    private UserProfileService userProfileService;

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
                .zalo("0123456789")
                .build();

        // Set up security context
        when(authentication.getName()).thenReturn("1");
        when(securityContext.getAuthentication()).thenReturn(authentication);
        SecurityContextHolder.setContext(securityContext);

        // Mock vehicleRepository to return empty list by default
        when(vehicleRepository.findByUserOrderByCreatedAtDesc(any(User.class))).thenReturn(Collections.emptyList());
    }

    @Nested
    @DisplayName("getUserProfile Premium Info Tests")
    class GetUserProfilePremiumInfoTests {

        @Test
        @DisplayName("Should return isPremium=false for non-premium user")
        void shouldReturnFalseForNonPremiumUser() {
            testUser.setPremiumExpiryDate(null);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(userProfileRepository.findByUserId(1L)).thenReturn(Optional.of(testProfile));

            UserProfileDetailResponse response = userProfileService.getUserProfile();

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
            when(userProfileRepository.findByUserId(1L)).thenReturn(Optional.of(testProfile));

            UserProfileDetailResponse response = userProfileService.getUserProfile();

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
            when(userProfileRepository.findByUserId(1L)).thenReturn(Optional.of(testProfile));

            UserProfileDetailResponse response = userProfileService.getUserProfile();

            assertNotNull(response);
            assertFalse(response.getIsPremium());
            assertEquals(expiredDate, response.getPremiumExpiryDate());
            assertEquals(0L, response.getRemainingPremiumDays());
        }

        @Test
        @DisplayName("Should include profile data with premium info")
        void shouldIncludeProfileDataWithPremiumInfo() {
            LocalDateTime expiryDate = LocalDateTime.now().plusDays(15);
            testUser.setPremiumExpiryDate(expiryDate);
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(userProfileRepository.findByUserId(1L)).thenReturn(Optional.of(testProfile));

            UserProfileDetailResponse response = userProfileService.getUserProfile();

            assertNotNull(response);
            assertEquals("Test User", response.getFullName());
            assertEquals("testuser", response.getNickname());
            assertEquals("test@example.com", response.getEmail());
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
            when(userProfileRepository.findByUserId(1L)).thenReturn(Optional.of(testProfile));

            UserProfileDetailResponse response = userProfileService.getUserProfile();

            assertTrue(response.getRemainingPremiumDays() >= 0 && response.getRemainingPremiumDays() <= 1);
        }

        @Test
        @DisplayName("Should return 0 for premium expiring soon (same day)")
        void shouldReturnZeroForExpiringSoon() {
            testUser.setPremiumExpiryDate(LocalDateTime.now().plusHours(1));
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(userProfileRepository.findByUserId(1L)).thenReturn(Optional.of(testProfile));

            UserProfileDetailResponse response = userProfileService.getUserProfile();

            assertEquals(0L, response.getRemainingPremiumDays());
        }

        @Test
        @DisplayName("Should return 0 for negative days (expired)")
        void shouldReturnZeroForNegativeDays() {
            testUser.setPremiumExpiryDate(LocalDateTime.now().minusDays(10));
            when(userRepository.findById(1L)).thenReturn(Optional.of(testUser));
            when(userProfileRepository.findByUserId(1L)).thenReturn(Optional.of(testProfile));

            UserProfileDetailResponse response = userProfileService.getUserProfile();

            assertEquals(0L, response.getRemainingPremiumDays());
        }
    }
}
