package vn.dktn.vts.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import vn.dktn.vts.dto.user.UserCreateRequest;
import vn.dktn.vts.dto.user.UserResponse;
import vn.dktn.vts.service.UserManagementService;

import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.List;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@DisplayName("UserController Tests")
class UserControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockBean
    private UserManagementService userManagementService;

    private ObjectMapper objectMapper;
    private UserResponse testUserResponse;

    @BeforeEach
    void setUp() {
        objectMapper = new ObjectMapper();
        objectMapper.findAndRegisterModules();

        testUserResponse = UserResponse.builder()
                .id(1L)
                .email("test@example.com")
                .username("testuser")
                .fullName("Test User")
                .phone("0123456789")
                .roleName("ROLE_USER")
                .active(true)
                .isPremium(false)
                .remainingPremiumDays(0L)
                .createdAt(LocalDateTime.now())
                .build();
    }

    @Nested
    @DisplayName("GET /api/admin/users/{id} - Get User By ID")
    class GetUserByIdTests {

        @Test
        @WithMockUser(username = "1", roles = { "ADMIN" })
        @DisplayName("Should allow ADMIN to get user by ID")
        void getUserById_AsAdmin_Success() throws Exception {
            when(userManagementService.getUserById(1L)).thenReturn(testUserResponse);

            mockMvc.perform(get("/api/admin/users/1"))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.id").value(1))
                    .andExpect(jsonPath("$.data.email").value("test@example.com"));
        }

        @Test
        @WithMockUser(username = "1", roles = { "USER" })
        @DisplayName("Should deny regular USER access to get user by ID")
        void getUserById_AsUser_Forbidden() throws Exception {
            mockMvc.perform(get("/api/admin/users/1"))
                    .andExpect(status().isForbidden());
        }

        @Test
        @WithMockUser(username = "1", roles = { "MODERATOR" })
        @DisplayName("Should deny MODERATOR access to get user by ID")
        void getUserById_AsModerator_Forbidden() throws Exception {
            mockMvc.perform(get("/api/admin/users/1"))
                    .andExpect(status().isForbidden());
        }

        @Test
        @WithMockUser(username = "1", roles = { "REGISTRATION_STAFF" })
        @DisplayName("Should deny REGISTRATION_STAFF access to get user by ID")
        void getUserById_AsRegistrationStaff_Forbidden() throws Exception {
            mockMvc.perform(get("/api/admin/users/1"))
                    .andExpect(status().isForbidden());
        }

        @Test
        @DisplayName("Should return 401 when not authenticated")
        void getUserById_Unauthenticated_Unauthorized() throws Exception {
            mockMvc.perform(get("/api/admin/users/1"))
                    .andExpect(status().isUnauthorized());
        }
    }

    @Nested
    @DisplayName("GET /api/admin/users - Get All Users")
    class GetAllUsersTests {

        @Test
        @WithMockUser(username = "1", roles = { "ADMIN" })
        @DisplayName("Should allow ADMIN to get all users")
        void getAllUsers_AsAdmin_Success() throws Exception {
            List<UserResponse> users = Arrays.asList(testUserResponse);
            // Mock the new method signature with nullable filter params
            when(userManagementService.getAllUsers(any(), any(), any())).thenReturn(users);

            mockMvc.perform(get("/api/admin/users"))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data").isArray())
                    .andExpect(jsonPath("$.data[0].id").value(1));
        }

        @Test
        @WithMockUser(username = "1", roles = { "USER" })
        @DisplayName("Should deny regular USER access to get all users")
        void getAllUsers_AsUser_Forbidden() throws Exception {
            mockMvc.perform(get("/api/admin/users"))
                    .andExpect(status().isForbidden());
        }

        @Test
        @DisplayName("Should return 401 when not authenticated")
        void getAllUsers_Unauthenticated_Unauthorized() throws Exception {
            mockMvc.perform(get("/api/admin/users"))
                    .andExpect(status().isUnauthorized());
        }
    }

    @Nested
    @DisplayName("GET /api/admin/users with filters - Search and Filter Users")
    class SearchAndFilterUsersTests {

        @Test
        @WithMockUser(username = "1", roles = { "ADMIN" })
        @DisplayName("Should filter users by search keyword")
        void getAllUsers_WithSearch_Success() throws Exception {
            List<UserResponse> users = Arrays.asList(testUserResponse);
            when(userManagementService.getAllUsers(null, null, null)).thenReturn(users);

            mockMvc.perform(get("/api/admin/users")
                    .param("search", "test"))
                    .andExpect(status().isOk());
        }

        @Test
        @WithMockUser(username = "1", roles = { "ADMIN" })
        @DisplayName("Should filter users by role")
        void getAllUsers_WithRoleFilter_Success() throws Exception {
            List<UserResponse> users = Arrays.asList(testUserResponse);
            when(userManagementService.getAllUsers(null, null, null)).thenReturn(users);

            mockMvc.perform(get("/api/admin/users")
                    .param("role", "ROLE_USER"))
                    .andExpect(status().isOk());
        }

        @Test
        @WithMockUser(username = "1", roles = { "ADMIN" })
        @DisplayName("Should filter users by active status")
        void getAllUsers_WithActiveFilter_Success() throws Exception {
            List<UserResponse> users = Arrays.asList(testUserResponse);
            when(userManagementService.getAllUsers(null, null, null)).thenReturn(users);

            mockMvc.perform(get("/api/admin/users")
                    .param("isActive", "true"))
                    .andExpect(status().isOk());
        }

        @Test
        @WithMockUser(username = "1", roles = { "ADMIN" })
        @DisplayName("Should combine multiple filters")
        void getAllUsers_WithMultipleFilters_Success() throws Exception {
            List<UserResponse> users = Arrays.asList(testUserResponse);
            when(userManagementService.getAllUsers(null, null, null)).thenReturn(users);

            mockMvc.perform(get("/api/admin/users")
                    .param("search", "nguyen")
                    .param("role", "ROLE_USER")
                    .param("isActive", "true"))
                    .andExpect(status().isOk());
        }
    }

    @Nested
    @DisplayName("POST /api/admin/users - Create User")
    class CreateUserTests {

        @Test
        @WithMockUser(username = "1", roles = { "ADMIN" })
        @DisplayName("Should allow ADMIN to create user")
        void createUser_AsAdmin_Success() throws Exception {
            UserCreateRequest request = UserCreateRequest.builder()
                    .email("newuser@example.com")
                    .password("password123")
                    .phone("0123456789")
                    .roleId(1L)
                    .fullName("New User")
                    .build();

            when(userManagementService.createUser(any(UserCreateRequest.class)))
                    .thenReturn(testUserResponse);

            mockMvc.perform(post("/api/admin/users")
                    .with(csrf())
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(objectMapper.writeValueAsString(request)))
                    .andExpect(status().isCreated())
                    .andExpect(jsonPath("$.data.id").value(1));
        }

        @Test
        @WithMockUser(username = "1", roles = { "USER" })
        @DisplayName("Should deny regular USER access to create user")
        void createUser_AsUser_Forbidden() throws Exception {
            UserCreateRequest request = UserCreateRequest.builder()
                    .email("newuser@example.com")
                    .password("password123")
                    .phone("0123456789")
                    .roleId(1L)
                    .fullName("New User")
                    .build();

            mockMvc.perform(post("/api/admin/users")
                    .with(csrf())
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(objectMapper.writeValueAsString(request)))
                    .andExpect(status().isForbidden());
        }

        @Test
        @DisplayName("Should return 401 when not authenticated")
        void createUser_Unauthenticated_Unauthorized() throws Exception {
            UserCreateRequest request = UserCreateRequest.builder()
                    .email("newuser@example.com")
                    .password("password123")
                    .phone("0123456789")
                    .roleId(1L)
                    .fullName("New User")
                    .build();

            mockMvc.perform(post("/api/admin/users")
                    .with(csrf())
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(objectMapper.writeValueAsString(request)))
                    .andExpect(status().isUnauthorized());
        }
    }

    @Nested
    @DisplayName("DELETE /api/admin/users/{id} - Delete User")
    class DeleteUserTests {

        @Test
        @WithMockUser(username = "1", roles = { "ADMIN" })
        @DisplayName("Should allow ADMIN to delete user")
        void deleteUser_AsAdmin_Success() throws Exception {
            mockMvc.perform(delete("/api/admin/users/1")
                    .with(csrf()))
                    .andExpect(status().isOk());
        }

        @Test
        @WithMockUser(username = "1", roles = { "USER" })
        @DisplayName("Should deny regular USER access to delete user")
        void deleteUser_AsUser_Forbidden() throws Exception {
            mockMvc.perform(delete("/api/admin/users/1")
                    .with(csrf()))
                    .andExpect(status().isForbidden());
        }

        @Test
        @DisplayName("Should return 401 when not authenticated")
        void deleteUser_Unauthenticated_Unauthorized() throws Exception {
            mockMvc.perform(delete("/api/admin/users/1")
                    .with(csrf()))
                    .andExpect(status().isUnauthorized());
        }
    }

    @Nested
    @DisplayName("PATCH /api/admin/users/{id}/toggle-status - Toggle User Status")
    class ToggleUserStatusTests {

        @Test
        @WithMockUser(username = "1", roles = { "ADMIN" })
        @DisplayName("Should allow ADMIN to toggle user status")
        void toggleStatus_AsAdmin_Success() throws Exception {
            when(userManagementService.toggleUserStatus(1L)).thenReturn(testUserResponse);

            mockMvc.perform(patch("/api/admin/users/1/toggle-status")
                    .with(csrf()))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.id").value(1));
        }

        @Test
        @WithMockUser(username = "1", roles = { "USER" })
        @DisplayName("Should deny regular USER access to toggle user status")
        void toggleStatus_AsUser_Forbidden() throws Exception {
            mockMvc.perform(patch("/api/admin/users/1/toggle-status")
                    .with(csrf()))
                    .andExpect(status().isForbidden());
        }

        @Test
        @DisplayName("Should return 401 when not authenticated")
        void toggleStatus_Unauthenticated_Unauthorized() throws Exception {
            mockMvc.perform(patch("/api/admin/users/1/toggle-status")
                    .with(csrf()))
                    .andExpect(status().isUnauthorized());
        }
    }
}
