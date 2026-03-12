package vn.dktn.vts;

import jakarta.annotation.PostConstruct;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class VtsApplication {

    public static void main(String[] args) {
        SpringApplication.run(VtsApplication.class, args);
    }

    @PostConstruct
    public void envCheck() {
        System.out.println("APP_JWT_SECRET=" + System.getenv("APP_JWT_SECRET"));
        System.out.println("DB_HOST=" + System.getenv("DB_HOST"));
        System.out.println("SPRING_PROFILES_ACTIVE=" + System.getenv("SPRING_PROFILES_ACTIVE"));
    }
}
