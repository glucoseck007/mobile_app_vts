package vn.dktn.vts.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import vn.dktn.vts.dto.auth.AuthResponse;
import vn.dktn.vts.dto.auth.ResetPasswordRequest;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.service.AuthService;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@DisplayName("AuthController Tests")
class AuthControllerTest {

        @Autowired
        private MockMvc mockMvc;

        @MockBean
        private AuthService authService;

        private ObjectMapper objectMapper;

        @BeforeEach
        void setUp() {
                objectMapper = new ObjectMapper();
        }

        @Nested
        @DisplayName("POST /api/auth/reset-password - Reset Password")
        class ResetPasswordTests {

                @Test
                @DisplayName("Should reset password with email successfully")
                void resetPassword_withEmail_success() throws Exception {
                        ResetPasswordRequest request = new ResetPasswordRequest();
                        request.setEmail("test@example.com");

                        AuthResponse response = new AuthResponse(
                                        "Đã gửi email hướng dẫn reset mật khẩu.",
                                        null,
                                        "test@example.com",
                                        "ROLE_USER");

                        when(authService.resetPassword(any(ResetPasswordRequest.class))).thenReturn(response);

                        mockMvc.perform(post("/api/auth/reset-password")
                                        .with(csrf())
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data.email").value("test@example.com"))
                                        .andExpect(jsonPath("$.data.message").exists());
                }

                @Test
                @DisplayName("Should reset password with phone successfully")
                void resetPassword_withPhone_success() throws Exception {
                        ResetPasswordRequest request = new ResetPasswordRequest();
                        request.setPhone("0123456789");

                        AuthResponse response = new AuthResponse(
                                        "Đã gửi email hướng dẫn reset mật khẩu.",
                                        null,
                                        "test@example.com",
                                        "ROLE_USER");

                        when(authService.resetPassword(any(ResetPasswordRequest.class))).thenReturn(response);

                        mockMvc.perform(post("/api/auth/reset-password")
                                        .with(csrf())
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data.email").value("test@example.com"));
                }

                @Test
                @DisplayName("Should return 400 when neither email nor phone provided")
                void resetPassword_noEmailOrPhone_returnsBadRequest() throws Exception {
                        ResetPasswordRequest request = new ResetPasswordRequest();

                        when(authService.resetPassword(any(ResetPasswordRequest.class)))
                                        .thenThrow(new CustomException(ErrorCode.EMAIL_OR_PHONE_REQUIRED));

                        mockMvc.perform(post("/api/auth/reset-password")
                                        .with(csrf())
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isBadRequest())
                                        .andExpect(jsonPath("$.status.errorCode").value("EMAIL_OR_PHONE_REQUIRED"));
                }

                @Test
                @DisplayName("Should return 400 when invalid email format")
                void resetPassword_invalidEmail_returnsBadRequest() throws Exception {
                        String invalidRequest = "{\"email\": \"not-an-email\"}";

                        mockMvc.perform(post("/api/auth/reset-password")
                                        .with(csrf())
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(invalidRequest))
                                        .andExpect(status().isBadRequest());
                }

                @Test
                @DisplayName("Should return 400 when user not found")
                void resetPassword_userNotFound_returnsNotFound() throws Exception {
                        ResetPasswordRequest request = new ResetPasswordRequest();
                        request.setEmail("notfound@example.com");

                        when(authService.resetPassword(any(ResetPasswordRequest.class)))
                                        .thenThrow(new CustomException(ErrorCode.USER_NOT_FOUND));

                        mockMvc.perform(post("/api/auth/reset-password")
                                        .with(csrf())
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isBadRequest())
                                        .andExpect(jsonPath("$.status.errorCode").value("USER_NOT_FOUND"));
                }

                @Test
                @DisplayName("Should return 400 when user has no email (phone lookup)")
                void resetPassword_userHasNoEmail_returnsBadRequest() throws Exception {
                        ResetPasswordRequest request = new ResetPasswordRequest();
                        request.setPhone("0123456789");

                        when(authService.resetPassword(any(ResetPasswordRequest.class)))
                                        .thenThrow(new CustomException(ErrorCode.USER_HAS_NO_EMAIL));

                        mockMvc.perform(post("/api/auth/reset-password")
                                        .with(csrf())
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isBadRequest())
                                        .andExpect(jsonPath("$.status.errorCode").value("USER_HAS_NO_EMAIL"));
                }
        }
}
