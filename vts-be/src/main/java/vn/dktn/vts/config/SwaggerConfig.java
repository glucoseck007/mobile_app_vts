package vn.dktn.vts.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Contact;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.security.SecurityScheme;
import io.swagger.v3.oas.models.servers.Server;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.List;

@Configuration
public class SwaggerConfig {
    @Bean
    public OpenAPI openAPI() {
        Server httpsServer = new Server()
                .url("https://dangkiemthainguyen.vn/dangkiem")
                .description("Production HTTPS Server");

        Server altServer = new Server()
                .url("https://vantaiso247.com/dangkiem")
                .description("Alternative Production Server");

        Server localServer = new Server()
                .url("http://localhost:8080/dangkiem")
                .description("Local Development Server");

        return new OpenAPI()
                .servers(List.of(httpsServer, altServer, localServer))
                .info(new Info()
                        .title("VTS - Vehicle Transportation System API")
                        .version("1.0.0")
                        .description(
                                "This is the API documentation for VTS - Vehicle Transportation System application.")
                        .contact(new Contact()
                                .name("VTS Development Team")
                                .email("support@vts.com.vn")))
                .addSecurityItem(new SecurityRequirement().addList("Bearer Authentication"))
                .components(new io.swagger.v3.oas.models.Components()
                        .addSecuritySchemes("Bearer Authentication",
                                new SecurityScheme()
                                        .type(SecurityScheme.Type.HTTP)
                                        .scheme("bearer")
                                        .bearerFormat("JWT")
                                        .description("JWT token required for authenticated endpoints")));
    }
}
