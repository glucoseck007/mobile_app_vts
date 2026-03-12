package vn.dktn.vts.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

/**
 * Entity to store all payment webhook data received from VPBank/Sepay.
 * Stores both parsed fields and the complete raw JSON payload.
 */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "payment_webhook_logs", indexes = {
        @Index(name = "idx_webhook_transaction_id", columnList = "sepay_transaction_id"),
        @Index(name = "idx_webhook_code", columnList = "code"),
        @Index(name = "idx_webhook_reference_code", columnList = "reference_code"),
        @Index(name = "idx_webhook_transaction_date", columnList = "transaction_date")
})
public class PaymentWebhookLog {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "sepay_transaction_id", unique = true, nullable = false)
    private Long sepayTransactionId;

    @Column(length = 50)
    private String gateway;

    @Column(name = "transaction_date")
    private LocalDateTime transactionDate;

    @Column(name = "account_number", length = 50)
    private String accountNumber;

    @Column(name = "sub_account", length = 50)
    private String subAccount;

    @Column(length = 50)
    private String code;

    @Column(columnDefinition = "TEXT")
    private String content;

    @Column(name = "transfer_type", length = 10)
    private String transferType;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "transfer_amount")
    private Long transferAmount;

    @Column(name = "reference_code", length = 100)
    private String referenceCode;

    private Long accumulated;

    @Column(name = "raw_payload", columnDefinition = "TEXT", nullable = false)
    private String rawPayload;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }
}
