package com.example.authservice.controller;

import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.example.authservice.dto.AuthResponse;
import com.example.authservice.dto.LoginRequest;
import com.example.authservice.dto.RegisterRequest;
import com.example.authservice.entity.User;
import com.example.authservice.service.AuthService;

@RestController
@RequestMapping("/auth")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public User register(@RequestBody RegisterRequest request) {
        return authService.register(request);
    }

    @PostMapping("/login")
    public AuthResponse login(@RequestBody LoginRequest request) {
        return authService.login(request);
    }

    @PostMapping("/refresh")
    public AuthResponse refresh(@RequestBody Map<String, String> request) {
        return authService.refresh(request.get("refreshToken"));
    }

    @PutMapping("/change-password/{id}")
    public AuthResponse changePassword(@PathVariable Long id,
                                       @RequestBody Map<String, String> request,
                                       @AuthenticationPrincipal User current) {
        return authService.changePassword(id, request.get("oldPassword"), request.get("newPassword"), current);
    }

    @GetMapping("/profile/{id}")
    public User getProfile(@PathVariable Long id, @AuthenticationPrincipal User current) {
        return authService.getProfile(id, current);
    }

    @PutMapping("/profile/{id}")
    public User updateProfile(@PathVariable Long id, @RequestBody User changes, @AuthenticationPrincipal User current) {
        return authService.updateUser(id, changes, current);
    }

    @DeleteMapping("/profile/{id}")
    public void deleteAccount(@PathVariable Long id, @AuthenticationPrincipal User current) {
        authService.deleteUser(id, current);
    }
}
