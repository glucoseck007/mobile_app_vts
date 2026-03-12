package vn.dktn.vts.dto.vehicleregistration;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import vn.dktn.vts.enums.LicenseType;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VehicleRegistrationInfoResponse {
    private Long id;
    private String plateNumber; // Số đăng ký (biển số)
    private String vinNumber; // Số khung (VIN)
    private String engineNumber; // Số máy
    private LicenseType vehicleType; // Loại xe
    private String vehicleTypeDisplayName; // Tên hiển thị loại xe
    private String brand; // Nhãn hiệu
    private String model; // Dòng xe
    private String color; // Màu sơn
    private Integer manufactureYear; // Năm sản xuất
    private String manufactureCountry; // Nơi sản xuất
    private LocalDateTime registrationDate; // Ngày đăng ký
    private String registrationImageFront; // Ảnh mặt trước đăng ký xe
    private String registrationImageBack; // Ảnh mặt sau đăng ký xe
    private String notes; // Ghi chú
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    // Thông tin user
    private Long userId;
    private String userName;
    private String userEmail;
}
