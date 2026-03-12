package vn.dktn.vts.dto.registrationcenter;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class RegistrationCenterDTO {
    private Long id;
    private String name;
    private String address;
    private String province;
    private String phone;
    private String email;
}
