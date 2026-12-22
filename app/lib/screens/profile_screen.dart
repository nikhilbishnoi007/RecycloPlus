import 'package:app/providers/user_provider.dart';
import 'package:app/screens/login_screen.dart';
import 'package:app/screens/role_screen.dart';
import 'package:app/services/auth.dart';
import 'package:app/services/widget_supporter.dart';
import 'package:app/widgets/profile_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthMethods();
  bool _isLoading = false;
  void _showMessage(String msg, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: isError ? Colors.red.shade700 : AppData.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmText,
    bool isDanger = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              confirmText,
              style: TextStyle(color: isDanger ? Colors.red : AppData.primary),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _goToLogin() {
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _logout() async {
    final ok = await _confirm(
      title: "Logout",
      message: "Are you sure you want to logout?",
      confirmText: "Logout",
    );
    if (!ok) return;

    setState(() => _isLoading = true);
    try {
      await _auth.signOut();
      _goToLogin();
    } catch (_) {
      _showMessage("Could not logout. Try again.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteAccount() async {
    final ok = await _confirm(
      title: "Delete account",
      message: "This will permanently delete your account, requests and points. This cannot be undone.",
      confirmText: "Delete",
      isDanger: true,
    );
    if (!ok) return;

    setState(() => _isLoading = true);
    try {
      await _auth.deleteAccount();
      _goToLogin();
    } on AuthException catch (e) {
      _showMessage(e.message);
    } catch (_) {
      _showMessage("Could not delete account. Try again.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final name = user.name ?? "User";
    final email = user.email ?? "";
    final photo = user.image;
    return Scaffold(
      backgroundColor: AppData.background,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                children: [
                  Text("Profile", style: AppTextStyles.heading),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(shape: BoxShape.circle),
                    child: CircleAvatar(
                      radius: 52,
                      backgroundColor: AppData.panel,
                      backgroundImage: (photo != null && photo.isNotEmpty)
                          ? NetworkImage(photo)
                          : null,
                      child: (photo == null || photo.isEmpty)
                          ? Icon(
                              Icons.person,
                              size: 52,
                              color: AppData.textLight,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    name,
                    style: AppTextStyles.heading.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 4),
                  Text(email, style: AppTextStyles.body),
                  const SizedBox(height: 32),
                  if (_auth.isAdmin) ...[
                    ActionTile(
                      icon: Icons.swap_horiz_rounded,
                      title: "Switch role",
                      onTap: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const RoleScreen()),
                        (route) => false,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  ActionTile(
                    icon: Icons.logout_rounded,
                    title: "Logout",
                    onTap: _logout,
                  ),
                  const SizedBox(height: 12),
                  ActionTile(
                    icon: Icons.delete_outline_rounded,
                    title: "Delete account",
                    color: Colors.red,
                    onTap: _deleteAccount,
                  ),
                ],
              ),
            ),
            if (_isLoading)
              Positioned.fill(
                child: Container(
                  color: Colors.black26,
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
