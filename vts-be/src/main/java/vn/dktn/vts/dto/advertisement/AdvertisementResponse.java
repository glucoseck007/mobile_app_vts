package vn.dktn.vts.dto.advertisement;

import java.time.LocalDate;

/**
 * DTO cho response quảng cáo
 */
public class AdvertisementResponse {

    private Long id;
    private String title;
    private String imageUrl;
    private String linkUrl;
    private String position;
    private LocalDate startDate;
    private LocalDate endDate;
    private boolean isActive;

    // Constructors
    public AdvertisementResponse() {}

    public AdvertisementResponse(Long id, String title, String imageUrl, String linkUrl,
                               String position, LocalDate startDate, LocalDate endDate) {
        this.id = id;
        this.title = title;
        this.imageUrl = imageUrl;
        this.linkUrl = linkUrl;
        this.position = position;
        this.startDate = startDate;
        this.endDate = endDate;
        this.isActive = isCurrentlyActive();
    }

    /**
     * Kiểm tra quảng cáo có đang hoạt động không
     */
    public boolean isCurrentlyActive() {
        LocalDate now = LocalDate.now();
        return startDate != null && endDate != null &&
               !now.isBefore(startDate) && !now.isAfter(endDate);
    }

    // Getters and Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public String getLinkUrl() {
        return linkUrl;
    }

    public void setLinkUrl(String linkUrl) {
        this.linkUrl = linkUrl;
    }

    public String getPosition() {
        return position;
    }

    public void setPosition(String position) {
        this.position = position;
    }

    public LocalDate getStartDate() {
        return startDate;
    }

    public void setStartDate(LocalDate startDate) {
        this.startDate = startDate;
        this.isActive = isCurrentlyActive();
    }

    public LocalDate getEndDate() {
        return endDate;
    }

    public void setEndDate(LocalDate endDate) {
        this.endDate = endDate;
        this.isActive = isCurrentlyActive();
    }

    public boolean isActive() {
        return isActive;
    }

    public void setActive(boolean active) {
        isActive = active;
    }
}
