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
@Table(name = "vehicles")
public class Vehicle {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(length = 20, nullable = false)
    private String plateNumber;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private LicenseType vehicleType;

    private Integer manufactureYear;
    private String color;
    private String chassisNumber;
    private String engineNumber;
    private String brand;
    private String model;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    // Enterprise owner - for vehicles that belong to an enterprise
    // The 'user' field represents current operator, enterprise_owner is the actual
    // owner
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "enterprise_owner_id")
    private User enterpriseOwner;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }
}
