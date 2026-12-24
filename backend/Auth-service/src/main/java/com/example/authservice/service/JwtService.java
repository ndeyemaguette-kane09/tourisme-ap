package com.example.authservice.service;

import java.nio.charset.StandardCharsets;
import java.security.Key;
import java.time.Duration;
import java.util.Date;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import com.example.authservice.entity.User;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtBuilder;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;

@Service
public class JwtService {

    private static final Duration ACCESS = Duration.ofHours(1);
    private static final Duration REFRESH = Duration.ofDays(30);

    private final Key key;

    public JwtService(@Value("${jwt.secret}") String secret) {
        this.key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
    }

    public String accessToken(User user) {
        return sign(Jwts.builder()
                .setSubject(user.getEmail())
                .claim("userId", user.getId())
                .claim("name", user.getName())
                .claim("role", user.getRole().getName()), user, ACCESS);
    }

    // sans userId ni role : les autres services refusent ce jeton
    public String refreshToken(User user) {
        return sign(Jwts.builder().claim("refreshFor", user.getId()), user, REFRESH);
    }

    public Claims parse(String token) {
        return Jwts.parserBuilder().setSigningKey(key).build().parseClaimsJws(token).getBody();
    }

    private String sign(JwtBuilder builder, User user, Duration validity) {
        Date now = new Date();
        return builder
                .claim("version", user.getTokenVersion())
                .setIssuedAt(now)
                .setExpiration(new Date(now.getTime() + validity.toMillis()))
                .signWith(key, SignatureAlgorithm.HS256)
                .compact();
    }
}
