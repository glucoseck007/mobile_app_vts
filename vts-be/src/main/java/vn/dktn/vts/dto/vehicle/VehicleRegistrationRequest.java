package vn.dktn.vts.dto.vehicle;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.util.List;

/**
 * Request DTO cho đăng kiểm xe.
 *
 * notifyDays: Danh sách các mốc thông báo trước ngày hết hạn (số ngày)
 * - Giá trị hợp lệ: 0 (tắt thông báo), 3, 7, 14
 * - Ví dụ: [3, 7, 14] = Thông báo trước 3, 7 và 14 ngày
 * - Ví dụ: [0] hoặc [] = Tắt thông báo
 *
 * Thông báo sẽ được gửi vào các khung giờ: 8h sáng, 3h chiều, 8h tối
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VehicleRegistrationRequest {
    @NotNull(message = "Ngày đăng ký không được để trống")
    private LocalDate registrationDate;

    @NotNull(message = "Ngày hết hạn không được để trống")
    private LocalDate expiryDate;

    private Long centerId;
    private String certificateImageFront;
    private String certificateImageBack;

    /**
     * Danh sách các mốc thông báo (số ngày trước khi hết hạn).
     * Giá trị hợp lệ: 0 (tắt), 3, 7, 14
     */
    private List<Integer> notifyDays;
}
