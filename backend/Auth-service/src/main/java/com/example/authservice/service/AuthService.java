package com.example.authservice.service;

import java.util.regex.Pattern;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import com.example.authservice.dto.AuthResponse;
import com.example.authservice.dto.LoginRequest;
import com.example.authservice.dto.RegisterRequest;
import com.example.authservice.entity.Role;
import com.example.authservice.entity.User;
import com.example.authservice.repository.RoleRepository;
import com.example.authservice.repository.UserRepository;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;

@Service
public class AuthService {

    private static final Pattern EMAIL = Pattern.compile("^[^@\\s]+@[^@\\s]+\\.[^@\\s]{2,}$");
    private static final int MIN_PASSWORD = 8;

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthService(UserRepository userRepository,
                       RoleRepository roleRepository,
                       PasswordEncoder passwordEncoder,
                       JwtService jwtService) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    public User register(RegisterRequest request) {
        String email = freeEmail(request.getEmail(), null);

        User user = new User();
        user.setName(validName(request.getName()));
        user.setEmail(email);
        user.setPhone(request.getPhone());
        user.setPassword(encode(request.getPassword()));

        // rôle par défaut USER
        Role role = roleRepository.findByName("USER")
                .orElseThrow(() -> new IllegalStateException("Role USER absent"));
        user.setRole(role);

        return userRepository.save(user);
    }

    public AuthResponse login(LoginRequest request) {
        String email = request.getEmail() == null ? "" : request.getEmail().trim().toLowerCase();
        User user = userRepository.findByEmail(email).orElse(null);
        if (user == null || request.getPassword() == null
                || !passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw error(HttpStatus.UNAUTHORIZED, "E-mail ou mot de passe incorrect");
        }
        return session(user);
    }

    public AuthResponse refresh(String refreshToken) {
        try {
            Claims claims = jwtService.parse(refreshToken);
            Long userId = claims.get("refreshFor", Long.class);
            if (userId != null) {
                User user = userRepository.findById(userId).orElse(null);
                if (user != null && user.getTokenVersion() == claims.get("version", Integer.class)) {
                    return session(user);
                }
            }
        } catch (JwtException | IllegalArgumentException e) {
            throw error(HttpStatus.UNAUTHORIZED, "Session expirée");
        }
        throw error(HttpStatus.UNAUTHORIZED, "Session expirée");
    }

    public User getProfile(Long id, User current) {
        return accessible(id, current);
    }

    public User updateUser(Long id, User changes, User current) {
        User user = accessible(id, current);
        if (changes.getName() != null) {
            user.setName(validName(changes.getName()));
        }
        if (changes.getPhone() != null) {
            user.setPhone(changes.getPhone().trim());
        }
        if (changes.getEmail() != null) {
            user.setEmail(freeEmail(changes.getEmail(), id));
        }
        return userRepository.save(user);
    }

    public AuthResponse changePassword(Long id, String oldPassword, String newPassword, User current) {
        User user = accessible(id, current);
        if (oldPassword == null || !passwordEncoder.matches(oldPassword, user.getPassword())) {
            throw error(HttpStatus.BAD_REQUEST, "Mot de passe actuel incorrect");
        }
        user.setPassword(encode(newPassword));
        user.setTokenVersion(user.getTokenVersion() + 1);
        return session(userRepository.save(user));
    }

    public void deleteUser(Long id, User current) {
        userRepository.delete(accessible(id, current));
    }

    private AuthResponse session(User user) {
        return new AuthResponse(jwtService.accessToken(user), jwtService.refreshToken(user),
                user.getId(), user.getName(), user.getRole().getName());
    }

    private User accessible(Long id, User current) {
        if (!current.getId().equals(id) && !"ADMIN".equals(current.getRole().getName())) {
            throw error(HttpStatus.FORBIDDEN, "Accès refusé");
        }
        return userRepository.findById(id)
                .orElseThrow(() -> error(HttpStatus.NOT_FOUND, "Utilisateur introuvable"));
    }

    private String validName(String name) {
        if (name == null || name.isBlank()) {
            throw error(HttpStatus.BAD_REQUEST, "Le nom est obligatoire");
        }
        return name.trim();
    }

    private String freeEmail(String value, Long ownerId) {
        String email = value == null ? "" : value.trim().toLowerCase();
        if (!EMAIL.matcher(email).matches()) {
            throw error(HttpStatus.BAD_REQUEST, "Adresse e-mail invalide");
        }
        userRepository.findByEmail(email)
                .filter(u -> !u.getId().equals(ownerId))
                .ifPresent(u -> {
                    throw error(HttpStatus.CONFLICT, "Cet e-mail est déjà utilisé");
                });
        return email;
    }

    private String encode(String password) {
        if (password == null || password.length() < MIN_PASSWORD) {
            throw error(HttpStatus.BAD_REQUEST, "Le mot de passe doit faire au moins " + MIN_PASSWORD + " caractères");
        }
        return passwordEncoder.encode(password);
    }

    private ResponseStatusException error(HttpStatus status, String message) {
        return new ResponseStatusException(status, message);
    }
}
