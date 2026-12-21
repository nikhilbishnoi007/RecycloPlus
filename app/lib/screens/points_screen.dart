import 'package:app/services/widget_supporter.dart';
import 'package:app/widgets/points_widget.dart';
import 'package:flutter/material.dart';

class PointsScreen extends StatefulWidget {
  const PointsScreen({super.key});

  @override
  State<PointsScreen> createState() => _PointsScreenState();
}

class _PointsScreenState extends State<PointsScreen> {
    final List<Map<String, dynamic>> _rewards = [
    {"title": "Reward 1", "points": 100},
    {"title": "Reward 2", "points": 200},
    {"title": "Reward 3", "points": 500},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppData.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              Center(child: Text("Points", style: AppTextStyles.heading)),
              const SizedBox(height: 24),
             PointCard(),
             const SizedBox(height: 28),
             SectionTitle(text: "Redeem",),
             const SizedBox(height: 12),
             ..._rewards.map((reward)=>RewardTitle(reward: reward)),
             
            ],
          ),
        ),
      ),
    );
  }
}
