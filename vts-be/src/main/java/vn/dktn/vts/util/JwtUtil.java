package vn.dktn.vts.util;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.security.Key;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.Date;

@Component
public class JwtUtil {
    @Value("${jwt.secret}")
    private String secret;

    @Value("${jwt.expiration}")
    private Long expiration;

    private Key getSigningKey() {
        return Keys.hmacShaKeyFor(secret.getBytes());
    }

    // Original method - kept for backward compatibility (defaults to no premium)
    public String generateToken(String email, String role, Long userId) {
        return generateToken(email, role, userId, false, null);
    }

    // Method with isPremium parameter (backward compatible)
    public String generateToken(String email, String role, Long userId, boolean isPremium) {
        return generateToken(email, role, userId, isPremium, null);
    }

    // New method with premiumExpiryDate parameter
    public String generateToken(String email, String role, Long userId, boolean isPremium,
            LocalDateTime premiumExpiryDate) {
        var builder = Jwts.builder()
                .setSubject(email)
                .claim("role", role)
                .claim("userId", userId)
                .claim("isPremium", isPremium);

        // Add premium expiry date if user is premium
        if (isPremium && premiumExpiryDate != null) {
            // Convert LocalDateTime to epoch millis for JWT compatibility
            long expiryMillis = premiumExpiryDate.atZone(ZoneId.systemDefault()).toInstant().toEpochMilli();
            builder.claim("premiumExpiryDate", expiryMillis);
        }

        return builder
                .setIssuedAt(new Date())
                .setExpiration(new Date(System.currentTimeMillis() + expiration))
                .signWith(getSigningKey(), SignatureAlgorithm.HS512)
                .compact();
    }

    public Claims getClaimsFromToken(String token) {
        return Jwts.parserBuilder()
                .setSigningKey(getSigningKey())
                .build()
                .parseClaimsJws(token)
                .getBody();
    }

    public String getEmailFromToken(String token) {
        return getClaimsFromToken(token).getSubject();
    }

    // Phương thức lấy userId từ token
    public Long getUserIdFromToken(String token) {
        try {
            Claims claims = getClaimsFromToken(token);
            Object userIdClaim = claims.get("userId");
            if (userIdClaim != null) {
                if (userIdClaim instanceof Number) {
                    return ((Number) userIdClaim).longValue();
                } else {
                    return Long.valueOf(userIdClaim.toString());
                }
            }
            return null;
        } catch (Exception e) {
            throw new RuntimeException("Không thể lấy userId từ token: " + e.getMessage());
        }
    }

    public String getRoleFromToken(String token) {
        return (String) getClaimsFromToken(token).get("role");
    }

    // Get premium status from token
    public boolean getPremiumFromToken(String token) {
        try {
            Boolean isPremium = (Boolean) getClaimsFromToken(token).get("isPremium");
            return isPremium != null && isPremium;
        } catch (Exception e) {
            return false;
        }
    }

    // Get premium expiry date from token (returns epoch millis or null)
    public Long getPremiumExpiryDateFromToken(String token) {
        try {
            Object expiryDate = getClaimsFromToken(token).get("premiumExpiryDate");
            if (expiryDate instanceof Number) {
                return ((Number) expiryDate).longValue();
            }
            return null;
        } catch (Exception e) {
            return null;
        }
    }

    public boolean validateToken(String token) {
        try {
            getClaimsFromToken(token);
            return true;
        } catch (Exception e) {
            return false;
        }
    }
}
