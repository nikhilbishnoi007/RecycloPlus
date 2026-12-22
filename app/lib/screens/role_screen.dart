import 'package:app/admin/admin_aproval.dart';
import 'package:app/screens/bottom_nav.dart';
import 'package:app/services/auth.dart';
import 'package:app/services/role_widget.dart';
import 'package:flutter/material.dart';
import 'package:app/services/widget_supporter.dart';

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  @override
  Widget build(BuildContext context) {
    if (!AuthMethods().isAdmin) return const BottomNav();
    return Scaffold(
      backgroundColor: AppData.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(
                Icons.admin_panel_settings_rounded,
                size: 64,
                color: AppData.primary,
              ),
              SizedBox(height: 16),
              Text("Welcome, Admin", style: AppTextStyles.heading),
              SizedBox(height: 8),
              Text(
                "Choose how you want to continue",
                style: TextStyle(color: Colors.black54),
              ),
              SizedBox(height: 32),
              RoleCard(
                icon: Icons.verified_user_rounded,
                title: "Continue as Admin",
                subtitle: "Approve requests and give points",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminAproval()),
                ),
              ),
              const SizedBox(height: 16),
              RoleCard(
                icon: Icons.person_rounded,
                title: "Continue as User",
                subtitle: "Submit pickup requests and earn points",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BottomNav()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
