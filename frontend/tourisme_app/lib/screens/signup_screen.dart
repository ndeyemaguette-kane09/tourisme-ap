import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/motion.dart';
import 'start.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final AuthService authService = AuthService();

  bool isLoading = false;
  bool _done = false;
  final _shakeKey = GlobalKey<ShakeState>();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> signup() async {
    if (isLoading) return;
    if (passwordController.text != confirmPasswordController.text) {
      _refuse("Les mots de passe ne correspondent pas");
      return;
    }
    setState(() => isLoading = true);
    var error = await authService.register(nameController.text, emailController.text, passwordController.text);
    error ??= await authService.login(emailController.text, passwordController.text);
    if (!mounted) return;
    setState(() {
      isLoading = false;
      _done = error == null;
    });
    if (error != null) {
      _refuse(error);
      return;
    }
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => startScreen()), (route) => false);
  }

  void _refuse(String message) {
    _shakeKey.currentState?.shake();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final fields = <Widget>[
      TextField(
        controller: nameController,
        textCapitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.name],
        decoration: const InputDecoration(labelText: "Nom complet"),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: emailController,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        decoration: const InputDecoration(labelText: "E-mail"),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: passwordController,
        obscureText: _obscurePassword,
        autofillHints: const [AutofillHints.newPassword],
        decoration: InputDecoration(
          labelText: "Mot de passe",
          helperText: "8 caractères minimum",
          suffixIcon: _eye(_obscurePassword, () => setState(() => _obscurePassword = !_obscurePassword)),
        ),
      ),
      PasswordStrength(controller: passwordController),
      const SizedBox(height: 16),
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: confirmPasswordController,
        builder: (context, value, _) {
          final matches = value.text.isNotEmpty && value.text == passwordController.text;
          return TextField(
            controller: confirmPasswordController,
            obscureText: _obscureConfirm,
            onSubmitted: (_) => signup(),
            decoration: InputDecoration(
              labelText: "Confirme le mot de passe",
              helperText: matches ? "Les mots de passe correspondent" : null,
              suffixIcon: _eye(_obscureConfirm, () => setState(() => _obscureConfirm = !_obscureConfirm)),
            ),
          );
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        children: [
          Text("Crée ton compte", style: AppTheme.display(size: 42)),
          const SizedBox(height: 8),
          const Text(
            "Garde tes lieux, prépare tes circuits et réserve tes nuits au même endroit.",
            style: TextStyle(color: AppColors.muted, fontSize: 17, height: 1.4),
          ),
          const SizedBox(height: 28),
          Shake(key: _shakeKey, child: Column(children: fields)),
          const SizedBox(height: 24),
          MorphButton(
            label: "Créer mon compte",
            phase: _done ? ButtonPhase.done : (isLoading ? ButtonPhase.loading : ButtonPhase.idle),
            onPressed: signup,
          ),
        ],
      ),
    );
  }

  Widget _eye(bool hidden, VoidCallback onTap) {
    return IconButton(
      tooltip: hidden ? "Afficher le mot de passe" : "Masquer le mot de passe",
      icon: Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: AppColors.muted),
      onPressed: onTap,
    );
  }
}
