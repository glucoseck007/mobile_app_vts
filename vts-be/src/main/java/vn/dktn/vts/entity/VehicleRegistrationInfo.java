package vn.dktn.vts.entity;

import jakarta.persistence.*;
import lombok.*;
import vn.dktn.vts.enums.LicenseType;

import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "vehicle_registration_info")
public class VehicleRegistrationInfo {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "plate_number", length = 20, nullable = false, unique = true)
    private String plateNumber; // Số đăng ký (biển số)

    @Column(name = "vin_number", length = 17, nullable = false, unique = true)
    private String vinNumber; // Số khung (VIN)

    @Column(name = "engine_number", length = 30, nullable = false)
    private String engineNumber; // Số máy

    @Enumerated(EnumType.STRING)
    @Column(name = "vehicle_type", nullable = false, length = 20)
    private LicenseType vehicleType; // Loại xe (ô tô con, xe tải, xe máy, xe khách...)

    @Column(name = "brand", length = 50, nullable = false)
    private String brand; // Nhãn hiệu (Toyota, Honda, Ford...)

    @Column(name = "model", length = 50, nullable = false)
    private String model; // Dòng xe / Model (Vios, Wave Alpha...)

    @Column(name = "color", length = 30, nullable = false)
    private String color; // Màu sơn

    @Column(name = "manufacture_year", nullable = false)
    private Integer manufactureYear; // Năm sản xuất

    @Column(name = "manufacture_country", length = 50, nullable = false)
    private String manufactureCountry; // Nơi sản xuất / lắp ráp (Việt Nam, Nhật Bản, Thái Lan...)

    @Column(name = "registration_date")
    private LocalDateTime registrationDate; // Ngày đăng ký

    @Column(name = "registration_image_front", columnDefinition = "TEXT")
    private String registrationImageFront; // Ảnh mặt trước đăng ký xe

    @Column(name = "registration_image_back", columnDefinition = "TEXT")
    private String registrationImageBack; // Ảnh mặt sau đăng ký xe

    @Column(name = "notes", columnDefinition = "TEXT")
    private String notes; // Ghi chú

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
        registrationDate = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
