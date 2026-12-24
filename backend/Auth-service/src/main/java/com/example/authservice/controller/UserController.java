package com.example.authservice.controller;

import com.example.authservice.entity.User;
import com.example.authservice.service.AuthService;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/users")
public class UserController {

    private final AuthService authService;

    public UserController(AuthService authService){
        this.authService = authService;
    }

    @GetMapping("/{id}")
    public User getUser(@PathVariable Long id, @AuthenticationPrincipal User current){
        return authService.getProfile(id, current);
    }
}
