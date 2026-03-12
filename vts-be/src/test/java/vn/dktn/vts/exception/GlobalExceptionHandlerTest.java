package vn.dktn.vts.exception;

import jakarta.servlet.http.HttpServletRequest;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import vn.dktn.vts.dto.ApiResponse;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
@DisplayName("GlobalExceptionHandler Tests")
class GlobalExceptionHandlerTest {

    @InjectMocks
    private GlobalExceptionHandler globalExceptionHandler;

    @Mock
    private HttpServletRequest request;

    @BeforeEach
    void setUp() {
        when(request.getRequestURI()).thenReturn("/api/test");
    }

    @Nested
    @DisplayName("handleDataIntegrityViolation Tests")
    class HandleDataIntegrityViolationTests {

        @Test
        @DisplayName("Should return EMAIL_EXIST for users.email constraint violation")
        void shouldReturnEmailExistForUsersEmailConstraint() {
            DataIntegrityViolationException ex = new DataIntegrityViolationException(
                    "could not execute statement; SQL [n/a]; constraint [users.email]; nested exception");

            ResponseEntity<ApiResponse<Object>> response = globalExceptionHandler.handleDataIntegrityViolation(ex,
                    request);

            assertEquals(HttpStatus.BAD_REQUEST, response.getStatusCode());
            assertNotNull(response.getBody());
            assertEquals("EMAIL_EXIST", response.getBody().getStatus().getErrorCode());
            assertEquals("Email already exists", response.getBody().getStatus().getMessage());
        }

        @Test
        @DisplayName("Should return EMAIL_EXIST for users table with email keyword")
        void shouldReturnEmailExistForUsersTableWithEmailKeyword() {
            DataIntegrityViolationException ex = new DataIntegrityViolationException(
                    "Duplicate entry 'test@example.com' for key 'users_email_unique' in table 'users'");

            ResponseEntity<ApiResponse<Object>> response = globalExceptionHandler.handleDataIntegrityViolation(ex,
                    request);

            assertEquals(HttpStatus.BAD_REQUEST, response.getStatusCode());
            assertNotNull(response.getBody());
            assertEquals("EMAIL_EXIST", response.getBody().getStatus().getErrorCode());
        }

        @Test
        @DisplayName("Should return CONSTRAINT_VIOLATION for registration_centers email - NOT EMAIL_EXIST")
        void shouldReturnConstraintViolationForRegistrationCenterEmail() {
            // This is the key test case - registration_centers has email field but
            // should NOT trigger EMAIL_EXIST which is user-specific
            DataIntegrityViolationException ex = new DataIntegrityViolationException(
                    "could not execute statement; SQL [n/a]; constraint [registration_centers.email]; nested exception");

            ResponseEntity<ApiResponse<Object>> response = globalExceptionHandler.handleDataIntegrityViolation(ex,
                    request);

            assertEquals(HttpStatus.BAD_REQUEST, response.getStatusCode());
            assertNotNull(response.getBody());
            // Should be CONSTRAINT_VIOLATION, NOT EMAIL_EXIST
            assertEquals("CONSTRAINT_VIOLATION", response.getBody().getStatus().getErrorCode());
            assertEquals("Data constraint violation", response.getBody().getStatus().getMessage());
        }

        @Test
        @DisplayName("Should return CONSTRAINT_VIOLATION for generic email field")
        void shouldReturnConstraintViolationForGenericEmailField() {
            // Generic email constraint without 'users' table reference
            DataIntegrityViolationException ex = new DataIntegrityViolationException(
                    "Duplicate entry for column 'email' in some_other_table");

            ResponseEntity<ApiResponse<Object>> response = globalExceptionHandler.handleDataIntegrityViolation(ex,
                    request);

            assertEquals(HttpStatus.BAD_REQUEST, response.getStatusCode());
            assertNotNull(response.getBody());
            assertEquals("CONSTRAINT_VIOLATION", response.getBody().getStatus().getErrorCode());
        }

        @Test
        @DisplayName("Should return USERNAME_EXIST for users.username constraint violation")
        void shouldReturnUsernameExistForUsersUsernameConstraint() {
            DataIntegrityViolationException ex = new DataIntegrityViolationException(
                    "could not execute statement; SQL [n/a]; constraint [users.username]; nested exception");

            ResponseEntity<ApiResponse<Object>> response = globalExceptionHandler.handleDataIntegrityViolation(ex,
                    request);

            assertEquals(HttpStatus.BAD_REQUEST, response.getStatusCode());
            assertNotNull(response.getBody());
            assertEquals("USERNAME_EXIST", response.getBody().getStatus().getErrorCode());
            assertEquals("Username already exists", response.getBody().getStatus().getMessage());
        }

        @Test
        @DisplayName("Should return PHONE_EXIST for users.phone constraint violation")
        void shouldReturnPhoneExistForUsersPhoneConstraint() {
            DataIntegrityViolationException ex = new DataIntegrityViolationException(
                    "could not execute statement; SQL [n/a]; constraint [users.phone]; nested exception");

            ResponseEntity<ApiResponse<Object>> response = globalExceptionHandler.handleDataIntegrityViolation(ex,
                    request);

            assertEquals(HttpStatus.BAD_REQUEST, response.getStatusCode());
            assertNotNull(response.getBody());
            assertEquals("PHONE_EXIST", response.getBody().getStatus().getErrorCode());
            assertEquals("Phone number already exists", response.getBody().getStatus().getMessage());
        }

        @Test
        @DisplayName("Should return CONSTRAINT_VIOLATION for registration_centers phone")
        void shouldReturnConstraintViolationForRegistrationCenterPhone() {
            DataIntegrityViolationException ex = new DataIntegrityViolationException(
                    "could not execute statement; SQL [n/a]; constraint [registration_centers.phone]; nested exception");

            ResponseEntity<ApiResponse<Object>> response = globalExceptionHandler.handleDataIntegrityViolation(ex,
                    request);

            assertEquals(HttpStatus.BAD_REQUEST, response.getStatusCode());
            assertNotNull(response.getBody());
            assertEquals("CONSTRAINT_VIOLATION", response.getBody().getStatus().getErrorCode());
        }

        @Test
        @DisplayName("Should return CONSTRAINT_VIOLATION for unknown constraint")
        void shouldReturnConstraintViolationForUnknownConstraint() {
            DataIntegrityViolationException ex = new DataIntegrityViolationException(
                    "could not execute statement; SQL [n/a]; some other constraint error");

            ResponseEntity<ApiResponse<Object>> response = globalExceptionHandler.handleDataIntegrityViolation(ex,
                    request);

            assertEquals(HttpStatus.BAD_REQUEST, response.getStatusCode());
            assertNotNull(response.getBody());
            assertEquals("CONSTRAINT_VIOLATION", response.getBody().getStatus().getErrorCode());
            assertEquals("Data constraint violation", response.getBody().getStatus().getMessage());
        }
    }

    @Nested
    @DisplayName("handleCustomException Tests")
    class HandleCustomExceptionTests {

        @Test
        @DisplayName("Should return proper error response for CustomException")
        void shouldReturnProperErrorForCustomException() {
            CustomException ex = new CustomException(ErrorCode.EMAIL_EXIST);

            ResponseEntity<ApiResponse<Object>> response = globalExceptionHandler.handleCustomException(ex, request);

            assertEquals(HttpStatus.BAD_REQUEST, response.getStatusCode());
            assertNotNull(response.getBody());
            assertEquals("EMAIL_EXIST", response.getBody().getStatus().getErrorCode());
        }
    }

    @Nested
    @DisplayName("handleResourceNotFoundException Tests")
    class HandleResourceNotFoundExceptionTests {

        @Test
        @DisplayName("Should return 404 for ResourceNotFoundException")
        void shouldReturn404ForResourceNotFound() {
            ResourceNotFoundException ex = new ResourceNotFoundException("User not found");

            ResponseEntity<ApiResponse<Object>> response = globalExceptionHandler.handleResourceNotFoundException(ex,
                    request);

            assertEquals(HttpStatus.NOT_FOUND, response.getStatusCode());
            assertNotNull(response.getBody());
            assertEquals("RESOURCE_NOT_FOUND", response.getBody().getStatus().getErrorCode());
            assertEquals("User not found", response.getBody().getStatus().getMessage());
        }
    }
}
