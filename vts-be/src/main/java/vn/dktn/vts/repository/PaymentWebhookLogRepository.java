package vn.dktn.vts.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.dktn.vts.entity.PaymentWebhookLog;

import java.time.LocalDateTime;
import java.util.Optional;

@Repository
public interface PaymentWebhookLogRepository extends JpaRepository<PaymentWebhookLog, Long> {

    Optional<PaymentWebhookLog> findBySepayTransactionId(Long sepayTransactionId);

    @Query("""
            SELECT p FROM PaymentWebhookLog p
            WHERE (:search IS NULL OR :search = '' OR
                   LOWER(p.code) LIKE LOWER(CONCAT('%', :search, '%')) OR
                   LOWER(p.content) LIKE LOWER(CONCAT('%', :search, '%')) OR
                   LOWER(p.referenceCode) LIKE LOWER(CONCAT('%', :search, '%')) OR
                   LOWER(p.description) LIKE LOWER(CONCAT('%', :search, '%')))
            AND (:gateway IS NULL OR :gateway = '' OR p.gateway = :gateway)
            AND (:transferType IS NULL OR :transferType = '' OR p.transferType = :transferType)
            AND (:startDate IS NULL OR p.transactionDate >= :startDate)
            AND (:endDate IS NULL OR p.transactionDate <= :endDate)
            ORDER BY p.createdAt DESC
            """)
    Page<PaymentWebhookLog> searchWebhookLogs(
            @Param("search") String search,
            @Param("gateway") String gateway,
            @Param("transferType") String transferType,
            @Param("startDate") LocalDateTime startDate,
            @Param("endDate") LocalDateTime endDate,
            Pageable pageable);
}
