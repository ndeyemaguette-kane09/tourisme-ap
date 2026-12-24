package com.example.notificationservice.controller;

import com.example.notificationservice.entity.Notification;
import com.example.notificationservice.security.CurrentUser;
import com.example.notificationservice.service.NotificationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/notifications")
public class NotificationController {

    @Autowired
    private NotificationService notificationService;

    // booking-service relaie le jeton de l'appelant : client pour lui-même, ou admin
    @PostMapping
    public Notification createNotification(@RequestBody Notification notification, @AuthenticationPrincipal CurrentUser user){
        user.requireAccessTo(notification.getUserId());
        return notificationService.createNotification(notification);
    }

    @GetMapping("/user/{userId}")
    public List<Notification> getUserNotifications(@PathVariable Long userId, @AuthenticationPrincipal CurrentUser user){
        user.requireAccessTo(userId);
        return notificationService.getNotificationsByUser(userId);
    }

    @PutMapping("/user/{userId}/read")
    public void markAllRead(@PathVariable Long userId, @AuthenticationPrincipal CurrentUser user){
        user.requireAccessTo(userId);
        notificationService.markAllRead(userId);
    }
}
