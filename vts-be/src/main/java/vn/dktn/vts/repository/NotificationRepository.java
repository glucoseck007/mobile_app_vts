package vn.dktn.vts.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.dktn.vts.entity.Notification;
import vn.dktn.vts.entity.User;

import java.util.List;

public interface NotificationRepository extends JpaRepository<Notification, Long> {
    List<Notification> findByUserOrderByCreatedAtDesc(User user);
}
