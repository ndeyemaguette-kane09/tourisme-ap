package com.example.reservationservice.controller;

import com.example.reservationservice.entity.Reservation;
import com.example.reservationservice.security.CurrentUser;
import com.example.reservationservice.service.ReservationService;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@RestController
@RequestMapping("/reservations")
public class ReservationController {

    private final ReservationService reservationService;

    public ReservationController(ReservationService reservationService){
        this.reservationService = reservationService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Reservation createReservation(@RequestBody Reservation reservation, @AuthenticationPrincipal CurrentUser user){
        reservation.setUserId(user.id());
        return reservationService.createReservation(reservation);
    }

    @GetMapping("/user/{userId}")
    public List<Reservation> getReservationsByUser(@PathVariable Long userId, @AuthenticationPrincipal CurrentUser user){
        user.requireAccessTo(userId);
        return reservationService.getReservationsByUser(userId);
    }

    @GetMapping
    public List<Reservation> getReservations(@AuthenticationPrincipal CurrentUser user){
        requireAdmin(user);
        return reservationService.getAllReservations();
    }

    @PutMapping("/{id}/confirm")
    public Reservation confirm(@PathVariable Long id, @AuthenticationPrincipal CurrentUser user){
        requireAdmin(user);
        return reservationService.confirmReservation(id);
    }

    @PutMapping("/{id}/cancel")
    public Reservation cancel(@PathVariable Long id, @AuthenticationPrincipal CurrentUser user){
        user.requireAccessTo(reservationService.getReservation(id).getUserId());
        return reservationService.cancelReservation(id);
    }

    private void requireAdmin(CurrentUser user) {
        if (!user.isAdmin()) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Réservé aux administrateurs");
        }
    }
}
