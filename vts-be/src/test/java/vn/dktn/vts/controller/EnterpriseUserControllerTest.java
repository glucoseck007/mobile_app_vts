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
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import vn.dktn.vts.dto.enterprise.*;
import vn.dktn.vts.dto.vehicleregistration.VehicleRegistrationInfoResponse;
import vn.dktn.vts.enums.LicenseType;
import vn.dktn.vts.service.EnterpriseUserService;

import java.time.LocalDateTime;
import java.util.List;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class EnterpriseUserControllerTest {

        @Autowired
        private MockMvc mockMvc;

        @Autowired
        private ObjectMapper objectMapper;

        @MockBean
        private EnterpriseUserService enterpriseUserService;

        private ManagedUserResponse sampleManagedUser;
        private EnterpriseVehicleResponse sampleVehicle;

        @BeforeEach
        void setUp() {
                sampleManagedUser = ManagedUserResponse.builder()
                                .id(200L)
                                .email("managed@test.com")
                                .phone("0901234567")
                                .fullName("Test User")
                                .active(true)
                                .vehicleCount(2L)
                                .createdAt(LocalDateTime.now())
                                .build();

                sampleVehicle = EnterpriseVehicleResponse.builder()
                                .id(1000L)
                                .plateNumber("51A-12345")
                                .vehicleType(LicenseType.CAR)
                                .currentUserId(200L)
                                .currentUserPhone("0901234567")
                                .currentUserFullName("Test User")
                                .createdAt(LocalDateTime.now())
                                .build();
        }

        @Nested
        @DisplayName("Authorization tests")
        class AuthorizationTests {

                @Test
                @DisplayName("Should return 401 when not authenticated")
                void shouldReturn401WhenNotAuthenticated() throws Exception {
                        mockMvc.perform(get("/api/enterprise/users"))
                                        .andExpect(status().isUnauthorized());
                }

                @Test
                @WithMockUser(username = "1", roles = { "USER" })
                @DisplayName("Should return 403 when user is not enterprise user")
                void shouldReturn403WhenNotEnterpriseUser() throws Exception {
                        mockMvc.perform(get("/api/enterprise/users"))
                                        .andExpect(status().isForbidden());
                }
        }

        @Nested
        @DisplayName("User management endpoints")
        class UserManagementTests {

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should get all managed users")
                void shouldGetAllManagedUsers() throws Exception {
                        when(enterpriseUserService.getManagedUsers(any(), any()))
                                        .thenReturn(List.of(sampleManagedUser));

                        mockMvc.perform(get("/api/enterprise/users"))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data").isArray())
                                        .andExpect(jsonPath("$.data[0].id").value(200))
                                        .andExpect(jsonPath("$.data[0].phone").value("0901234567"));
                }

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should get paginated managed users")
                void shouldGetPaginatedManagedUsers() throws Exception {
                        when(enterpriseUserService.getManagedUsers(any(), any(), any()))
                                        .thenReturn(new PageImpl<>(List.of(sampleManagedUser), PageRequest.of(0, 10),
                                                        1));

                        mockMvc.perform(get("/api/enterprise/users")
                                        .param("page", "0")
                                        .param("size", "10"))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data.content").isArray())
                                        .andExpect(jsonPath("$.data.content[0].id").value(200));
                }

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should get managed user by ID")
                void shouldGetManagedUserById() throws Exception {
                        when(enterpriseUserService.getManagedUserById(200L)).thenReturn(sampleManagedUser);

                        mockMvc.perform(get("/api/enterprise/users/200"))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data.id").value(200))
                                        .andExpect(jsonPath("$.data.fullName").value("Test User"));
                }

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should create managed user")
                void shouldCreateManagedUser() throws Exception {
                        ManagedUserCreateRequest request = ManagedUserCreateRequest.builder()
                                        .phone("0909999888")
                                        .fullName("New User")
                                        .email("new@test.com")
                                        .build();

                        when(enterpriseUserService.createManagedUser(any())).thenReturn(sampleManagedUser);

                        mockMvc.perform(post("/api/enterprise/users")
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isCreated())
                                        .andExpect(jsonPath("$.data.id").value(200));
                }

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should update managed user")
                void shouldUpdateManagedUser() throws Exception {
                        ManagedUserUpdateRequest request = ManagedUserUpdateRequest.builder()
                                        .fullName("Updated Name")
                                        .build();

                        when(enterpriseUserService.updateManagedUser(eq(200L), any())).thenReturn(sampleManagedUser);

                        mockMvc.perform(put("/api/enterprise/users/200")
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data.id").value(200));
                }

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should delete managed user")
                void shouldDeleteManagedUser() throws Exception {
                        doNothing().when(enterpriseUserService).deleteManagedUser(200L);

                        mockMvc.perform(delete("/api/enterprise/users/200"))
                                        .andExpect(status().isOk());

                        verify(enterpriseUserService).deleteManagedUser(200L);
                }
        }

        @Nested
        @DisplayName("Excel import endpoints")
        class ExcelImportTests {

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should import users from Excel")
                void shouldImportUsersFromExcel() throws Exception {
                        ExcelImportResponse response = ExcelImportResponse.builder()
                                        .totalRows(5)
                                        .successCount(4)
                                        .failureCount(1)
                                        .errors(List.of(ExcelImportResponse.ImportError.builder()
                                                        .rowNumber(3)
                                                        .plateNumber("51A-99999")
                                                        .errorMessage("Plate number already exists")
                                                        .build()))
                                        .build();

                        when(enterpriseUserService.importUsersFromExcel(any())).thenReturn(response);

                        MockMultipartFile file = new MockMultipartFile(
                                        "file",
                                        "test.xlsx",
                                        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                                        "test content".getBytes());

                        mockMvc.perform(multipart("/api/enterprise/import").file(file))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data.totalRows").value(5))
                                        .andExpect(jsonPath("$.data.successCount").value(4))
                                        .andExpect(jsonPath("$.data.failureCount").value(1));
                }

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should download import template")
                void shouldDownloadImportTemplate() throws Exception {
                        byte[] templateData = "Excel template content".getBytes();
                        when(enterpriseUserService.generateImportTemplate()).thenReturn(templateData);

                        mockMvc.perform(get("/api/enterprise/import/template"))
                                        .andExpect(status().isOk())
                                        .andExpect(header().string("Content-Disposition",
                                                        org.hamcrest.Matchers.containsString("attachment")));
                }
        }

        @Nested
        @DisplayName("Vehicle management endpoints")
        class VehicleManagementTests {

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should get all enterprise vehicles")
                void shouldGetAllEnterpriseVehicles() throws Exception {
                        when(enterpriseUserService.getEnterpriseVehicles(any(), any(), any()))
                                        .thenReturn(List.of(sampleVehicle));

                        mockMvc.perform(get("/api/enterprise/vehicles"))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data").isArray())
                                        .andExpect(jsonPath("$.data[0].plateNumber").value("51A-12345"));
                }

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should create enterprise vehicle")
                void shouldCreateEnterpriseVehicle() throws Exception {
                        EnterpriseVehicleCreateRequest request = EnterpriseVehicleCreateRequest.builder()
                                        .userId(200L)
                                        .plateNumber("51A-99999")
                                        .vehicleType(LicenseType.CAR)
                                        .build();

                        when(enterpriseUserService.createEnterpriseVehicle(any())).thenReturn(sampleVehicle);

                        mockMvc.perform(post("/api/enterprise/vehicles")
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isCreated())
                                        .andExpect(jsonPath("$.data.id").value(1000));
                }

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should reassign vehicle")
                void shouldReassignVehicle() throws Exception {
                        VehicleReassignRequest request = VehicleReassignRequest.builder()
                                        .createNewUser(false)
                                        .newUserId(300L)
                                        .build();

                        when(enterpriseUserService.reassignVehicle(eq(1000L), any())).thenReturn(sampleVehicle);

                        mockMvc.perform(put("/api/enterprise/vehicles/1000/reassign")
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data.id").value(1000));
                }

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should delete enterprise vehicle")
                void shouldDeleteEnterpriseVehicle() throws Exception {
                        doNothing().when(enterpriseUserService).deleteEnterpriseVehicle(1000L);

                        mockMvc.perform(delete("/api/enterprise/vehicles/1000"))
                                        .andExpect(status().isOk());

                        verify(enterpriseUserService).deleteEnterpriseVehicle(1000L);
                }
        }

        @Nested
        @DisplayName("Registration info endpoints")
        class RegistrationInfoTests {

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should get all registration info")
                void shouldGetAllRegistrationInfo() throws Exception {
                        VehicleRegistrationInfoResponse infoResponse = VehicleRegistrationInfoResponse.builder()
                                        .id(500L)
                                        .userId(200L)
                                        .plateNumber("51A-12345")
                                        .build();

                        when(enterpriseUserService.getAllManagedRegistrationInfo(any()))
                                        .thenReturn(new PageImpl<>(List.of(infoResponse), PageRequest.of(0, 10), 1));

                        mockMvc.perform(get("/api/enterprise/registration-info"))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data.content").isArray())
                                        .andExpect(jsonPath("$.data.content[0].plateNumber").value("51A-12345"));
                }

                @Test
                @WithMockUser(username = "100", roles = { "ENTERPRISE_USER" })
                @DisplayName("Should get registration info for managed user")
                void shouldGetRegistrationInfoForManagedUser() throws Exception {
                        VehicleRegistrationInfoResponse infoResponse = VehicleRegistrationInfoResponse.builder()
                                        .id(500L)
                                        .userId(200L)
                                        .plateNumber("51A-12345")
                                        .build();

                        when(enterpriseUserService.getManagedUserRegistrationInfo(200L))
                                        .thenReturn(List.of(infoResponse));

                        mockMvc.perform(get("/api/enterprise/users/200/registration-info"))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data").isArray())
                                        .andExpect(jsonPath("$.data[0].plateNumber").value("51A-12345"));
                }
        }
}
