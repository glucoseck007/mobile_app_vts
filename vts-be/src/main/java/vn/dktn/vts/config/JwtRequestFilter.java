package vn.dktn.vts.config;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import vn.dktn.vts.entity.User;
import vn.dktn.vts.repository.UserRepository;
import vn.dktn.vts.util.JwtUtil;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Component
public class JwtRequestFilter extends OncePerRequestFilter {

    @Autowired
    private JwtUtil jwtUtil;

    @Autowired
    private UserRepository userRepository;

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {

        final String authorizationHeader = request.getHeader("Authorization");

        Long userId = null;
        String jwt = null;

        if (authorizationHeader != null && authorizationHeader.startsWith("Bearer ")) {
            jwt = authorizationHeader.substring(7);
            try {
                // Extract userId from token instead of email
                userId = jwtUtil.getUserIdFromToken(jwt);
            } catch (Exception e) {
                // If userId extraction fails, try to get email for backward compatibility
                String email = jwtUtil.getEmailFromToken(jwt);
                if (email != null) {
                    // Store email as principal for backward compatibility
                    if (jwtUtil.validateToken(jwt)) {
                        List<SimpleGrantedAuthority> authorities = loadAuthoritiesFromDatabase(null, email);
                        UsernamePasswordAuthenticationToken authenticationToken = new UsernamePasswordAuthenticationToken(
                                email, null, authorities);
                        authenticationToken.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
                        SecurityContextHolder.getContext().setAuthentication(authenticationToken);
                    }
                    chain.doFilter(request, response);
                    return;
                }
            }
        }

        // Use userId as principal for authentication
        if (userId != null && jwtUtil.validateToken(jwt)) {
            // Load role from database for the user
            List<SimpleGrantedAuthority> authorities = loadAuthoritiesFromDatabase(userId, null);

            // Store userId as principal (converted to String)
            UsernamePasswordAuthenticationToken authenticationToken = new UsernamePasswordAuthenticationToken(
                    userId.toString(), null, authorities);
            authenticationToken.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
            SecurityContextHolder.getContext().setAuthentication(authenticationToken);
        }

        chain.doFilter(request, response);
    }

    /**
     * Load user's role from database and convert to Spring Security authorities
     */
    private List<SimpleGrantedAuthority> loadAuthoritiesFromDatabase(Long userId, String email) {
        List<SimpleGrantedAuthority> authorities = new ArrayList<>();
        try {
            Optional<User> userOpt;
            if (userId != null) {
                userOpt = userRepository.findById(userId);
            } else if (email != null) {
                userOpt = userRepository.findByEmail(email);
            } else {
                return authorities;
            }

            if (userOpt.isPresent()) {
                User user = userOpt.get();
                if (user.getRole() != null && user.getRole().getName() != null) {
                    String roleName = user.getRole().getName().name();
                    authorities.add(new SimpleGrantedAuthority(roleName));
                }
            }
        } catch (Exception e) {
            // Role loading failed, return empty authorities
        }
        return authorities;
    }
}
