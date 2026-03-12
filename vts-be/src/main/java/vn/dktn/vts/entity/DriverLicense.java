package vn.dktn.vts.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;
import vn.dktn.vts.enums.LicenseType;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "driver_licenses")
public class DriverLicense {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_profile_id", nullable = false)
    private UserProfile userProfile;

    @Column(nullable = false)
    private String licenseNumber;

    private String licenseClass;

    // Nullable for motorbike licenses (A1, A, A2) which are valid forever
    @Column(nullable = true)
    private LocalDate expiryDate;

    @Column(columnDefinition = "TEXT")
    private String frontImageUrl;

    @Column(columnDefinition = "TEXT")
    private String backImageUrl;

    // Có thể là "30,60,90"
    private String notifyDays;

    // Ngày cấp
    private LocalDate issueDate;

    // Cơ quan cấp
    private String issuedBy;

    // Loại giấy phép lái xe
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private LicenseType type;
}
