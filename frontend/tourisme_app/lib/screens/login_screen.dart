import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/motion.dart';
import 'signup_screen.dart';
import 'start.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final AuthService authService = AuthService();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _done = false;
  final _shakeKey = GlobalKey<ShakeState>();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    if (_isLoading) return;
    if (emailController.text.trim().isEmpty || passwordController.text.isEmpty) {
      _refuse("Renseigne ton e-mail et ton mot de passe");
      return;
    }
    setState(() => _isLoading = true);
    final error = await authService.login(emailController.text, passwordController.text);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _done = error == null;
    });
    if (error != null) {
      _refuse(error);
      return;
    }
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => startScreen()));
  }

  void _refuse(String message) {
    _shakeKey.currentState?.shake();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const PirogueScene(height: 270),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Cap Teranga", style: AppTheme.display(size: 46)),
                    const SizedBox(height: 6),
                    const Text(
                      "Dalal ak jàmm. Reprends la route là où tu l'as laissée.",
                      style: TextStyle(fontSize: 17, height: 1.4, color: AppColors.muted),
                    ),
                    const SizedBox(height: 28),
                    Shake(
                      key: _shakeKey,
                      child: Column(
                        children: [
                          TextField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            decoration: const InputDecoration(labelText: "E-mail"),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: passwordController,
                            obscureText: _obscurePassword,
                            autofillHints: const [AutofillHints.password],
                            onSubmitted: (_) => login(),
                            decoration: InputDecoration(
                              labelText: "Mot de passe",
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword ? "Afficher le mot de passe" : "Masquer le mot de passe",
                                icon: Icon(
                                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  color: AppColors.muted,
                                ),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    MorphButton(
                      label: "Se connecter",
                      phase: _done ? ButtonPhase.done : (_isLoading ? ButtonPhase.loading : ButtonPhase.idle),
                      onPressed: login,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SignupScreen()),
                        ),
                        child: const Text("Créer un compte"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
