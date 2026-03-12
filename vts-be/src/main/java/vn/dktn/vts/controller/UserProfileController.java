package vn.dktn.vts.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.user.DriverLicenseRequest;
import vn.dktn.vts.dto.user.DriverLicenseResponse;
import vn.dktn.vts.dto.user.UserProfileDetailResponse;
import vn.dktn.vts.dto.user.UserProfileRequest;
import vn.dktn.vts.enums.ImageType;
import vn.dktn.vts.service.S3PresignService;
import vn.dktn.vts.service.UserProfileService;

import java.io.IOException;
import java.util.List;
import java.util.stream.Collectors;

@Slf4j
@Tag(name = "User Profile", description = "Quản lý thông tin cá nhân")
@RestController
@RequestMapping("/api/profile")
@RequiredArgsConstructor
@SecurityRequirement(name = "Bearer Authentication")
public class UserProfileController {

    private final UserProfileService userProfileService;
    private final S3PresignService s3PresignService;

    @Operation(summary = "Xem thông tin cá nhân")
    @GetMapping
    public ResponseEntity<ApiResponse<UserProfileDetailResponse>> getUserProfile() {
        // Get raw user profile data from service
        UserProfileDetailResponse response = userProfileService.getUserProfile();

        // Convert stored S3 URLs to presigned URLs before returning to client
        UserProfileDetailResponse responseWithPresignedUrls = convertImageUrlsToPresigned(response);

        return ResponseEntity.ok(ApiResponse.success(responseWithPresignedUrls, "Lấy thông tin cá nhân thành công"));
    }

    /**
     * Convert stored S3 URLs to presigned URLs in UserProfileDetailResponse
     */
    private UserProfileDetailResponse convertImageUrlsToPresigned(UserProfileDetailResponse response) {
        UserProfileDetailResponse.UserProfileDetailResponseBuilder builder = response.toBuilder();

        // Convert driver license image URLs if exists
        if (response.getDriverLicenses() != null && !response.getDriverLicenses().isEmpty()) {
            List<DriverLicenseResponse> licensesWithPresignedUrls = response.getDriverLicenses().stream()
                    .map(this::convertLicenseImageUrlsToPresigned)
                    .collect(Collectors.toList());
            builder.driverLicenses(licensesWithPresignedUrls);
        }

        return builder.build();
    }

    /**
     * Convert a single driver license's image URLs to presigned URLs
     */
    private DriverLicenseResponse convertLicenseImageUrlsToPresigned(DriverLicenseResponse driverLicense) {
        DriverLicenseResponse.DriverLicenseResponseBuilder licenseBuilder = driverLicense.toBuilder();

        // Convert front image URL to presigned URL
        if (driverLicense.getFrontImageUrl() != null) {
            String frontPresignedUrl = s3PresignService
                    .generatePresignedUrlFromStoredUrl(driverLicense.getFrontImageUrl());
            licenseBuilder.frontImageUrl(frontPresignedUrl);
            log.debug("Converted front image URL to presigned URL for license ID: {}", driverLicense.getId());
        }

        // Convert back image URL to presigned URL
        if (driverLicense.getBackImageUrl() != null) {
            String backPresignedUrl = s3PresignService
                    .generatePresignedUrlFromStoredUrl(driverLicense.getBackImageUrl());
            licenseBuilder.backImageUrl(backPresignedUrl);
            log.debug("Converted back image URL to presigned URL for license ID: {}", driverLicense.getId());
        }

        return licenseBuilder.build();
    }

    @Operation(summary = "Cập nhật thông tin cá nhân")
    @PutMapping
    public ResponseEntity<ApiResponse<UserProfileDetailResponse>> updateUserProfile(
            @Valid @RequestBody UserProfileRequest request) {
        UserProfileDetailResponse response = userProfileService.updateUserProfile(request);
        return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật thông tin cá nhân thành công"));
    }

    @Operation(summary = "Tạo mới giấy phép lái xe (hỗ trợ nhiều GPLX theo loại)")
    @PostMapping(value = "/driver-license", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<ApiResponse<DriverLicenseResponse>> createDriverLicense(
            @RequestPart("request") String requestJson,
            @RequestPart(value = "front", required = false) @Parameter(schema = @Schema(type = "string", format = "binary")) MultipartFile front,
            @RequestPart(value = "back", required = false) @Parameter(schema = @Schema(type = "string", format = "binary")) MultipartFile back)
            throws IOException {
        try {
            // Configure ObjectMapper to handle Java 8 date/time types
            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.registerModule(new JavaTimeModule());
            objectMapper.disable(com.fasterxml.jackson.databind.SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
            objectMapper.enable(com.fasterxml.jackson.core.JsonParser.Feature.ALLOW_UNQUOTED_FIELD_NAMES);

            // Log the received JSON for debugging
            log.info("Create driver license - Received JSON: {}", requestJson);

            // Handle case where "string" is literally sent
            if (requestJson.equalsIgnoreCase("string")) {
                throw new IllegalArgumentException("Invalid JSON format: Expected a JSON object but received 'string'");
            }

            DriverLicenseRequest request = objectMapper.readValue(requestJson, DriverLicenseRequest.class);

            // Create new driver license
            DriverLicenseResponse response = userProfileService.createDriverLicense(request);

            // Upload front image if provided
            if (front != null && !front.isEmpty()) {
                response = userProfileService.uploadDriverLicenseImage(response.getId(), front, ImageType.FRONT);
            }

            // Upload back image if provided
            if (back != null && !back.isEmpty()) {
                response = userProfileService.uploadDriverLicenseImage(response.getId(), back, ImageType.BACK);
            }

            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(ApiResponse.created(response, "Tạo giấy phép lái xe thành công"));
        } catch (Exception e) {
            log.error("Error creating driver license: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(ApiResponse.error(400, "BAD_REQUEST", "Lỗi xử lý dữ liệu: " + e.getMessage()));
        }
    }

    @Operation(summary = "Cập nhật giấy phép lái xe theo ID")
    @PutMapping(value = "/driver-license/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<ApiResponse<DriverLicenseResponse>> updateDriverLicense(
            @PathVariable("id") Long licenseId,
            @RequestPart("request") String requestJson,
            @RequestPart(value = "front", required = false) @Parameter(schema = @Schema(type = "string", format = "binary")) MultipartFile front,
            @RequestPart(value = "back", required = false) @Parameter(schema = @Schema(type = "string", format = "binary")) MultipartFile back)
            throws IOException {
        try {
            // Configure ObjectMapper to handle Java 8 date/time types
            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.registerModule(new JavaTimeModule());
            objectMapper.disable(com.fasterxml.jackson.databind.SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
            objectMapper.enable(com.fasterxml.jackson.core.JsonParser.Feature.ALLOW_UNQUOTED_FIELD_NAMES);

            // Log the received JSON for debugging
            log.info("Update driver license ID {} - Received JSON: {}", licenseId, requestJson);

            // Handle case where "string" is literally sent
            if (requestJson.equalsIgnoreCase("string")) {
                throw new IllegalArgumentException("Invalid JSON format: Expected a JSON object but received 'string'");
            }

            DriverLicenseRequest request = objectMapper.readValue(requestJson, DriverLicenseRequest.class);

            // Update driver license by ID
            DriverLicenseResponse response = userProfileService.updateDriverLicense(licenseId, request);

            // Upload front image if provided
            if (front != null && !front.isEmpty()) {
                response = userProfileService.uploadDriverLicenseImage(response.getId(), front, ImageType.FRONT);
            }

            // Upload back image if provided
            if (back != null && !back.isEmpty()) {
                response = userProfileService.uploadDriverLicenseImage(response.getId(), back, ImageType.BACK);
            }

            return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật giấy phép lái xe thành công"));
        } catch (Exception e) {
            log.error("Error updating driver license ID {}: {}", licenseId, e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(ApiResponse.error(400, "BAD_REQUEST", "Lỗi xử lý dữ liệu: " + e.getMessage()));
        }
    }

    @Operation(summary = "Cập nhật FCM token cho push notifications")
    @PutMapping("/fcm-token")
    public ResponseEntity<ApiResponse<Void>> updateFcmToken(@RequestBody java.util.Map<String, String> request) {
        String fcmToken = request.get("fcmToken");
        log.info(">>> FCM TOKEN UPDATE: Received request to update FCM token");
        log.info(">>> FCM TOKEN: {}", fcmToken != null ? fcmToken.substring(0, Math.min(50, fcmToken.length())) + "..." : "NULL");
        
        if (fcmToken == null || fcmToken.trim().isEmpty()) {
            log.error(">>> FCM TOKEN UPDATE: Token is null or empty");
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "INVALID_REQUEST", "FCM token không được để trống"));
        }
        
        userProfileService.updateFcmToken(fcmToken);
        log.info(">>> FCM TOKEN UPDATE: Successfully updated FCM token");
        return ResponseEntity.ok(ApiResponse.success(null, "Cập nhật FCM token thành công"));
    }

    @Operation(summary = "Xóa giấy phép lái xe theo ID")
    @DeleteMapping("/driver-license/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteDriverLicense(@PathVariable("id") Long licenseId) {
        try {
            userProfileService.deleteDriverLicense(licenseId);
            return ResponseEntity.ok(ApiResponse.success(null, "Xóa giấy phép lái xe thành công"));
        } catch (Exception e) {
            log.error("Error deleting driver license ID {}: {}", licenseId, e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(ApiResponse.error(400, "BAD_REQUEST", e.getMessage()));
        }
    }
}