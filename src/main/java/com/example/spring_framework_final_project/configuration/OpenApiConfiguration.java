package com.example.spring_framework_final_project.configuration;

import io.swagger.v3.oas.models.ExternalDocumentation;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Contact;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.info.License;
import io.swagger.v3.oas.models.servers.Server;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.List;

@Configuration
public class OpenApiConfiguration {
    @Bean
    public OpenAPI openApiDescription() {
        return new OpenAPI()
                .info(new Info()
                        .title("Hotel Booking API")
                        .version("1.0")
                        .description("API для системы бронирования отелей")
                        .contact(new Contact()
                                .name("Support")
                                .email("kasabievhelp@gmail.com")))
                .servers(List.of(
                        new Server().url("http://localhost:8080").description("Локальный сервер")
                ));


    }
}
