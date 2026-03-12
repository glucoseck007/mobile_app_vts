package vn.dktn.vts.dto.vehicleregistrationplan;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * Response DTO chi tiết kế hoạch đăng kiểm
 * Bao gồm thông tin xe, bảo hiểm, và đăng kiểm mới nhất (dạng object nested)
 * Dùng chung cho tất cả các endpoint (User, Staff, Admin)
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "Thông tin chi tiết kế hoạch đăng kiểm (đầy đủ thông tin xe, bảo hiểm, đăng kiểm)")
public class VehicleRegistrationPlanResponse {

    // === Thông tin kế hoạch ===
    @Schema(description = "ID của kế hoạch", example = "1")
    private Long id;

    @Schema(description = "Ngày dự kiến đăng kiểm", example = "2026-01-15")
    private LocalDate plannedDate;

    @Schema(description = "Trạng thái kế hoạch: PENDING (null), ACCEPTED, REJECTED, COMPLETED", example = "PENDING")
    private String status;

    @Schema(description = "Ghi chú từ nhân viên duyệt", example = "Đã duyệt, vui lòng đến đúng giờ")
    private String note;

    @Schema(description = "Thời gian tạo kế hoạch")
    private LocalDateTime createdAt;

    @Schema(description = "Thời gian cập nhật lần cuối")
    private LocalDateTime updatedAt;

    // === Nested Objects ===
    @Schema(description = "Thông tin người dùng tạo kế hoạch")
    private UserInfo user;

    @Schema(description = "Thông tin xe cần đăng kiểm")
    private VehicleInfo vehicle;

    @Schema(description = "Thông tin bảo hiểm mới nhất (null nếu chưa có)")
    private InsuranceInfo latestInsurance;

    @Schema(description = "Thông tin đăng kiểm gần nhất (null nếu chưa có)")
    private RegistrationInfo latestRegistration;

      @Schema(description = "Ảnh đăng ký xe (mặt trước và sau)")
    private VehicleRegistrationInfoData vehicleRegistrationInfo;

    @Schema(description = "Thông tin trung tâm đăng kiểm được chọn (nếu có)")
    private CenterInfo center;

    // === Nested DTO: User ===
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    @Schema(description = "Thông tin người dùng")
    public static class UserInfo {
        @Schema(description = "ID người dùng", example = "1")
        private Long id;

        @Schema(description = "Email của người dùng", example = "user@example.com")
        private String email;

        @Schema(description = "Số điện thoại của người dùng", example = "0912345678")
        private String phone;

        @Schema(description = "Họ tên đầy đủ của người dùng", example = "Nguyễn Văn A")
        private String fullName;
    }

    // === Nested DTO: Vehicle ===
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    @Schema(description = "Thông tin xe")
    public static class VehicleInfo {
        @Schema(description = "ID xe", example = "1")
        private Long id;

        @Schema(description = "Biển số xe", example = "30A-12345")
        private String plateNumber;

        @Schema(description = "Loại phương tiện: CAR, MOTORBIKE", example = "CAR")
        private String vehicleType;

        @Schema(description = "Năm sản xuất", example = "2020")
        private Integer manufactureYear;

        @Schema(description = "Màu sắc xe", example = "Trắng")
        private String color;

        @Schema(description = "Số khung", example = "ABC123456789")
        private String chassisNumber;

        @Schema(description = "Số máy", example = "XYZ987654321")
        private String engineNumber;
    }

    // === Nested DTO: Insurance ===
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    @Schema(description = "Thông tin bảo hiểm")
    public static class InsuranceInfo {
        @Schema(description = "ID bảo hiểm", example = "1")
        private Long id;

        @Schema(description = "Ngày phát hành bảo hiểm", example = "2025-01-01")
        private LocalDate issueDate;

        @Schema(description = "Ngày hết hạn bảo hiểm", example = "2026-01-01")
        private LocalDate expiryDate;

        @Schema(description = "Bảo hiểm còn hiệu lực hay không", example = "true")
        private Boolean isValid;

        @Schema(description = "Số ngày còn lại đến khi hết hạn (âm nếu đã hết)", example = "180")
        private Long daysUntilExpiry;

        @Schema(description = "URL ảnh mặt trước bảo hiểm")
        private String imageFront;

        @Schema(description = "URL ảnh mặt sau bảo hiểm")
        private String imageBack;

        @Schema(description = "Cài đặt nhắc nhở (số ngày trước khi hết hạn)")
        private String notifyDays;
    }

    // === Nested DTO: Registration ===
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    @Schema(description = "Thông tin đăng kiểm")
    public static class RegistrationInfo {
        @Schema(description = "ID đăng kiểm", example = "1")
        private Long id;

        @Schema(description = "Ngày đăng kiểm", example = "2025-01-01")
        private LocalDate registrationDate;

        @Schema(description = "Ngày hết hạn đăng kiểm", example = "2026-01-01")
        private LocalDate expiryDate;

        @Schema(description = "Đăng kiểm còn hiệu lực hay không", example = "true")
        private Boolean isValid;

        @Schema(description = "Số ngày còn lại đến khi hết hạn (âm nếu đã hết)", example = "365")
        private Long daysUntilExpiry;

        @Schema(description = "Tên trung tâm đăng kiểm đã thực hiện", example = "Trung tâm đăng kiểm 01-01D")
        private String centerName;

        @Schema(description = "Địa chỉ trung tâm đăng kiểm", example = "123 Đường ABC, Quận 1")
        private String centerAddress;

        @Schema(description = "URL ảnh mặt trước giấy đăng kiểm")
        private String certificateImageFront;

        @Schema(description = "URL ảnh mặt sau giấy đăng kiểm")
        private String certificateImageBack;

        @Schema(description = "Cài đặt nhắc nhở (số ngày trước khi hết hạn)")
        private String notifyDays;
    }

    // === Nested DTO: VehicleRegistrationInfo ===
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    @Schema(description = "Thông tin đăng ký xe (ảnh giấy tờ)")
    public static class VehicleRegistrationInfoData {
        @Schema(description = "URL ảnh mặt trước đăng ký xe")
        private String registrationImageFront;

        @Schema(description = "URL ảnh mặt sau đăng ký xe")
        private String registrationImageBack;
    }

    // === Nested DTO: Center ===
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    @Schema(description = "Thông tin trung tâm đăng kiểm")
    public static class CenterInfo {
        @Schema(description = "ID trung tâm", example = "1")
        private Long id;

        @Schema(description = "Tên trung tâm", example = "Trung tâm đăng kiểm 01-01D")
        private String name;

        @Schema(description = "Địa chỉ trung tâm", example = "123 Đường ABC, Quận 1")
        private String address;
    }
}
