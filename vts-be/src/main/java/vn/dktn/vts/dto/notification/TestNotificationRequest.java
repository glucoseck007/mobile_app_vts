package vn.dktn.vts.dto.notification;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Request DTO để test thông báo hết hạn đăng kiểm.
 *
 * Sử dụng:
 * - immediate = true: Gửi thông báo ngay lập tức
 * - immediate = false: Lên lịch gửi sau 5 phút
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class TestNotificationRequest {

    @NotNull(message = "vehicleId không được để trống")
    private Long vehicleId;

    /**
     * Nếu true: Gửi thông báo ngay lập tức
     * Nếu false: Lên lịch gửi sau 5 phút
     */
    @Builder.Default
    private boolean immediate = false;
}
