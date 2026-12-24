import 'package:flutter/material.dart';
import '../services/session.dart';
import 'admin/admin_dashboard_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';

Widget startScreen() {
  if (!Session.isLoggedIn) return const LoginScreen();
  if (Session.isAdmin) return AdminDashboardScreen(token: Session.token!);
  return HomeScreen(
    token: Session.token!,
    userId: Session.userId!,
    userName: Session.userName ?? "",
  );
}
