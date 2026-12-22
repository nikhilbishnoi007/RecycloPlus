import 'package:app/screens/bottom_nav.dart';
import 'package:app/screens/role_screen.dart';
import 'package:app/services/auth.dart';
import 'package:app/services/widget_supporter.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isLoading = false;
  final _authMethods = AuthMethods();
  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade700 : AppData.primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _login(BuildContext context) async {
    setState(() {
      isLoading = true;
    });
    try {
      final user = await _authMethods.signInWithGoogle();
      if (user == null) {
        _showMessage("Sign-in cancelled", isError: true);
        return;
      }
      _showMessage("Logged in successfully");
      await Future.delayed(const Duration(milliseconds: 800));
      if (!context.mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              _authMethods.isAdmin ? RoleScreen() : BottomNav(),
        ),
      );
    } catch (e) {
      _showMessage("Something went wrong. Please try again.", isError: true);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppData.background,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
                child: Image.asset(
                  "assets/images/home.png",
                  width: size.width,
                  height: 350,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(height: 24.0),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppData.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  "assets/images/recycle.png",
                  width: 80,
                  height: 80,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 20.0),
              Text(
                "Reduce. Recycle. Reuse.",
                textAlign: TextAlign.center,
                style: AppTextStyles.heading.copyWith(fontSize: 25.0),
              ),
              Text(" Repeat!", style: AppTextStyles.heading2),
              SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  "Every item you recycle make a diffrence",
                  style: AppTextStyles.body,
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: ElevatedButton(
                  onPressed: () {
                    _login(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    disabledBackgroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                      side: const BorderSide(color: Colors.black12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: isLoading
                      ? SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppData.primary,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset(
                              "assets/images/google.png",
                              width: 40,
                              height: 40,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(width: 2),
                            const Text(
                              "Continue With Google",
                              style: TextStyle(fontSize: 17, height: 1),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  "By continuing, you agree to our Terms & Privacy Policy",
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
