package vn.dktn.vts.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.dktn.vts.entity.PaymentTransaction;

import java.util.Optional;

public interface PaymentTransactionRepository extends JpaRepository<PaymentTransaction, Long> {
    boolean existsBySepayTransactionId(Long sepayTransactionId);

    Optional<PaymentTransaction> findBySepayTransactionId(Long sepayTransactionId);
}
