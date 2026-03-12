package vn.dktn.vts.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import vn.dktn.vts.entity.User;

public interface UserRepository extends JpaRepository<User, Long> {

    boolean existsByEmail(String email);

    Optional<User> findByEmail(String email);

    @Query("SELECT u FROM User u JOIN u.userProfile up WHERE up.username = :username")
    Optional<User> findByUsername(@Param("username") String username);

    // Find user by phone - exact match only
    @Query("SELECT u FROM User u JOIN u.userProfile up WHERE up.phone = :phone")
    Optional<User> findByPhone(@Param("phone") String phone);

    // Check if username exists
    @Query("SELECT CASE WHEN COUNT(u) > 0 THEN true ELSE false END FROM User u JOIN u.userProfile up WHERE up.username = :username")
    boolean existsByUsername(@Param("username") String username);

    // Check if phone exists
    @Query("SELECT CASE WHEN COUNT(u) > 0 THEN true ELSE false END FROM User u JOIN u.userProfile up WHERE up.phone = :phone")
    boolean existsByPhone(@Param("phone") String phone);

    // Thống kê số lượng người dùng theo trạng thái kích hoạt
    long countByActive(boolean active);

    // Enterprise user management
    List<User> findByManagedById(Long managerId);

    Page<User> findByManagedById(Long managerId, Pageable pageable);

//    long countByManagedById(Long managerId);

//    boolean existsByIdAndManagedById(Long userId, Long managerId);

    @Query("SELECT u FROM User u JOIN u.userProfile up " +
            "WHERE (" +
            " (:search IS NULL OR LOWER(u.email) LIKE LOWER(CONCAT('%', REPLACE(REPLACE(:search, '\\', '\\\\'), '%', '\\%'), '%')) ESCAPE '\\') " +
            "OR (:search IS NULL OR LOWER(up.phone) LIKE LOWER(CONCAT('%', REPLACE(REPLACE(:search, '\\', '\\\\'), '%', '\\%'), '%')) ESCAPE '\\') " +
            "OR (:search IS NULL OR LOWER(up.username) LIKE LOWER(CONCAT('%', REPLACE(REPLACE(:search, '\\', '\\\\'), '%', '\\%'), '%')) ESCAPE '\\') " +
            "OR (:search IS NULL OR LOWER(up.fullName) LIKE LOWER(CONCAT('%', REPLACE(REPLACE(:search, '\\', '\\\\'), '%', '\\%'), '%')) ESCAPE '\\') " +
            ")" +
            "AND u.managedBy.id = :managedById " +
            "AND (:active IS NULL OR u.active = :active)")
    Page<User> findBySearchAndStatus(
            @Param("managedById") Long managerId,
            @Param("search") String search,
            @Param("active") Boolean isActive,
            Pageable pageable
    );

}
