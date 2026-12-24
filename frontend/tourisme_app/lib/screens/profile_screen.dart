import 'package:flutter/material.dart';
import '../services/session.dart';
import 'my_reservations_screen.dart';
import 'login_screen.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/favorite_service.dart';
import '../services/reservation_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'favorites_screen.dart';
import 'events_screen.dart';
import 'notifications_screen.dart';
import 'account_screens.dart';
import '../services/account_service.dart';
import '../widgets/admin_kit.dart';

class ProfileScreen extends StatefulWidget {
  final String token;
  final int userId;
  final String userName;

  const ProfileScreen({
    super.key,
    required this.token,
    required this.userId,
    required this.userName,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? profileImage;
  final ImagePicker picker = ImagePicker();
  int? _favoriteCount;
  int? _reservationCount;
  late String _name = widget.userName;

  @override
  void initState() {
    super.initState();
    loadProfileImage();
    _loadCounts();
  }

  Future<void> loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    String? path = prefs.getString('profile_image_${widget.userId}');
    if (path != null && mounted) {
      setState(() => profileImage = File(path));
    }
  }

  Future<void> _loadCounts() async {
    final favorites = await FavoriteService.getFavorites();
    List<dynamic> reservations = [];
    try {
      reservations = await ReservationService().getUserReservations(widget.userId, widget.token);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _favoriteCount = favorites.length;
      _reservationCount = reservations.length;
    });
  }

  Future<void> pickImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => profileImage = File(image.path));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_${widget.userId}', image.path);
    }
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen)).then((_) => _loadCounts());
  }

  String _count(int? n) => n == null ? "" : "$n";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 128),
          children: [
            Row(
              children: [
                _avatar(),
                const SizedBox(width: 18),
                Expanded(child: Text(_name, style: AppTheme.display(size: 36))),
              ],
            ),
            const SizedBox(height: 28),
            _row("Mes réservations", () => _open(MyReservationsScreen(userId: widget.userId, token: widget.token)),
                note: _count(_reservationCount)),
            _row("Lieux gardés", () => _open(const FavoritesScreen()), note: _count(_favoriteCount)),
            _row("Notifications", () => _open(const NotificationsScreen())),
            _row("Calendrier des fêtes", () => _open(const EventsScreen())),
            const Divider(),
            const SizedBox(height: 32),
            Text("Compte", style: AppTheme.display(size: 24)),
            const SizedBox(height: 12),
            _row("Informations personnelles", _openAccountInfo),
            _row("Mot de passe", _openPassword),
            _row("À propos de Cap Teranga", () => _open(const AboutScreen())),
            const Divider(),
            const SizedBox(height: 28),
            OutlinedButton(onPressed: _logout, child: const Text("Me déconnecter")),
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.laterite),
              onPressed: _deleteAccount,
              child: const Text("Supprimer mon compte"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String title, VoidCallback onTap, {String note = ""}) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          const Divider(),
          SizedBox(
            height: 58,
            child: Row(
              children: [
                Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500))),
                Text(note, style: const TextStyle(fontSize: 17, color: AppColors.muted)),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAccountInfo() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AccountInfoScreen(userId: widget.userId)),
    );
    if (ok == true && mounted) {
      setState(() => _name = Session.userName ?? _name);
      showAdminMessage(context, "Informations enregistrées");
    }
  }

  Future<void> _openPassword() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PasswordScreen(userId: widget.userId)),
    );
    if (ok == true && mounted) showAdminMessage(context, "Mot de passe mis à jour");
  }

  Future<void> _logout() async {
    await Session.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _deleteAccount() async {
    if (!await confirmDelete(context, "mon compte")) return;
    final error = await AccountService.delete(widget.userId);
    if (!mounted) return;
    if (error == null) {
      _logout();
    } else {
      showAdminMessage(context, error);
    }
  }

  Widget _avatar() {
    return Semantics(
      button: true,
      label: "Changer la photo de profil",
      child: GestureDetector(
        onTap: pickImage,
        child: Stack(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.ochre,
              backgroundImage: profileImage != null ? FileImage(profileImage!) : null,
              child: profileImage == null
                  ? Text(
                      _name.isNotEmpty ? _name[0].toUpperCase() : "?",
                      style: AppTheme.display(size: 28, color: AppColors.ink),
                    )
                  : null,
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: const Icon(Icons.photo_camera_outlined, color: Colors.white, size: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
