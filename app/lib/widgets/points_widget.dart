import 'package:app/services/widget_supporter.dart';
import 'package:flutter/material.dart';

class PointCard extends StatelessWidget {
  final int points;
  const PointCard({super.key,required this.points });
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppData.primary, AppData.primary.withValues(alpha: 0.75)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppData.primary.withValues(alpha: 0.3),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.stars_rounded, color: Colors.white, size: 40),
          const SizedBox(height: 8),
          const Text(
            "Your Points",
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
          SizedBox(height: 4),
           Text(
            "$points",
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            "Recycle more, earn more",
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const new({super.key,required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: AppTextStyles.subHeading.copyWith(fontSize: 20),
      ),
    );
  }
}

class RewardTitle extends StatelessWidget{
  final Map<String, dynamic> reward;
  const RewardTitle({super.key,required this.reward});
  @override
  Widget build(BuildContext context) {
     return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(14),
       decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black12),
      ),
     );
  }
}
