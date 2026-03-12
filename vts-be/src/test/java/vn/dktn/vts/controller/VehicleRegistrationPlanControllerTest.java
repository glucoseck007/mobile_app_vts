package vn.dktn.vts.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.http.MediaType;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.web.servlet.MockMvc;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanCreateRequest;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanModeratorRequest;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanResponse;
import vn.dktn.vts.service.VehicleRegistrationPlanService;

import org.springframework.test.context.ActiveProfiles;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@DisplayName("VehicleRegistrationPlanController Tests")
class VehicleRegistrationPlanControllerTest {

        @Autowired
        private MockMvc mockMvc;

        @MockBean
        private VehicleRegistrationPlanService planService;

        private ObjectMapper objectMapper;
        private VehicleRegistrationPlanResponse testPlanResponse;

        @BeforeEach
        void setUp() {
                objectMapper = new ObjectMapper();
                objectMapper.registerModule(new JavaTimeModule());

                testPlanResponse = VehicleRegistrationPlanResponse.builder()
                                .id(1L)
                                .plannedDate(LocalDate.now().plusDays(7))
                                .status("PENDING")
                                .createdAt(LocalDateTime.now())
                                .updatedAt(LocalDateTime.now())
                                .user(VehicleRegistrationPlanResponse.UserInfo.builder()
                                                .id(1L)
                                                .email("test@example.com")
                                                .build())
                                .vehicle(VehicleRegistrationPlanResponse.VehicleInfo.builder()
                                                .id(1L)
                                                .plateNumber("30A-12345")
                                                .vehicleType("CAR")
                                                .build())
                                .center(VehicleRegistrationPlanResponse.CenterInfo.builder()
                                                .id(1L)
                                                .name("Trung tâm đăng kiểm 1")
                                                .address("123 Đường ABC")
                                                .build())
                                .build();
        }

        @Nested
        @DisplayName("POST /api/registration-plans - Create Plan")
        class CreatePlanTests {

                @Test
                @WithMockUser(username = "1", roles = { "USER" })
                @DisplayName("Should create plan successfully")
                void createPlan_Success() throws Exception {
                        // Given
                        VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                                        .vehicleId(1L)
                                        .plannedDate(LocalDate.now().plusDays(7))
                                        .centerId(1L)
                                        .build();

                        when(planService.createPlan(any(VehicleRegistrationPlanCreateRequest.class)))
                                        .thenReturn(testPlanResponse);

                        // When/Then
                        mockMvc.perform(post("/api/registration-plans")
                                        .with(csrf())
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data.id").value(1))
                                        .andExpect(jsonPath("$.data.vehicle.id").value(1))
                                        .andExpect(jsonPath("$.data.vehicle.plateNumber").value("30A-12345"))
                                        .andExpect(jsonPath("$.data.center.id").value(1))
                                        .andExpect(jsonPath("$.data.center.name").value("Trung tâm đăng kiểm 1"));
                }

                @Test
                @DisplayName("Should return 401 when not authenticated")
                void createPlan_Unauthorized() throws Exception {
                        VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                                        .vehicleId(1L)
                                        .plannedDate(LocalDate.now().plusDays(7))
                                        .build();

                        mockMvc.perform(post("/api/registration-plans")
                                        .with(csrf())
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isUnauthorized());
                }

                @Test
                @WithMockUser(username = "1", roles = { "USER" })
                @DisplayName("Should return 400 when vehicleId is null")
                void createPlan_InvalidRequest_NullVehicleId() throws Exception {
                        VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                                        .vehicleId(null)
                                        .plannedDate(LocalDate.now().plusDays(7))
                                        .build();

                        mockMvc.perform(post("/api/registration-plans")
                                        .with(csrf())
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isBadRequest());
                }

                @Test
                @WithMockUser(username = "1", roles = { "USER" })
                @DisplayName("Should return 400 when plannedDate is null")
                void createPlan_InvalidRequest_NullPlannedDate() throws Exception {
                        VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                                        .vehicleId(1L)
                                        .plannedDate(null)
                                        .build();

                        mockMvc.perform(post("/api/registration-plans")
                                        .with(csrf())
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(objectMapper.writeValueAsString(request)))
                                        .andExpect(status().isBadRequest());
                }
        }

        @Nested
        @DisplayName("GET /api/registration-plans - Get My Plans")
        class GetMyPlansTests {

                @Test
                @WithMockUser(username = "1", roles = { "USER" })
                @DisplayName("Should return user's plans")
                void getMyPlans_Success() throws Exception {
                        List<VehicleRegistrationPlanResponse> plans = Arrays.asList(testPlanResponse);
                        when(planService.getUserPlans()).thenReturn(plans);

                        mockMvc.perform(get("/api/registration-plans"))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data").isArray())
                                        .andExpect(jsonPath("$.data[0].id").value(1))
                                        .andExpect(jsonPath("$.data[0].vehicle.plateNumber").value("30A-12345"));
                }

                @Test
                @WithMockUser(username = "1", roles = { "USER" })
                @DisplayName("Should return empty list when no plans")
                void getMyPlans_EmptyList() throws Exception {
                        when(planService.getUserPlans()).thenReturn(Collections.emptyList());

                        mockMvc.perform(get("/api/registration-plans"))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data").isArray())
                                        .andExpect(jsonPath("$.data").isEmpty());
                }

                @Test
                @DisplayName("Should return 401 when not authenticated")
                void getMyPlans_Unauthorized() throws Exception {
                        mockMvc.perform(get("/api/registration-plans"))
                                        .andExpect(status().isUnauthorized());
                }
        }

        @Nested
        @DisplayName("GET /api/registration-plans/{planId} - Get Plan By ID")
        class GetPlanByIdTests {

                @Test
                @WithMockUser(username = "1", roles = { "USER" })
                @DisplayName("Should return plan by id")
                void getPlanById_Success() throws Exception {
                        when(planService.getPlanById(1L)).thenReturn(testPlanResponse);

                        mockMvc.perform(get("/api/registration-plans/1"))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data.id").value(1))
                                        .andExpect(jsonPath("$.data.vehicle.id").value(1));
                }
        }

        @Nested
        @DisplayName("GET /api/registration-plans/all - Search Plans (Moderator)")
        class SearchPlansTests {

                @Test
                @WithMockUser(username = "1", roles = { "MODERATOR" })
                @DisplayName("Should search plans as moderator")
                void searchPlans_AsModerator_Success() throws Exception {
                        Page<VehicleRegistrationPlanResponse> planPage = new PageImpl<>(List.of(testPlanResponse));
                        when(planService.searchPlans(any(), anyBoolean(), any(), any(), any(), any(), any()))
                                        .thenReturn(planPage);

                        mockMvc.perform(get("/api/registration-plans/all")
                                        .param("pendingOnly", "true")
                                        .param("page", "0")
                                        .param("size", "10"))
                                        .andExpect(status().isOk())
                                        .andExpect(jsonPath("$.data").isArray())
                                        .andExpect(jsonPath("$.data[0].id").value(1));
                }

                @Test
                @WithMockUser(username = "1", roles = { "ADMIN" })
                @DisplayName("Should search plans as admin")
                void searchPlans_AsAdmin_Success() throws Exception {
                        Page<VehicleRegistrationPlanResponse> planPage = new PageImpl<>(List.of(testPlanResponse));
                        when(planService.searchPlans(any(), anyBoolean(), any(), any(), any(), any(), any()))
                                        .thenReturn(planPage);

                        mockMvc.perform(get("/api/registration-plans/all"))
                                        .andExpect(status().isOk());
                }

                @Test
                @DisplayName("Should return 401 when not authenticated")
                void searchPlans_Unauthorized() throws Exception {
                        mockMvc.perform(get("/api/registration-plans/all"))
                                        .andExpect(status().isUnauthorized());
                }
        }
}
