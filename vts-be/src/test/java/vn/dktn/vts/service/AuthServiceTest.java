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
import org.springframework.security.crypto.password.PasswordEncoder;
import vn.dktn.vts.dto.auth.AuthResponse;
import vn.dktn.vts.dto.auth.ResetPasswordRequest;
import vn.dktn.vts.entity.Role;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.UserProfile;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.repository.UserRepository;

import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
@DisplayName("AuthService Tests")
class AuthServiceTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private PasswordEncoder passwordEncoder;

    @InjectMocks
    private AuthService authService;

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
                .build();

        testProfile = UserProfile.builder()
                .id(1L)
                .user(testUser)
                .username("testuser")
                .phone("0123456789")
                .build();
        testUser.setUserProfile(testProfile);
    }

    @Nested
    @DisplayName("resetPassword Tests")
    class ResetPasswordTests {

        @Test
        @DisplayName("Should auto-reset password when email is provided")
        void resetPassword_withEmail_shouldAutoResetPassword() {
            ResetPasswordRequest request = new ResetPasswordRequest();
            request.setEmail("test@example.com");

            when(userRepository.findByEmail("test@example.com")).thenReturn(Optional.of(testUser));
            when(passwordEncoder.encode("12345678")).thenReturn("encodedPassword");
            when(userRepository.save(any(User.class))).thenReturn(testUser);

            AuthResponse response = authService.resetPassword(request);

            assertThat(response).isNotNull();
            assertThat(response.getEmail()).isEqualTo("test@example.com");
            assertThat(response.getMessage()).contains("12345678");
            verify(userRepository).findByEmail("test@example.com");
            verify(passwordEncoder).encode("12345678");
            verify(userRepository).save(any(User.class));
        }

        @Test
        @DisplayName("Should auto-reset password when phone is provided")
        void resetPassword_withPhone_shouldAutoResetPassword() {
            ResetPasswordRequest request = new ResetPasswordRequest();
            request.setPhone("0123456789");

            when(userRepository.findByPhone("0123456789")).thenReturn(Optional.of(testUser));
            when(passwordEncoder.encode("12345678")).thenReturn("encodedPassword");
            when(userRepository.save(any(User.class))).thenReturn(testUser);

            AuthResponse response = authService.resetPassword(request);

            assertThat(response).isNotNull();
            assertThat(response.getEmail()).isEqualTo("test@example.com");
            assertThat(response.getMessage()).contains("12345678");
            verify(userRepository).findByPhone("0123456789");
            verify(passwordEncoder).encode("12345678");
            verify(userRepository).save(any(User.class));
        }

        @Test
        @DisplayName("Should throw exception when neither email nor phone is provided")
        void resetPassword_withoutEmailOrPhone_shouldThrowException() {
            ResetPasswordRequest request = new ResetPasswordRequest();

            assertThatThrownBy(() -> authService.resetPassword(request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.EMAIL_OR_PHONE_REQUIRED.getCode());

            verify(userRepository, never()).findByEmail(anyString());
            verify(userRepository, never()).findByPhone(anyString());
        }

        @Test
        @DisplayName("Should throw exception when email user not found")
        void resetPassword_emailUserNotFound_shouldThrowException() {
            ResetPasswordRequest request = new ResetPasswordRequest();
            request.setEmail("notfound@example.com");

            when(userRepository.findByEmail("notfound@example.com")).thenReturn(Optional.empty());

            assertThatThrownBy(() -> authService.resetPassword(request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.USER_NOT_FOUND.getCode());
        }

        @Test
        @DisplayName("Should throw exception when phone user not found")
        void resetPassword_phoneUserNotFound_shouldThrowException() {
            ResetPasswordRequest request = new ResetPasswordRequest();
            request.setPhone("9999999999");

            when(userRepository.findByPhone("9999999999")).thenReturn(Optional.empty());

            assertThatThrownBy(() -> authService.resetPassword(request))
                    .isInstanceOf(CustomException.class)
                    .extracting("code")
                    .isEqualTo(ErrorCode.USER_NOT_FOUND.getCode());
        }

        @Test
        @DisplayName("Should still reset password for user found by phone without email")
        void resetPassword_userHasNoEmail_shouldStillResetPassword() {
            ResetPasswordRequest request = new ResetPasswordRequest();
            request.setPhone("0123456789");

            User userWithoutEmail = User.builder()
                    .id(2L)
                    .email(null)
                    .passwordHash("hashedPassword")
                    .active(true)
                    .role(testRole)
                    .build();

            when(userRepository.findByPhone("0123456789")).thenReturn(Optional.of(userWithoutEmail));
            when(passwordEncoder.encode("12345678")).thenReturn("encodedPassword");
            when(userRepository.save(any(User.class))).thenReturn(userWithoutEmail);

            AuthResponse response = authService.resetPassword(request);

            assertThat(response).isNotNull();
            assertThat(response.getMessage()).contains("12345678");
            verify(userRepository).save(any(User.class));
        }

        @Test
        @DisplayName("Should prioritize email over phone when both provided")
        void resetPassword_withEmailAndPhone_shouldUseEmail() {
            ResetPasswordRequest request = new ResetPasswordRequest();
            request.setEmail("test@example.com");
            request.setPhone("0123456789");

            when(userRepository.findByEmail("test@example.com")).thenReturn(Optional.of(testUser));
            when(passwordEncoder.encode("12345678")).thenReturn("encodedPassword");
            when(userRepository.save(any(User.class))).thenReturn(testUser);

            AuthResponse response = authService.resetPassword(request);

            assertThat(response).isNotNull();
            verify(userRepository).findByEmail("test@example.com");
            verify(userRepository, never()).findByPhone(anyString());
        }
    }
}
