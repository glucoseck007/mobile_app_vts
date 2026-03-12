package vn.dktn.vts.dto.bus;

import lombok.*;
import vn.dktn.vts.entity.BusLocation;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BusLocationDTO {
    private Long id;
    private String locationName;
    private String routeCode;
    private String routeName;

    // Constructor để chuyển đổi từ Entity
    public static BusLocationDTO fromEntity(BusLocation entity) {
        return BusLocationDTO.builder()
                .id(entity.getId())
                .locationName(entity.getLocationName())
                .routeCode(entity.getRouteCode())
                .routeName(entity.getBusRoute() != null ? entity.getBusRoute().getRouteName() : null)
                .build();
    }
}
