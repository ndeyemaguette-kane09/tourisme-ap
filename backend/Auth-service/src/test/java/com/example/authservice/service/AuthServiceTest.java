package com.example.authservice.service;

import com.example.authservice.dto.AuthResponse;
import com.example.authservice.dto.LoginRequest;
import com.example.authservice.dto.RegisterRequest;
import com.example.authservice.entity.Role;
import com.example.authservice.entity.User;
import com.example.authservice.repository.RoleRepository;
import com.example.authservice.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.function.Executable;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.server.ResponseStatusException;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

class AuthServiceTest {

    private final UserRepository users = mock(UserRepository.class);
    private final RoleRepository roles = mock(RoleRepository.class);
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(4);
    private final JwtService jwt = new JwtService("une-cle-de-test-assez-longue-pour-hs256");
    private final AuthService service = new AuthService(users, roles, encoder, jwt);

    private User awa;
    private User binta;

    @BeforeEach
    void setUp() {
        awa = user(1L, "awa@test.sn");
        binta = user(2L, "binta@test.sn");
        when(roles.findByName("USER")).thenReturn(Optional.of(awa.getRole()));
        when(users.save(any())).thenAnswer(i -> i.getArgument(0));
    }

    private User user(Long id, String email) {
        User u = new User();
        u.setId(id);
        u.setName(email);
        u.setEmail(email);
        u.setPassword(encoder.encode("motdepasse"));
        u.setRole(new Role(1L, "USER"));
        when(users.findById(id)).thenReturn(Optional.of(u));
        when(users.findByEmail(email)).thenReturn(Optional.of(u));
        return u;
    }

    @Test
    void refusesInvalidRegistrations() {
        assertEquals(400, status(() -> service.register(request("", "a@test.sn", "motdepasse"))));
        assertEquals(400, status(() -> service.register(request("A", "pasunmail", "motdepasse"))));
        assertEquals(400, status(() -> service.register(request("A", "a@test.sn", "court"))));
        assertEquals(409, status(() -> service.register(request("A", " AWA@test.sn ", "motdepasse"))));
    }

    @Test
    void cannotTakeSomeoneElsesEmail() {
        User changes = new User();
        changes.setEmail("awa@test.sn");
        assertEquals(409, status(() -> service.updateUser(2L, changes, binta)));
        assertEquals("binta@test.sn", binta.getEmail());
    }

    @Test
    void cannotTouchAnotherAccount() {
        assertEquals(403, status(() -> service.getProfile(1L, binta)));
        assertEquals(403, status(() -> service.deleteUser(1L, binta)));
        assertEquals(403, status(() -> service.changePassword(1L, "motdepasse", "nouveaumdp", binta)));
    }

    @Test
    void changingPasswordRevokesOldSessions() {
        AuthResponse before = login();
        assertNotNull(service.refresh(before.getRefreshToken()).getToken());

        AuthResponse after = service.changePassword(1L, "motdepasse", "nouveaumdp", awa);

        assertEquals(401, status(() -> service.refresh(before.getRefreshToken())));
        assertNotNull(service.refresh(after.getRefreshToken()).getToken());
    }

    @Test
    void accessTokenCannotBeUsedToRefresh() {
        assertEquals(401, status(() -> service.refresh(login().getToken())));
        assertNull(jwt.parse(login().getRefreshToken()).get("userId"));
    }

    private AuthResponse login() {
        LoginRequest request = new LoginRequest();
        request.setEmail("awa@test.sn");
        request.setPassword("motdepasse");
        return service.login(request);
    }

    private RegisterRequest request(String name, String email, String password) {
        RegisterRequest r = new RegisterRequest();
        r.setName(name);
        r.setEmail(email);
        r.setPassword(password);
        return r;
    }

    private int status(Executable call) {
        return assertThrows(ResponseStatusException.class, call).getStatusCode().value();
    }
}
