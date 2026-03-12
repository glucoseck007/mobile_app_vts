package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.user.UserCreateRequest;
import vn.dktn.vts.dto.user.UserResponse;
import vn.dktn.vts.dto.user.UserUpdateRequest;
import vn.dktn.vts.service.UserManagementService;

import java.util.List;

@Slf4j
@Tag(name = "User Management", description = "Quản lý người dùng")
@RestController
@RequestMapping("/api/admin/users")
@RequiredArgsConstructor
@SecurityRequirement(name = "Bearer Authentication")
@PreAuthorize("hasRole('ADMIN')")
public class UserController {

    private final UserManagementService userManagementService;

    @Operation(summary = "Lấy danh sách người dùng với tùy chọn phân trang và lọc", description = """
            Lấy danh sách người dùng với các tùy chọn:
            - **search**: Tìm kiếm theo email, họ tên, số điện thoại (partial match)
            - **role**: Lọc theo vai trò (ROLE_ADMIN, ROLE_MODERATOR, ROLE_REGISTRATION_STAFF, ROLE_ENTERPRISE_USER, ROLE_USER)
            - **isActive**: Lọc theo trạng thái hoạt động (true/false)
            - **page**: Số trang (bắt đầu từ 0), để trống nếu không cần phân trang
            """)
    @GetMapping
    public ResponseEntity<ApiResponse<?>> getAllUsers(
            @Parameter(description = "Số trang (bắt đầu từ 0) - để trống nếu không cần phân trang", example = "0") @RequestParam(required = false) Integer page,
            @Parameter(description = "Số lượng bản ghi trên mỗi trang", example = "10") @RequestParam(defaultValue = "10") int size,
            @Parameter(description = "Trường sắp xếp", example = "createdAt") @RequestParam(defaultValue = "createdAt") String sortBy,
            @Parameter(description = "Hướng sắp xếp", example = "desc") @RequestParam(defaultValue = "desc") String sortDir,
            @Parameter(description = "Tìm kiếm theo email, họ tên, số điện thoại", example = "nguyen") @RequestParam(required = false) String search,
            @Parameter(description = "Lọc theo vai trò", example = "ROLE_USER") @RequestParam(required = false) String role,
            @Parameter(description = "Lọc theo trạng thái hoạt động", example = "true") @RequestParam(required = false) Boolean isActive) {
        // If page parameter is not provided, return all users without pagination
        if (page == null) {
            log.info("REST request to get all users without pagination, search: {}, role: {}, isActive: {}",
                    search, role, isActive);
            List<UserResponse> users = userManagementService.getAllUsers(search, role, isActive);
            return ResponseEntity.ok(
                    ApiResponse.<List<UserResponse>>builder()
                            .status(ApiResponse.Status.builder()
                                    .code(200)
                                    .message("Lấy danh sách người dùng thành công")
                                    .build())
                            .data(users)
                            .meta(ApiResponse.Meta.builder()
                                    .totalElements((long) users.size())
                                    .build())
                            .build());
        }

        // If page parameter is provided, return paginated results
        log.info(
                "REST request to get users with pagination - page: {}, size: {}, sortBy: {}, sortDir: {}, search: {}, role: {}, isActive: {}",
                page, size, sortBy, sortDir, search, role, isActive);

        Sort sort = sortDir.equalsIgnoreCase("desc") ? Sort.by(sortBy).descending() : Sort.by(sortBy).ascending();
        Pageable pageable = PageRequest.of(page, size, sort);

        Page<UserResponse> users = userManagementService.getAllUsers(pageable, search, role, isActive);

        return ResponseEntity.ok(
                ApiResponse.success(users, "Lấy danh sách người dùng thành công"));
    }

    @Operation(summary = "Lấy thông tin chi tiết người dùng theo ID")
    @GetMapping("/{userId}")
    public ResponseEntity<ApiResponse<UserResponse>> getUserById(
            @Parameter(description = "ID của người dùng", required = true) @PathVariable Long userId) {
        log.info("REST request to get user by ID: {}", userId);
        UserResponse user = userManagementService.getUserById(userId);
        return ResponseEntity.ok(
                ApiResponse.success(user, "Lấy thông tin người dùng thành công"));
    }

    @Operation(summary = "Tạo người dùng mới")
    @PostMapping
    public ResponseEntity<ApiResponse<UserResponse>> createUser(
            @Valid @RequestBody UserCreateRequest request) {
        log.info("REST request to create new user with email: {}", request.getEmail());
        UserResponse createdUser = userManagementService.createUser(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(
                ApiResponse.success(createdUser, "Tạo người dùng mới thành công"));
    }

    @Operation(summary = "Cập nhật thông tin người dùng")
    @PutMapping("/{userId}")
    public ResponseEntity<ApiResponse<UserResponse>> updateUser(
            @Parameter(description = "ID của người dùng", required = true) @PathVariable Long userId,
            @Valid @RequestBody UserUpdateRequest request) {
        log.info("REST request to update user with ID: {}", userId);
        UserResponse updatedUser = userManagementService.updateUser(userId, request);
        return ResponseEntity.ok(
                ApiResponse.success(updatedUser, "Cập nhật thông tin người dùng thành công"));
    }

    @Operation(summary = "Xóa người dùng (soft delete)")
    @DeleteMapping("/{userId}")
    public ResponseEntity<ApiResponse<Void>> deleteUser(
            @Parameter(description = "ID của người dùng", required = true) @PathVariable Long userId) {
        log.info("REST request to delete user with ID: {}", userId);
        userManagementService.deleteUser(userId);
        return ResponseEntity.ok(
                ApiResponse.success(null, "Xóa người dùng thành công"));
    }

    @Operation(summary = "Kích hoạt/vô hiệu hóa người dùng")
    @PatchMapping("/{userId}/toggle-status")
    public ResponseEntity<ApiResponse<UserResponse>> toggleUserStatus(
            @Parameter(description = "ID của người dùng", required = true) @PathVariable Long userId) {
        log.info("REST request to toggle status for user with ID: {}", userId);
        UserResponse updatedUser = userManagementService.toggleUserStatus(userId);
        return ResponseEntity.ok(
                ApiResponse.success(updatedUser, "Thay đổi trạng thái người dùng thành công"));
    }
}
