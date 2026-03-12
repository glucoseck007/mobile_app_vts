package vn.dktn.vts.exception;

import lombok.Getter;

@Getter
public enum ErrorCode {
        USERNAME_EXIST("USERNAME_EXIST", "Username is already in use"),
        EMAIL_EXIST("EMAIL_EXIST", "Email is already in use"),
        PHONE_EXIST("PHONE_EXIST", "Phone number is already in use"),
        USER_NOT_FOUND("USER_NOT_FOUND", "User not found"),
        INVALID_CREDENTIALS("INVALID_CREDENTIALS", "Invalid username or password"),
        ACCOUNT_NOT_ACTIVATED("ACCOUNT_NOT_ACTIVATED",
                        "Account is not activated. Please check your email for activation link."),
        ROLE_NOT_FOUND("ROLE_NOT_FOUND", "Default user role not found. Please contact administrator."),
        VALIDATION_ERROR("VALIDATION_ERROR", "Validation failed"),
        CONSTRAINT_VIOLATION("CONSTRAINT_VIOLATION", "Constraint violation"),
        INTERNAL_ERROR("INTERNAL_ERROR", "Internal server error"),
        INVALID_PASSWORD("INVALID_PASSWORD", "Invalid password"),
        TOKEN_MISSING("TOKEN_MISSING", "Access token is required"),
        TOKEN_INVALID("TOKEN_INVALID", "Invalid access token"),
        TOKEN_EXPIRED("TOKEN_EXPIRED", "Access token has expired"),
        CURRENT_PASSWORD_INCORRECT("CURRENT_PASSWORD_INCORRECT", "Current password is incorrect"),
        PASSWORD_MISMATCH("PASSWORD_MISMATCH", "New password and confirm password do not match"),
        RESET_TOKEN_INVALID("RESET_TOKEN_INVALID", "Invalid or expired reset token"),
        INVALID_RESET_TOKEN("INVALID_RESET_TOKEN", "Invalid reset token"),
        RESET_TOKEN_ALREADY_USED("RESET_TOKEN_ALREADY_USED", "This reset token has already been used"),
        RESET_TOKEN_EXPIRED("RESET_TOKEN_EXPIRED", "Reset token has expired. Please request a new one"),
        EMAIL_NOT_FOUND("EMAIL_NOT_FOUND", "No account found with this email address"),
        NEW_PASSWORD_SAME_AS_OLD("NEW_PASSWORD_SAME_AS_OLD", "New password must be different from current password"),
        EMAIL_SEND_FAILED("EMAIL_SEND_FAILED", "Failed to send email"),
        OTP_NOT_FOUND("OTP_NOT_FOUND", "OTP not found or already verified"),
        OTP_EXPIRED("OTP_EXPIRED", "OTP has expired. Please request a new one"),
        OTP_INVALID("OTP_INVALID", "Invalid OTP code"),
        OTP_MAX_ATTEMPTS_REACHED("OTP_MAX_ATTEMPTS_REACHED", "Maximum OTP verification attempts reached"),
        ACCOUNT_ALREADY_ACTIVATED("ACCOUNT_ALREADY_ACTIVATED", "Account is already activated"),
        PLATE_NUMBER_EXIST("PLATE_NUMBER_EXIST", "Plate number already exists"),
        VEHICLE_EXIST("VEHICLE_EXIST", "Vehicle with this plate number already exists"),
        VEHICLE_NOT_FOUND("VEHICLE_NOT_FOUND", "Vehicle not found or you don't have permission to access it"),
        TAXI_COMPANY_NAME_EXIST("TAXI_COMPANY_NAME_EXIST", "Taxi company name already exists"),
        MAINTENANCE_NOT_FOUND("MAINTENANCE_NOT_FOUND", "Vehicle maintenance record not found"),
        REGISTRATION_NOT_FOUND("REGISTRATION_NOT_FOUND", "Vehicle registration record not found"),
        INSURANCE_NOT_FOUND("INSURANCE_NOT_FOUND", "Vehicle insurance record not found"),
        FILE_UPLOAD_ERROR("FILE_UPLOAD_ERROR", "Failed to upload file"),
        PLAN_NOT_FOUND("PLAN_NOT_FOUND", "Vehicle registration plan not found"),
        PLAN_ALREADY_PROCESSED("PLAN_ALREADY_PROCESSED", "Plan has already been processed"),
        PLAN_ALREADY_COMPLETED("PLAN_ALREADY_COMPLETED", "Plan has already been completed and cannot be cancelled"),
        PLAN_ALREADY_CANCELLED("PLAN_ALREADY_CANCELLED", "Plan has already been cancelled"),
        PLAN_REJECTION_NOTE_REQUIRED("PLAN_REJECTION_NOTE_REQUIRED", "Note is required when rejecting a plan"),
        PLAN_NOT_ACCEPTED("PLAN_NOT_ACCEPTED", "Plan must be accepted before creating registration"),
        PLAN_DUPLICATE_DATE("PLAN_DUPLICATE_DATE", "Vehicle already has a registration plan for this date"),
        UNAUTHORIZED_PLAN_ACCESS("UNAUTHORIZED_PLAN_ACCESS", "You don't have permission to access this plan"),
        EMAIL_OR_PHONE_REQUIRED("EMAIL_OR_PHONE_REQUIRED", "Either email or phone number is required"),
        USER_HAS_NO_EMAIL("USER_HAS_NO_EMAIL", "User has no email configured for password reset"),
        VEHICLE_LIMIT_EXCEEDED("VEHICLE_LIMIT_EXCEEDED",
                        "Free users can only manage 1 vehicle. Upgrade to premium for unlimited vehicles."),
        VEHICLE_NOT_ACCESSIBLE("VEHICLE_NOT_ACCESSIBLE", "This vehicle is only accessible to premium users."),
        CENTER_NOT_FOUND("CENTER_NOT_FOUND", "Registration center not found."),
        STAFF_CENTER_NOT_CONFIGURED("STAFF_CENTER_NOT_CONFIGURED",
                        "Registration staff must have a center configured in their profile."),
        STAFF_CENTER_MISMATCH("STAFF_CENTER_MISMATCH",
                        "You can only access plans from your assigned registration center."),

        // Enterprise User Errors
        ENTERPRISE_USER_REQUIRED("ENTERPRISE_USER_REQUIRED", "This action requires enterprise user role"),
        USER_NOT_MANAGED("USER_NOT_MANAGED", "You do not have permission to manage this user"),
        MANAGED_USER_LIMIT_EXCEEDED("MANAGED_USER_LIMIT_EXCEEDED", "Maximum managed users limit reached"),
        CANNOT_MANAGE_SELF("CANNOT_MANAGE_SELF", "You cannot add yourself as a managed user"),
        USER_ALREADY_MANAGED("USER_ALREADY_MANAGED", "This user is already managed by another enterprise user"),
        VEHICLE_NOT_OWNED("VEHICLE_NOT_OWNED", "This vehicle does not belong to your enterprise"),
        EXCEL_PARSE_ERROR("EXCEL_PARSE_ERROR", "Failed to parse Excel file"),
        EXCEL_INVALID_FORMAT("EXCEL_INVALID_FORMAT", "Invalid Excel file format. Please use the provided template"),
        REASSIGN_USER_NOT_MANAGED("REASSIGN_USER_NOT_MANAGED", "New user must be managed by your enterprise"),

        // Payment Webhook Errors
        WEBHOOK_LOG_NOT_FOUND("WEBHOOK_LOG_NOT_FOUND", "Payment webhook log not found"),

        // Notification Errors
        FCM_TOKEN_MISSING("FCM_TOKEN_MISSING", "FCM token is required for push notifications. Please update your FCM token first."),
        INVALID_NOTIFY_DAYS("INVALID_NOTIFY_DAYS", "Invalid notify days. Valid values are: 0 (disabled), 3, 7, 14");

        private final String code;
        private final String message;

        ErrorCode(String code, String message) {
                this.code = code;
                this.message = message;
        }

}
