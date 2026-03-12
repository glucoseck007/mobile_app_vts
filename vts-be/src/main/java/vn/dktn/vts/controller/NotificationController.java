package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.notification.TestNotificationRequest;
import vn.dktn.vts.dto.notification.UpdateFcmTokenRequest;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.Vehicle;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.repository.UserRepository;
import vn.dktn.vts.repository.VehicleRepository;
import vn.dktn.vts.service.RegistrationExpiryNotificationService;

import java.util.List;
import java.util.Map;

@Slf4j
@RestController
@RequestMapping("/api/notifications")
@Tag(name = "Notifications", description = "API quản lý thông báo đẩy")
@SecurityRequirement(name = "Bearer Authentication")
public class NotificationController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private VehicleRepository vehicleRepository;

    @Autowired
    private RegistrationExpiryNotificationService expiryNotificationService;

    private User getCurrentUser() {
        String principal = SecurityContextHolder.getContext().getAuthentication().getName();
        try {
            Long userId = Long.parseLong(principal);
            return userRepository.findById(userId)
                    .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        } catch (NumberFormatException e) {
            return userRepository.findByEmail(principal)
                    .orElseThrow(() -> new CustomException(ErrorCode.USER_NOT_FOUND));
        }
    }

    @Operation(summary = "Cập nhật FCM Token", description = """
            Cập nhật FCM Token của thiết bị Android để nhận thông báo đẩy.

            **Cách sử dụng:**
            - Gọi API này mỗi khi đăng nhập hoặc khi FCM Token thay đổi
            - Token được lấy từ Firebase Cloud Messaging SDK trên Android
            """)
    @PutMapping("/fcm-token")
    public ResponseEntity<ApiResponse<Void>> updateFcmToken(@Valid @RequestBody UpdateFcmTokenRequest request) {
        User user = getCurrentUser();
        user.setFcmToken(request.getFcmToken());
        userRepository.save(user);

        log.info("FCM token updated for user {}", user.getId());
        return ResponseEntity.ok(ApiResponse.success(null, "FCM token updated successfully"));
    }

    @Operation(summary = "Xóa FCM Token", description = "Xóa FCM Token khi người dùng đăng xuất để không nhận thông báo nữa")
    @DeleteMapping("/fcm-token")
    public ResponseEntity<ApiResponse<Void>> deleteFcmToken() {
        User user = getCurrentUser();
        user.setFcmToken(null);
        userRepository.save(user);

        log.info("FCM token deleted for user {}", user.getId());
        return ResponseEntity.ok(ApiResponse.success(null, "FCM token deleted successfully"));
    }

    @Operation(summary = "Test thông báo hết hạn đăng kiểm", description = """
            Gửi thông báo test để kiểm tra luồng hoạt động của notification.

            **Cách sử dụng:**
            - immediate = true: Gửi thông báo ngay lập tức
            - immediate = false: Lên lịch gửi sau 5 phút

            **Lưu ý:**
            - Đảm bảo đã cập nhật FCM Token trước khi test
            - vehicleId phải thuộc sở hữu của user hiện tại
            """)
    @PostMapping("/test-expiry")
    public ResponseEntity<ApiResponse<Map<String, Object>>> testExpiryNotification(
            @Valid @RequestBody TestNotificationRequest request) {

        User user = getCurrentUser();

        // Kiểm tra FCM token
        if (user.getFcmToken() == null || user.getFcmToken().isEmpty()) {
            throw new CustomException(ErrorCode.FCM_TOKEN_MISSING);
        }

        // Kiểm tra vehicle thuộc user
        Vehicle vehicle = vehicleRepository.findByIdAndUser(request.getVehicleId(), user)
                .orElseThrow(() -> new CustomException(ErrorCode.VEHICLE_NOT_FOUND));

        if (request.isImmediate()) {
            // Gửi ngay lập tức
            expiryNotificationService.sendTestNotificationNow(user.getId(), vehicle.getId());
            log.info("Immediate test notification sent for user {} vehicle {}", user.getId(), vehicle.getId());

            return ResponseEntity.ok(ApiResponse.success(
                    Map.of(
                            "status", "sent",
                            "message", "Thông báo test đã được gửi ngay lập tức",
                            "vehicleId", vehicle.getId(),
                            "plateNumber", vehicle.getPlateNumber()
                    ),
                    "Test notification sent immediately"
            ));
        } else {
            // Lên lịch sau 5 phút
            expiryNotificationService.scheduleTestNotification(user.getId(), vehicle.getId());
            log.info("Test notification scheduled for user {} vehicle {} (in 5 minutes)", user.getId(), vehicle.getId());

            return ResponseEntity.ok(ApiResponse.success(
                    Map.of(
                            "status", "scheduled",
                            "message", "Thông báo test sẽ được gửi sau 5 phút",
                            "vehicleId", vehicle.getId(),
                            "plateNumber", vehicle.getPlateNumber(),
                            "scheduledInMinutes", 5
                    ),
                    "Test notification scheduled for 5 minutes"
            ));
        }
    }

    @Operation(summary = "Lấy danh sách các mốc thông báo hợp lệ", description = """
            Trả về danh sách các mốc thông báo hợp lệ (số ngày trước khi hết hạn đăng kiểm).

            **Các giá trị:**
            - 0: Tắt thông báo
            - 3: Thông báo trước 3 ngày
            - 7: Thông báo trước 7 ngày
            - 14: Thông báo trước 14 ngày
            """)
    @GetMapping("/valid-notify-days")
    public ResponseEntity<ApiResponse<List<Integer>>> getValidNotifyDays() {
        return ResponseEntity.ok(ApiResponse.success(
                expiryNotificationService.getValidNotifyDays(),
                "Valid notify days retrieved"
        ));
    }
}
