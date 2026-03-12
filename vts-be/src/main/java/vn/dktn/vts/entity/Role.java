package vn.dktn.vts.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Entity đại diện cho vai trò người dùng trong hệ thống
 * Sử dụng cho việc phân quyền
 *
 * @author VTS Team
 * @version 1.0
 */
@Entity
@Table(name = "roles")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Role {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Enumerated(EnumType.STRING)
    @Column(length = 20, unique = true)
    private RoleName name;

    public enum RoleName {
        ROLE_USER, // Người dùng thông thường
        ROLE_ADMIN, // Quản trị viên
        ROLE_MODERATOR, // Điều hành viên
        ROLE_REGISTRATION_STAFF, // Nhân viên trung tâm đăng kiểm (chỉ quản lý kế hoạch của trung tâm mình)
        ROLE_ENTERPRISE_USER // Người dùng doanh nghiệp (sử dụng cho tính năng doanh nghiệp trong tương lai)
    }

    public Role(RoleName name) {
        this.name = name;
    }
}
