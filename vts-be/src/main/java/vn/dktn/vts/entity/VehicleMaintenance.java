package vn.dktn.vts.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "vehicle_maintenance")
public class VehicleMaintenance {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "vehicle_id", nullable = false)
    private Vehicle vehicle;

    @Column(nullable = false)
    private LocalDate serviceDate;

    private Integer odometerKm;
    private String serviceType;

    @Column(columnDefinition = "TEXT")
    private String serviceNotes;

    private String garageName;
    private String garagePhone;

    private LocalDate nextServiceDate;
    private Integer nextServiceKm;
}
