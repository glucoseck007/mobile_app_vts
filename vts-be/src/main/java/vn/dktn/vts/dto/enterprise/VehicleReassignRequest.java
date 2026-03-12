package vn.dktn.vts.dto.enterprise;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Request DTO for reassigning a vehicle to a new user
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VehicleReassignRequest {

    // ID of existing user to reassign to (if createNewUser is false)
    private Long newUserId;

    // If true, create a new user with the details below
    private boolean createNewUser;

    // New user details (only used if createNewUser is true)
    private String newUserPhone;
    private String newUserFullName;
    private String newUserEmail;
}
