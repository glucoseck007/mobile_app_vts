package vn.dktn.vts.service;

import jakarta.validation.Valid;
import vn.dktn.vts.dto.auth.LoginRequest;
import vn.dktn.vts.dto.auth.RegisterRequest;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.Role;
import vn.dktn.vts.repository.UserRepository;
import vn.dktn.vts.repository.RoleRepository;
import vn.dktn.vts.dto.auth.AuthResponse;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.dto.auth.ChangePasswordRequest;
import vn.dktn.vts.dto.auth.ResetPasswordRequest;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.UUID;
import java.util.regex.Pattern;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import vn.dktn.vts.util.JwtUtil;
import vn.dktn.vts.entity.UserProfile;
import vn.dktn.vts.repository.UserProfileRepository;
import vn.dktn.vts.service.EmailService;

@Service
public class AuthService {
    @Autowired
    private UserRepository userRepository;

    @Autowired
    private RoleRepository roleRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private AuthenticationManager authenticationManager;

    @Autowired
    private JwtUtil jwtUtil;

    @Autowired
    private UserProfileRepository userProfileRepository;

    @Autowired
    private EmailService emailService;

    @Transactional
    public AuthResponse register(@Valid RegisterRequest request) {

        // Check if username already exists
        if (request.getUsername() != null && !request.getUsername().trim().isEmpty()
                && userRepository.existsByUsername(request.getUsername().trim())) {
            throw new CustomException(ErrorCode.USERNAME_EXIST);
        }

        // Check if phone already exists
        if (request.getPhone() != null && !request.getPhone().trim().isEmpty()
                && userRepository.existsByPhone(normalizePhone(request.getPhone()))) {
            throw new CustomException(ErrorCode.PHONE_EXIST);
        }

        // Check if email is provided and already exists
        if (request.getEmail() != null && !request.getEmail().trim().isEmpty()
                && userRepository.existsByEmail(request.getEmail())) {
            throw new CustomException(ErrorCode.EMAIL_EXIST);
        }

        Optional<Role> userRoleOpt = roleRepository.findByName(Role.RoleName.ROLE_USER);
        if (userRoleOpt.isEmpty()) {
            throw new CustomException(ErrorCode.ROLE_NOT_FOUND);
        }

        User user = new User();
        user.setEmail(request.getEmail());
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        // AUTO-ACTIVATE: User is now automatically activated without email verification
        user.setActive(true);
        user.setRole(userRoleOpt.get());

        User savedUser = userRepository.save(user);

        // Create empty user profile
        UserProfile userProfile = new UserProfile();
        userProfile.setUser(savedUser);
        userProfile.setUsername(request.getUsername() != null ? request.getUsername().trim() : null);
        userProfile.setPhone(normalizePhone(request.getPhone()));
        userProfileRepository.save(userProfile);

        // COMMENTED OUT: OTP email verification flow
        // Previously, after registration, an OTP was sent to user's email for account
        // activation.
        // Now users are automatically activated upon registration.
        /*
         * // Automatically send OTP after registration
         * try {
         * SendOtpRequest otpRequest = new SendOtpRequest();
         * otpRequest.setEmail(savedUser.getEmail());
         * Map<String, Object> otpResult = otpService.sendOtp(otpRequest);
         * 
         * return new AuthResponse(
         * "Đăng ký thành công! Mã OTP đã được gửi đến email " + savedUser.getEmail() +
         * ". Vui lòng kiểm tra email và xác minh tài khoản để kích hoạt.",
         * null,
         * savedUser.getEmail(),
         * savedUser.getRole().getName().name()
         * );
         * } catch (Exception e) {
         * return new AuthResponse(
         * "Đăng ký thành công! Tuy nhiên không thể gửi OTP. Vui lòng sử dụng API /auth/send-otp để nhận mã xác minh."
         * ,
         * null,
         * savedUser.getEmail(),
         * savedUser.getRole().getName().name()
         * );
         * }
         */

        // Generate token for immediate login
        String token = jwtUtil.generateToken(
                savedUser.getEmail() != null ? savedUser.getEmail() : savedUser.getId().toString(),
                savedUser.getRole().getName().name(),
                savedUser.getId(),
                savedUser.isPremium(),
                savedUser.getPremiumExpiryDate());

        return new AuthResponse(
                "Đăng ký thành công! Tài khoản của bạn đã được kích hoạt.",
                token,
                savedUser.getEmail(),
                savedUser.getRole().getName().name());
    }

    @Transactional
    public AuthResponse login(@Valid LoginRequest request) {
        User user = null;

        String identifier = request.getIdentifier() == null ? "" : request.getIdentifier().trim();

        Optional<User> userOpt = Optional.empty();

        // If identifier looks like an email
        if (identifier.contains("@")) {
            userOpt = userRepository.findByEmail(identifier.toLowerCase());
        } else if (isPhoneNumber(identifier)) {
            // If identifier looks like a phone number, normalize and search by phone
            String normalized = normalizePhone(identifier);
            userOpt = userRepository.findByPhone(normalized);
        } else {
            // Try username first
            userOpt = userRepository.findByUsername(identifier);
            // Fallback: if username not found but identifier looks like phone after
            // removing non-digits, try phone
            if (userOpt.isEmpty() && isPhoneNumber(identifier)) {
                String normalized = normalizePhone(identifier);
                userOpt = userRepository.findByPhone(normalized);
            }
        }

        if (userOpt.isEmpty()) {
            throw new CustomException(ErrorCode.USER_NOT_FOUND);
        }

        user = userOpt.get();

        if (!passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            throw new CustomException(ErrorCode.INVALID_PASSWORD);
        }

        if (!user.isActive()) {
            throw new CustomException(ErrorCode.ACCOUNT_NOT_ACTIVATED);
        }

        // Authentication authentication = authenticationManager.authenticate(
        // new UsernamePasswordAuthenticationToken(request.getEmail(),
        // request.getPassword()));

        String roleName = user.getRole().getName().name();

        String token = jwtUtil.generateToken(user.getEmail(), roleName, user.getId(), user.isPremium(),
                user.getPremiumExpiryDate());

        return new AuthResponse("Login successfully", token, user.getEmail(), roleName);
    }

    // Helper to detect phone numbers (basic): allow digits with optional leading +,
    // length 7-15 digits
    private boolean isPhoneNumber(String s) {
        if (s == null)
            return false;
        String cleaned = s.replaceAll("[\\s()\\-]", "");
        return Pattern.matches("^\\+?\\d{7,15}$", cleaned);
    }

    // Normalize phone by removing non-digit chars, but keep leading + if present
    private String normalizePhone(String s) {
        if (s == null)
            return s;
        String trimmed = s.trim();
        if (trimmed.startsWith("+")) {
            String digits = trimmed.substring(1).replaceAll("\\D", "");
            return "+" + digits;
        } else {
            return trimmed.replaceAll("\\D", "");
        }
    }

    /**
     * Helper method to get current user from SecurityContext
     * Supports both userId (new approach) and email (backward compatibility)
     */
    private User getCurrentUser() {
        String principal = SecurityContextHolder.getContext().getAuthentication().getName();

        // Try to parse as userId first (new approach)
        try {
            Long userId = Long.parseLong(principal);
            return userRepository.findById(userId)
                    .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        } catch (NumberFormatException e) {
            // If not a number, treat as email (backward compatibility)
            return userRepository.findByEmail(principal)
                    .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        }
    }

    @Transactional
    public AuthResponse changePassword(ChangePasswordRequest request) {
        // Validate password match
        if (!request.getNewPassword().equals(request.getConfirmPassword())) {
            throw new CustomException(ErrorCode.PASSWORD_MISMATCH);
        }

        // Get current user from security context
        User user = getCurrentUser();

        // Verify current password
        if (!passwordEncoder.matches(request.getCurrentPassword(), user.getPasswordHash())) {
            throw new CustomException(ErrorCode.CURRENT_PASSWORD_INCORRECT);
        }

        // Check new password is different from current password
        if (passwordEncoder.matches(request.getNewPassword(), user.getPasswordHash())) {
            throw new CustomException(ErrorCode.NEW_PASSWORD_SAME_AS_OLD);
        }

        // Update password
        user.setPasswordHash(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);

        return new AuthResponse("Password changed successfully", null, user.getEmail(),
                user.getRole().getName().name());
    }

    public AuthResponse logout() {
        String email = null;
        String roleName = null;

        try {
            User user = getCurrentUser();
            email = user.getEmail();
            roleName = user.getRole().getName().name();
        } catch (Exception e) {
            // If there's any error getting user info, just proceed with logout
        }

        // Clear the security context
        SecurityContextHolder.clearContext();

        return new AuthResponse("Đăng xuất thành công", null, email, roleName);
    }

    @Transactional
    public AuthResponse resetPassword(ResetPasswordRequest request) {
        String email = request.getEmail();
        String phone = request.getPhone();

        // Validate: at least one of email or phone must be provided
        boolean hasEmail = email != null && !email.trim().isEmpty();
        boolean hasPhone = phone != null && !phone.trim().isEmpty();

        if (!hasEmail && !hasPhone) {
            throw new CustomException(ErrorCode.EMAIL_OR_PHONE_REQUIRED);
        }

        User user;
        if (hasEmail) {
            // Look up by email
            user = userRepository.findByEmail(email.trim().toLowerCase())
                    .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        } else {
            // Look up by phone
            String normalizedPhone = normalizePhone(phone);
            user = userRepository.findByPhone(normalizedPhone)
                    .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        }

        // Auto set password to 12345678
        String defaultPassword = "12345678";
        user.setPasswordHash(passwordEncoder.encode(defaultPassword));
        userRepository.save(user);

        return new AuthResponse(
                "Mật khẩu đã được đặt lại thành: " + defaultPassword,
                null,
                user.getEmail(),
                user.getRole().getName().name());
    }

}