package vn.dktn.vts.util;

import io.jsonwebtoken.Claims;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.TestPropertySource;

import java.time.LocalDateTime;
import java.time.ZoneId;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@ActiveProfiles("test")
@TestPropertySource(properties = {
        "jwt.secret=MyUltraSuperSecretKey_1234567890_ABCDEFGHIJKLMNOPQRSTUVWXYZ_0987654321",
        "jwt.expiration=86400000"
})
@DisplayName("JwtUtil Premium Claim Tests")
class JwtUtilPremiumTest {

    @Autowired
    private JwtUtil jwtUtil;

    @Nested
    @DisplayName("generateToken with isPremium tests")
    class GenerateTokenWithPremiumTests {

        @Test
        @DisplayName("Should include isPremium=true claim when user is premium")
        void shouldIncludePremiumTrueClaimWhenPremium() {
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L, true);

            assertNotNull(token);
            assertTrue(jwtUtil.getPremiumFromToken(token));
        }

        @Test
        @DisplayName("Should include isPremium=false claim when user is not premium")
        void shouldIncludePremiumFalseClaimWhenNotPremium() {
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L, false);

            assertNotNull(token);
            assertFalse(jwtUtil.getPremiumFromToken(token));
        }
    }

    @Nested
    @DisplayName("generateToken with premiumExpiryDate tests")
    class GenerateTokenWithExpiryDateTests {

        @Test
        @DisplayName("Should include premiumExpiryDate claim when user is premium with expiry date")
        void shouldIncludeExpiryDateWhenPremiumWithExpiryDate() {
            LocalDateTime expiryDate = LocalDateTime.now().plusDays(30);
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L, true, expiryDate);

            assertNotNull(token);
            Long expiryFromToken = jwtUtil.getPremiumExpiryDateFromToken(token);
            assertNotNull(expiryFromToken);

            // Convert back and verify it's approximately correct (within 1 second
            // tolerance)
            long expectedMillis = expiryDate.atZone(ZoneId.systemDefault()).toInstant().toEpochMilli();
            assertEquals(expectedMillis, expiryFromToken);
        }

        @Test
        @DisplayName("Should not include premiumExpiryDate claim when user is not premium")
        void shouldNotIncludeExpiryDateWhenNotPremium() {
            LocalDateTime expiryDate = LocalDateTime.now().plusDays(30);
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L, false, expiryDate);

            assertNotNull(token);
            assertFalse(jwtUtil.getPremiumFromToken(token));
            assertNull(jwtUtil.getPremiumExpiryDateFromToken(token));
        }

        @Test
        @DisplayName("Should not include premiumExpiryDate claim when expiry date is null")
        void shouldNotIncludeExpiryDateWhenNull() {
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L, true, null);

            assertNotNull(token);
            assertTrue(jwtUtil.getPremiumFromToken(token));
            assertNull(jwtUtil.getPremiumExpiryDateFromToken(token));
        }
    }

    @Nested
    @DisplayName("getPremiumFromToken tests")
    class GetPremiumFromTokenTests {

        @Test
        @DisplayName("Should return true for premium user token")
        void shouldReturnTrueForPremiumToken() {
            String token = jwtUtil.generateToken("premium@example.com", "ROLE_USER", 1L, true);

            boolean isPremium = jwtUtil.getPremiumFromToken(token);

            assertTrue(isPremium);
        }

        @Test
        @DisplayName("Should return false for non-premium user token")
        void shouldReturnFalseForNonPremiumToken() {
            String token = jwtUtil.generateToken("regular@example.com", "ROLE_USER", 1L, false);

            boolean isPremium = jwtUtil.getPremiumFromToken(token);

            assertFalse(isPremium);
        }
    }

    @Nested
    @DisplayName("getPremiumExpiryDateFromToken tests")
    class GetPremiumExpiryDateFromTokenTests {

        @Test
        @DisplayName("Should return expiry date for premium user with expiry date")
        void shouldReturnExpiryDateForPremiumUser() {
            LocalDateTime expiryDate = LocalDateTime.now().plusDays(15);
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L, true, expiryDate);

            Long expiryFromToken = jwtUtil.getPremiumExpiryDateFromToken(token);

            assertNotNull(expiryFromToken);
            long expectedMillis = expiryDate.atZone(ZoneId.systemDefault()).toInstant().toEpochMilli();
            assertEquals(expectedMillis, expiryFromToken);
        }

        @Test
        @DisplayName("Should return null for non-premium user")
        void shouldReturnNullForNonPremiumUser() {
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L, false);

            Long expiryFromToken = jwtUtil.getPremiumExpiryDateFromToken(token);

            assertNull(expiryFromToken);
        }

        @Test
        @DisplayName("Should return null for token without 4-parameter constructor")
        void shouldReturnNullForOldToken() {
            // Using the old constructor that doesn't set expiry date
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L, true);

            Long expiryFromToken = jwtUtil.getPremiumExpiryDateFromToken(token);

            assertNull(expiryFromToken);
        }
    }

    @Nested
    @DisplayName("Token validation with premium claim")
    class TokenValidationTests {

        @Test
        @DisplayName("Should validate token with premium claim")
        void shouldValidateTokenWithPremiumClaim() {
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L, true);

            assertTrue(jwtUtil.validateToken(token));
        }

        @Test
        @DisplayName("Should validate token with premium expiry date claim")
        void shouldValidateTokenWithPremiumExpiryDateClaim() {
            LocalDateTime expiryDate = LocalDateTime.now().plusDays(30);
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L, true, expiryDate);

            assertTrue(jwtUtil.validateToken(token));
        }

        @Test
        @DisplayName("Should include all claims in token with expiry date")
        void shouldIncludeAllClaimsInTokenWithExpiryDate() {
            LocalDateTime expiryDate = LocalDateTime.now().plusDays(30);
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 123L, true, expiryDate);

            Claims claims = jwtUtil.getClaimsFromToken(token);

            assertEquals("test@example.com", claims.getSubject());
            assertEquals("ROLE_USER", claims.get("role"));
            assertEquals(123, ((Number) claims.get("userId")).longValue());
            assertTrue((Boolean) claims.get("isPremium"));
            assertNotNull(claims.get("premiumExpiryDate"));
            assertEquals(
                    expiryDate.atZone(ZoneId.systemDefault()).toInstant().toEpochMilli(),
                    ((Number) claims.get("premiumExpiryDate")).longValue());
        }

        @Test
        @DisplayName("Should include all claims in token")
        void shouldIncludeAllClaimsInToken() {
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 123L, true);

            Claims claims = jwtUtil.getClaimsFromToken(token);

            assertEquals("test@example.com", claims.getSubject());
            assertEquals("ROLE_USER", claims.get("role"));
            assertEquals(123, ((Number) claims.get("userId")).longValue());
            assertTrue((Boolean) claims.get("isPremium"));
        }
    }

    @Nested
    @DisplayName("Backward compatibility tests")
    class BackwardCompatibilityTests {

        @Test
        @DisplayName("3-param constructor should work without premium")
        void threeParamConstructorShouldWork() {
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L);

            assertNotNull(token);
            assertTrue(jwtUtil.validateToken(token));
            assertFalse(jwtUtil.getPremiumFromToken(token));
            assertNull(jwtUtil.getPremiumExpiryDateFromToken(token));
        }

        @Test
        @DisplayName("4-param constructor should work with premium but no expiry")
        void fourParamConstructorShouldWork() {
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L, true);

            assertNotNull(token);
            assertTrue(jwtUtil.validateToken(token));
            assertTrue(jwtUtil.getPremiumFromToken(token));
            assertNull(jwtUtil.getPremiumExpiryDateFromToken(token));
        }

        @Test
        @DisplayName("5-param constructor should work with premium and expiry")
        void fiveParamConstructorShouldWork() {
            LocalDateTime expiryDate = LocalDateTime.now().plusDays(30);
            String token = jwtUtil.generateToken("test@example.com", "ROLE_USER", 1L, true, expiryDate);

            assertNotNull(token);
            assertTrue(jwtUtil.validateToken(token));
            assertTrue(jwtUtil.getPremiumFromToken(token));
            assertNotNull(jwtUtil.getPremiumExpiryDateFromToken(token));
        }
    }
}
