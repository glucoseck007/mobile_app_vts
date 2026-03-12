package vn.dktn.vts.entity;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;

import java.time.LocalDateTime;

import static org.junit.jupiter.api.Assertions.*;

@DisplayName("PaymentTransaction Entity Tests")
class PaymentTransactionTest {

    private PaymentTransaction transaction;

    @BeforeEach
    void setUp() {
        transaction = new PaymentTransaction();
    }

    @Nested
    @DisplayName("Builder Tests")
    class BuilderTests {

        @Test
        @DisplayName("Should create transaction with all fields using builder")
        void shouldCreateTransactionWithBuilder() {
            LocalDateTime now = LocalDateTime.now();

            PaymentTransaction tx = PaymentTransaction.builder()
                    .id(1L)
                    .sepayTransactionId(12345L)
                    .referenceCode("MBVCB.123")
                    .userId(1L)
                    .amount(50000L)
                    .gateway("Vietcombank")
                    .content("VTS1 thanh toan")
                    .transactionDate(now)
                    .processedAt(now)
                    .status(PaymentTransaction.PaymentStatus.SUCCESS)
                    .build();

            assertEquals(1L, tx.getId());
            assertEquals(12345L, tx.getSepayTransactionId());
            assertEquals("MBVCB.123", tx.getReferenceCode());
            assertEquals(1L, tx.getUserId());
            assertEquals(50000L, tx.getAmount());
            assertEquals("Vietcombank", tx.getGateway());
            assertEquals("VTS1 thanh toan", tx.getContent());
            assertEquals(now, tx.getTransactionDate());
            assertEquals(now, tx.getProcessedAt());
            assertEquals(PaymentTransaction.PaymentStatus.SUCCESS, tx.getStatus());
        }
    }

    @Nested
    @DisplayName("Field Tests")
    class FieldTests {

        @Test
        @DisplayName("Should set and get sepayTransactionId")
        void shouldSetAndGetSepayTransactionId() {
            transaction.setSepayTransactionId(99999L);
            assertEquals(99999L, transaction.getSepayTransactionId());
        }

        @Test
        @DisplayName("Should set and get gateway")
        void shouldSetAndGetGateway() {
            transaction.setGateway("MBBank");
            assertEquals("MBBank", transaction.getGateway());
        }

        @Test
        @DisplayName("Should set and get amount")
        void shouldSetAndGetAmount() {
            transaction.setAmount(100000L);
            assertEquals(100000L, transaction.getAmount());
        }

        @Test
        @DisplayName("Should set and get userId")
        void shouldSetAndGetUserId() {
            transaction.setUserId(123L);
            assertEquals(123L, transaction.getUserId());
        }

        @Test
        @DisplayName("Should set and get content")
        void shouldSetAndGetContent() {
            transaction.setContent("VTS123 premium payment");
            assertEquals("VTS123 premium payment", transaction.getContent());
        }

        @Test
        @DisplayName("Should set and get referenceCode")
        void shouldSetAndGetReferenceCode() {
            transaction.setReferenceCode("MBVCB.12345");
            assertEquals("MBVCB.12345", transaction.getReferenceCode());
        }
    }

    @Nested
    @DisplayName("Status Enum Tests")
    class StatusEnumTests {

        @Test
        @DisplayName("Should set PENDING status")
        void shouldSetPendingStatus() {
            transaction.setStatus(PaymentTransaction.PaymentStatus.PENDING);
            assertEquals(PaymentTransaction.PaymentStatus.PENDING, transaction.getStatus());
        }

        @Test
        @DisplayName("Should set SUCCESS status")
        void shouldSetSuccessStatus() {
            transaction.setStatus(PaymentTransaction.PaymentStatus.SUCCESS);
            assertEquals(PaymentTransaction.PaymentStatus.SUCCESS, transaction.getStatus());
        }

        @Test
        @DisplayName("Should set FAILED status")
        void shouldSetFailedStatus() {
            transaction.setStatus(PaymentTransaction.PaymentStatus.FAILED);
            assertEquals(PaymentTransaction.PaymentStatus.FAILED, transaction.getStatus());
        }
    }

    @Nested
    @DisplayName("Timestamp Tests")
    class TimestampTests {

        @Test
        @DisplayName("Should set processedAt timestamp")
        void shouldSetProcessedAtTimestamp() {
            LocalDateTime now = LocalDateTime.now();
            transaction.setProcessedAt(now);
            assertEquals(now, transaction.getProcessedAt());
        }

        @Test
        @DisplayName("Should set transactionDate timestamp")
        void shouldSetTransactionDateTimestamp() {
            LocalDateTime now = LocalDateTime.now();
            transaction.setTransactionDate(now);
            assertEquals(now, transaction.getTransactionDate());
        }
    }
}
