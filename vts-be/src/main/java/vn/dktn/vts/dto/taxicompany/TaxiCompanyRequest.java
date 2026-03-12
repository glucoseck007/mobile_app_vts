package vn.dktn.vts.dto.taxicompany;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class TaxiCompanyRequest {
    @NotBlank(message = "Company name is required")
    private String name;

    @Positive(message = "Fleet size must be a positive number")
    private Integer fleetSize;

    private String hotline;
}
