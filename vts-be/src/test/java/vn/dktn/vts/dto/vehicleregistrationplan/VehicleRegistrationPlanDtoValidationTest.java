package vn.dktn.vts.dto.vehicleregistrationplan;

import jakarta.validation.ConstraintViolation;
import jakarta.validation.Validation;
import jakarta.validation.Validator;
import jakarta.validation.ValidatorFactory;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;

@DisplayName("VehicleRegistrationPlan DTO Validation Tests")
class VehicleRegistrationPlanDtoValidationTest {

    private Validator validator;

    @BeforeEach
    void setUp() {
        ValidatorFactory factory = Validation.buildDefaultValidatorFactory();
        validator = factory.getValidator();
    }

    @Nested
    @DisplayName("VehicleRegistrationPlanCreateRequest Validation")
    class CreateRequestValidationTests {

        @Test
        @DisplayName("Should pass validation with valid request")
        void validRequest() {
            VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                    .vehicleId(1L)
                    .plannedDate(LocalDate.now().plusDays(7))
                    .centerId(1L)
                    .build();

            Set<ConstraintViolation<VehicleRegistrationPlanCreateRequest>> violations = validator.validate(request);
            assertThat(violations).isEmpty();
        }

        @Test
        @DisplayName("Should fail validation when vehicleId is null")
        void invalidRequest_NullVehicleId() {
            VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                    .vehicleId(null)
                    .plannedDate(LocalDate.now().plusDays(7))
                    .centerId(1L)
                    .build();

            Set<ConstraintViolation<VehicleRegistrationPlanCreateRequest>> violations = validator.validate(request);
            assertThat(violations).hasSize(1);
            assertThat(violations.iterator().next().getPropertyPath().toString()).isEqualTo("vehicleId");
        }

        @Test
        @DisplayName("Should fail validation when plannedDate is null")
        void invalidRequest_NullPlannedDate() {
            VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                    .vehicleId(1L)
                    .plannedDate(null)
                    .centerId(1L)
                    .build();

            Set<ConstraintViolation<VehicleRegistrationPlanCreateRequest>> violations = validator.validate(request);
            assertThat(violations).hasSize(1);
            assertThat(violations.iterator().next().getPropertyPath().toString()).isEqualTo("plannedDate");
        }

        @Test
        @DisplayName("Should fail validation when centerId is null")
        void invalidRequest_NullCenterId() {
            VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                    .vehicleId(1L)
                    .plannedDate(LocalDate.now().plusDays(7))
                    .centerId(null)
                    .build();

            Set<ConstraintViolation<VehicleRegistrationPlanCreateRequest>> violations = validator.validate(request);
            assertThat(violations).hasSize(1);
            assertThat(violations.iterator().next().getPropertyPath().toString()).isEqualTo("centerId");
        }

        @Test
        @DisplayName("Should fail validation when all required fields are null")
        void invalidRequest_AllNull() {
            VehicleRegistrationPlanCreateRequest request = VehicleRegistrationPlanCreateRequest.builder()
                    .vehicleId(null)
                    .plannedDate(null)
                    .centerId(null)
                    .build();

            Set<ConstraintViolation<VehicleRegistrationPlanCreateRequest>> violations = validator.validate(request);
            assertThat(violations).hasSize(3);
        }
    }

    @Nested
    @DisplayName("VehicleRegistrationPlanModeratorRequest Validation")
    class ModeratorRequestValidationTests {

        @Test
        @DisplayName("Should pass validation with accept=true")
        void validRequest_Accept() {
            VehicleRegistrationPlanModeratorRequest request = VehicleRegistrationPlanModeratorRequest.builder()
                    .accept(true)
                    .note("Approved")
                    .build();

            Set<ConstraintViolation<VehicleRegistrationPlanModeratorRequest>> violations = validator.validate(request);
            assertThat(violations).isEmpty();
        }

        @Test
        @DisplayName("Should pass validation with accept=true without note")
        void validRequest_AcceptWithoutNote() {
            VehicleRegistrationPlanModeratorRequest request = VehicleRegistrationPlanModeratorRequest.builder()
                    .accept(true)
                    .build();

            Set<ConstraintViolation<VehicleRegistrationPlanModeratorRequest>> violations = validator.validate(request);
            assertThat(violations).isEmpty();
        }

        @Test
        @DisplayName("Should pass validation with accept=false and note")
        void validRequest_RejectWithNote() {
            VehicleRegistrationPlanModeratorRequest request = VehicleRegistrationPlanModeratorRequest.builder()
                    .accept(false)
                    .note("Không đủ điều kiện")
                    .build();

            Set<ConstraintViolation<VehicleRegistrationPlanModeratorRequest>> violations = validator.validate(request);
            assertThat(violations).isEmpty();
        }

        @Test
        @DisplayName("Should fail validation when accept is null")
        void invalidRequest_NullAccept() {
            VehicleRegistrationPlanModeratorRequest request = VehicleRegistrationPlanModeratorRequest.builder()
                    .accept(null)
                    .note("Some note")
                    .build();

            Set<ConstraintViolation<VehicleRegistrationPlanModeratorRequest>> violations = validator.validate(request);
            assertThat(violations).hasSize(1);
            assertThat(violations.iterator().next().getPropertyPath().toString()).isEqualTo("accept");
        }
    }

    @Nested
    @DisplayName("VehicleRegistrationPlanResponse Tests")
    class ResponseTests {

        @Test
        @DisplayName("Should build response with all fields")
        void buildResponse_AllFields() {
            VehicleRegistrationPlanResponse response = VehicleRegistrationPlanResponse.builder()
                    .id(1L)
                    .vehicle(VehicleRegistrationPlanResponse.VehicleInfo.builder()
                            .id(1L)
                            .plateNumber("30A-12345")
                            .vehicleType("CAR")
                            .build())
                    .user(VehicleRegistrationPlanResponse.UserInfo.builder()
                            .id(1L)
                            .email("test@example.com")
                            .build())
                    .plannedDate(LocalDate.now())
                    .status("PENDING")
                    .note("Test note")
                    .center(VehicleRegistrationPlanResponse.CenterInfo.builder()
                            .id(1L)
                            .name("Trung tâm 1")
                            .address("123 ABC")
                            .build())
                    .build();

            assertThat(response.getId()).isEqualTo(1L);
            assertThat(response.getVehicle().getPlateNumber()).isEqualTo("30A-12345");
            assertThat(response.getStatus()).isEqualTo("PENDING");
            assertThat(response.getCenter().getId()).isEqualTo(1L);
            assertThat(response.getCenter().getName()).isEqualTo("Trung tâm 1");
        }

        @Test
        @DisplayName("Should build response without optional fields")
        void buildResponse_WithoutOptionalFields() {
            VehicleRegistrationPlanResponse response = VehicleRegistrationPlanResponse.builder()
                    .id(1L)
                    .vehicle(VehicleRegistrationPlanResponse.VehicleInfo.builder().id(1L).build())
                    .status("PENDING")
                    .build();

            assertThat(response.getId()).isEqualTo(1L);
            assertThat(response.getCenter()).isNull();
            assertThat(response.getNote()).isNull();
        }
    }
}
