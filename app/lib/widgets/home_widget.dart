import 'package:app/services/database.dart';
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
          border: Border.all(color: Colors.black12),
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
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PendingRequestTile extends StatelessWidget {
  final String uId;
  const PendingRequestTile({super.key, required this.uId});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: DatabaseMethods().getUserPendingRequest(uId),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text("Something went wrong");
        if (!snapshot.hasData) return const CircularProgressIndicator();
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Text("No pending requests");
        return ListView.builder(
          shrinkWrap: true,   
          physics: const NeverScrollableScrollPhysics(), 
          padding: EdgeInsets.zero,
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data();
            final imageUrl = (data['imageUrl'] ?? data['Image'] ?? '')
                .toString();
            final address = (data['address'] ?? data['Address'] ?? '')
                .toString();
            final quantity = (data['quantity'] ?? data['Quantity'] ?? '')
                .toString();
            return Container(
              margin: EdgeInsets.only(left: 20.0, right: 20.0),
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: AppData.background,
                border: Border.all(color: AppData.textLight, width: 2.0),
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Column(
                children: [
                  SizedBox(height: 10.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_on, color: AppData.primary, size: 30),
                      SizedBox(width: 10.0),
                      Text(address, style: AppTextStyles.body),
                    ],
                  ),
                  Divider(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      imageUrl,
                      height: 120,
                      width: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(height: 10,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.layers, color: AppData.primary, size: 30),
                      SizedBox(width: 10.0),
                      Text(quantity, style: AppTextStyles.body),
                    ],
                  ),
                  SizedBox(height: 10.0),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
