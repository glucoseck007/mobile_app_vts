package vn.dktn.vts.scripts;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;
import org.junit.jupiter.api.Test;

import java.security.Key;
import java.util.Date;

/**
 * Run with: mvn test -Dtest=GenerateJwtTest -q
 */
class GenerateJwtTest {

    private static final String SECRET = "MyUltraSuperSecretKey_1234567890_ABCDEFGHIJKLMNOPQRSTUVWXYZ_0987654321";
    private static final long EXPIRATION = 86400000L;

    @Test
    void generateJwtForUser0() {
        Long userId = 0L;
        String email = "admin0@vts.local";
        String role = "ROLE_ADMIN";
        boolean isPremium = false;

        Key signingKey = Keys.hmacShaKeyFor(SECRET.getBytes());

        String jwt = Jwts.builder()
                .setSubject(email)
                .claim("role", role)
                .claim("userId", userId)
                .claim("isPremium", isPremium)
                .setIssuedAt(new Date())
                .setExpiration(new Date(System.currentTimeMillis() + EXPIRATION))
                .signWith(signingKey, SignatureAlgorithm.HS512)
                .compact();

        System.out.println("\n========================================");
        System.out.println("  JWT Token for User ID 0");
        System.out.println("========================================");
        System.out.println("  User ID: " + userId);
        System.out.println("  Email: " + email);
        System.out.println("  Role: " + role);
        System.out.println("  Premium: " + isPremium);
        System.out.println("  Expires: " + new Date(System.currentTimeMillis() + EXPIRATION));
        System.out.println("========================================\n");
        System.out.println(jwt);
        System.out.println("\n========================================\n");
    }
}
