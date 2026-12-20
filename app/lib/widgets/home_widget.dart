import 'package:app/services/widget_supporter.dart';
import 'package:flutter/material.dart';

class CategoryTile extends StatelessWidget {
  final String image;
  final String categoryName;
  final VoidCallback onTap;
  const CategoryTile({
    super.key,
    required this.image,
    required this.categoryName,
    required this.onTap,
  });



  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppData.fast,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:  Colors.black12,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(image, height: 32, width: 32, fit: BoxFit.contain),
            const SizedBox(height: 6),
            Text(
              categoryName,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color:  Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}