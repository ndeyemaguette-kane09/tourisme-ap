package com.example.reservationservice.controller;

import com.example.reservationservice.entity.Reservation;
import com.example.reservationservice.security.CurrentUser;
import com.example.reservationservice.service.ReservationService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.Mockito.*;

class ReservationControllerTest {

    private final CurrentUser awa = new CurrentUser(1L, "Awa", "USER");
    private final CurrentUser binta = new CurrentUser(2L, "Binta", "USER");
    private final CurrentUser admin = new CurrentUser(9L, "Admin", "ADMIN");

    private final ReservationService service = mock(ReservationService.class);
    private final ReservationController controller = new ReservationController(service);

    @BeforeEach
    void setUp() {
        Reservation reservation = new Reservation();
        reservation.setId(10L);
        reservation.setUserId(awa.id());
        when(service.getReservation(10L)).thenReturn(reservation);
        when(service.createReservation(any())).thenAnswer(i -> i.getArgument(0));
    }

    @Test
    void ownerAndAdminCanCancel() {
        controller.cancel(10L, awa);
        controller.cancel(10L, admin);
        verify(service, times(2)).cancelReservation(10L);
    }

    @Test
    void anotherUserCannotCancelNorRead() {
        assertEquals(403, status(() -> controller.cancel(10L, binta)));
        assertEquals(403, status(() -> controller.getReservationsByUser(awa.id(), binta)));
        verify(service, never()).cancelReservation(anyLong());
    }

    @Test
    void bookingAlwaysBelongsToTheCaller() {
        Reservation forged = new Reservation();
        forged.setUserId(awa.id());
        assertEquals(binta.id(), controller.createReservation(forged, binta).getUserId());
    }

    @Test
    void onlyAdminConfirms() {
        assertEquals(403, status(() -> controller.confirm(10L, awa)));
        controller.confirm(10L, admin);
        verify(service).confirmReservation(10L);
    }

    private int status(org.junit.jupiter.api.function.Executable call) {
        return assertThrows(ResponseStatusException.class, call).getStatusCode().value();
    }
}
