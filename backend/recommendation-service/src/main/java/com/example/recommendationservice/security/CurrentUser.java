package com.example.recommendationservice.security;

import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

public record CurrentUser(Long id, String name, String role) {

    public boolean isAdmin() {
        return "ADMIN".equals(role);
    }

    public void requireAccessTo(Long userId) {
        if (!isAdmin() && !id.equals(userId)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Accès refusé");
        }
    }
}
