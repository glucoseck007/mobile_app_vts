package vn.dktn.vts.dto.user;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import vn.dktn.vts.enums.LicenseType;

import java.time.LocalDate;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DriverLicenseRequest {
    private String licenseNumber;
    private String licenseClass;
    private LocalDate expiryDate;
    private LocalDate issueDate;
    private String issuedBy;
    private List<Integer> notifyDays;
    private LicenseType type;
}
