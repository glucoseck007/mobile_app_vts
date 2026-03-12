package vn.dktn.vts.dto.vehicleregistration;

import jakarta.validation.constraints.*;
import lombok.Data;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.enums.LicenseType;

@Data
public class VehicleRegistrationInfoCreateRequest {

    @NotBlank(message = "Biển số xe không được để trống")
    @Pattern(regexp = "^[0-9]{2}[A-Z]{1,2}-[0-9]{3,5}$", message = "Biển số xe không đúng định dạng (VD: 30A-12345)")
    private String plateNumber; // Số đăng ký (biển số)

    @NotBlank(message = "Số khung (VIN) không được để trống")
    @Pattern(regexp = "^[A-HJ-NPR-Z0-9]{17}$", message = "Số khung (VIN) phải có đúng 17 ký tự và không chứa I, O, Q")
    private String vinNumber; // Số khung (VIN)

    @NotBlank(message = "Số máy không được để trống")
    @Size(min = 5, max = 30, message = "Số máy phải có từ 5 đến 30 ký tự")
    private String engineNumber; // Số máy

    @NotNull(message = "Loại xe không được để trống")
    private LicenseType vehicleType; // Loại xe

    @NotBlank(message = "Nhãn hiệu xe không được để trống")
    @Size(min = 2, max = 50, message = "Nhãn hiệu xe phải có từ 2 đến 50 ký tự")
    private String brand; // Nhãn hiệu (Toyota, Honda, Ford...)

    @NotBlank(message = "Dòng xe không được để trống")
    @Size(min = 2, max = 50, message = "Dòng xe phải có từ 2 đến 50 ký tự")
    private String model; // Dòng xe / Model (Vios, Wave Alpha...)

    @NotBlank(message = "Màu sơn không được để trống")
    @Size(min = 2, max = 30, message = "Màu sơn phải có từ 2 đến 30 ký tự")
    private String color; // Màu sơn

    @NotNull(message = "Năm sản xuất không được để trống")
    @Min(value = 1990, message = "Năm sản xuất phải từ 1990 trở lên")
    @Max(value = 2030, message = "Năm sản xuất không được vượt quá 2030")
    private Integer manufactureYear; // Năm sản xuất

    @NotBlank(message = "Nơi sản xuất không được để trống")
    @Size(min = 2, max = 50, message = "Nơi sản xuất phải có từ 2 đến 50 ký tự")
    private String manufactureCountry; // Nơi sản xuất / lắp ráp

    @Size(max = 1000, message = "Ghi chú không được vượt quá 1000 ký tự")
    private String notes; // Ghi chú

    // Ảnh đăng ký xe
    @NotNull(message = "Ảnh mặt trước đăng ký xe không được để trống")
    private MultipartFile registrationImageFront; // Ảnh mặt trước

    @NotNull(message = "Ảnh mặt sau đăng ký xe không được để trống")
    private MultipartFile registrationImageBack; // Ảnh mặt sau
}
