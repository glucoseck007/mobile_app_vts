package vn.dktn.vts.dto.taxicompany;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class TaxiCompanyResponse {
    private Long id;
    private String name;
    private Integer fleetSize;
    private String hotline;
}
