package vn.dktn.vts.enums;

public enum LicenseType {
    CAR("Ô tô con"),
    MOTORBIKE("Xe máy"),
    TRUCK("Xe tải"),
    BUS("Xe khách"),
    TAXI("Xe taxi"),
    PICKUP_TRUCK("Xe bán tải"),
    VAN("Xe van"),
    OTHER("Loại khác");

    private final String displayName;

    LicenseType(String displayName) {
        this.displayName = displayName;
    }

    public String getDisplayName() {
        return displayName;
    }
}
