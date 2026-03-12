package vn.dktn.vts.dto.vehicle;

import lombok.Data;

@Data
public class VehicleDetailsRequest {

    private String chassisNumber;

    private String engineNumber;

    private String color;

    private Integer manufactureYear;
}
