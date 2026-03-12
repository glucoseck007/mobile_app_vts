package vn.dktn.vts.entity;

import jakarta.persistence.*;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import lombok.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "users")
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Email
    @Column(unique = true, nullable = true, length = 150) // Changed to nullable=true
    private String email;

    @Column(name = "password_hash", nullable = false, length = 255)
    private String passwordHash;

    @Column(nullable = false)
    private boolean active;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "role_id", nullable = false, unique = false)
    private Role role;

    @OneToOne(mappedBy = "user", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private UserProfile userProfile;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "premium_expiry_date")
    private LocalDateTime premiumExpiryDate;

    @Column(name = "fcm_token", length = 500)
    private String fcmToken;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }

    /**
     * Check if user currently has active premium status.
     * Premium is active if expiry date is set and in the future.
     */
    public boolean isPremium() {
        return premiumExpiryDate != null && premiumExpiryDate.isAfter(LocalDateTime.now());
    }

    // Enterprise user management - who manages this user
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "manager_id")
    private User managedBy;

    // Users managed by this enterprise user
    @OneToMany(mappedBy = "managedBy", fetch = FetchType.LAZY)
    @Builder.Default
    private List<User> managedUsers = new ArrayList<>();
}
