package vn.dktn.vts.exception;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.context.request.WebRequest;
import org.springframework.web.server.ResponseStatusException;
import vn.dktn.vts.dto.ApiResponse;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.ConstraintViolationException;

@ControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(CustomException.class)
    public ResponseEntity<ApiResponse<Object>> handleCustomException(CustomException ex, HttpServletRequest request) {
        ApiResponse<Object> response = ApiResponse.errorWithCode(
                400,
                ex.getCode(),
                ex.getMessage(),
                request.getRequestURI());
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(response);
    }

    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ApiResponse<Object>> handleResourceNotFoundException(ResourceNotFoundException ex,
            HttpServletRequest request) {
        ApiResponse<Object> response = ApiResponse.errorWithCode(
                404,
                "RESOURCE_NOT_FOUND",
                ex.getMessage(),
                request.getRequestURI());
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(response);
    }

    @ExceptionHandler(DuplicateResourceException.class)
    public ResponseEntity<ApiResponse<Object>> handleDuplicateResourceException(DuplicateResourceException ex,
            HttpServletRequest request) {
        ApiResponse<Object> response = ApiResponse.errorWithCode(
                409,
                "DUPLICATE_RESOURCE",
                ex.getMessage(),
                request.getRequestURI());
        return ResponseEntity.status(HttpStatus.CONFLICT).body(response);
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<ApiResponse<Object>> handleDataIntegrityViolation(DataIntegrityViolationException ex,
            HttpServletRequest request) {
        String message = ex.getMessage().toLowerCase();
        String errorCode;
        String errorMessage;

        // Only match user-specific constraints by checking for 'users.' table prefix
        // This prevents false positives for other entities with email/phone fields
        if (message.contains("users.username") || (message.contains("users") && message.contains("username"))) {
            errorCode = "USERNAME_EXIST";
            errorMessage = "Username already exists";
        } else if (message.contains("users.email") || (message.contains("users") && message.contains("email"))) {
            errorCode = "EMAIL_EXIST";
            errorMessage = "Email already exists";
        } else if (message.contains("users.phone") || (message.contains("users") && message.contains("phone"))) {
            errorCode = "PHONE_EXIST";
            errorMessage = "Phone number already exists";
        } else {
            errorCode = "CONSTRAINT_VIOLATION";
            errorMessage = "Data constraint violation";
        }

        ApiResponse<Object> response = ApiResponse.errorWithCode(
                400,
                errorCode,
                errorMessage,
                request.getRequestURI());
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(response);
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ApiResponse<Object>> handleValidationException(MethodArgumentNotValidException ex,
            HttpServletRequest request) {
        String message = ex.getBindingResult().getFieldErrors().stream()
                .map(error -> error.getField() + ": " + error.getDefaultMessage())
                .findFirst()
                .orElse("Validation failed");

        ApiResponse<Object> response = ApiResponse.errorWithCode(
                400,
                "VALIDATION_ERROR",
                message,
                request.getRequestURI());
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(response);
    }

    @ExceptionHandler(ConstraintViolationException.class)
    public ResponseEntity<ApiResponse<Object>> handleConstraintViolationException(ConstraintViolationException ex,
            HttpServletRequest request) {
        ApiResponse<Object> response = ApiResponse.errorWithCode(
                400,
                "CONSTRAINT_VIOLATION",
                ex.getMessage(),
                request.getRequestURI());
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(response);
    }

    @ExceptionHandler(org.springframework.security.access.AccessDeniedException.class)
    public ResponseEntity<ApiResponse<Object>> handleAccessDeniedException(
            org.springframework.security.access.AccessDeniedException ex,
            HttpServletRequest request) {
        ApiResponse<Object> response = ApiResponse.errorWithCode(
                403,
                "ACCESS_DENIED",
                "You do not have permission to access this resource",
                request.getRequestURI());
        return ResponseEntity.status(HttpStatus.FORBIDDEN).body(response);
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ApiResponse<Object>> handleGlobalException(Exception ex, HttpServletRequest request) {
        ApiResponse<Object> response = ApiResponse.errorWithCode(
                500,
                "INTERNAL_ERROR",
                "Internal server error: " + ex.getMessage(),
                request.getRequestURI());
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(response);
    }
}
