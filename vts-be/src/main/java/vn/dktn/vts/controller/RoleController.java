package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.entity.Role;
import vn.dktn.vts.repository.RoleRepository;

import java.util.List;

@RestController
@RequestMapping("/api/roles")
@RequiredArgsConstructor
@Tag(name = "Roles", description = "API quản lý vai trò người dùng")
public class RoleController {

    private final RoleRepository roleRepository;

    @GetMapping
    @Operation(summary = "Lấy danh sách tất cả các vai trò")
    public ResponseEntity<ApiResponse<List<RoleResponse>>> getAllRoles() {
        List<Role> roles = roleRepository.findAll();
        List<RoleResponse> roleResponses = roles.stream()
                .map(role -> new RoleResponse(role.getId(), role.getName().name(), getLabelForRole(role.getName())))
                .toList();
        return ResponseEntity.ok(ApiResponse.success(roleResponses));
    }

    private String getLabelForRole(Role.RoleName roleName) {
        return switch (roleName) {
            case ROLE_ADMIN -> "Quản trị viên";
            case ROLE_MODERATOR -> "Người kiểm duyệt";
            case ROLE_REGISTRATION_STAFF -> "Nhân viên đăng kiểm";
            case ROLE_ENTERPRISE_USER -> "Doanh nghiệp";
            case ROLE_USER -> "Người dùng";
        };
    }

    public record RoleResponse(Long id, String name, String label) {
    }
}
