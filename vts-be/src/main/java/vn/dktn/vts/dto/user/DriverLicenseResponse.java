package vn.dktn.vts.dto.user;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import vn.dktn.vts.enums.LicenseType;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder(toBuilder = true)
@NoArgsConstructor
@AllArgsConstructor
public class DriverLicenseResponse {
    private Long id;
    private String licenseNumber;
    private String licenseClass;
    private LocalDate expiryDate;
    private LocalDate issueDate;
    private String issuedBy;
    private String frontImageUrl;
    private String backImageUrl;
    private List<Integer> notifyDays;
    private LicenseType type;
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime updatedAt;
}
