import 'package:app/data/category_data.dart';
import 'package:app/providers/user_provider.dart';
import 'package:app/screens/uploaditem_screen.dart';
import 'package:app/services/widget_supporter.dart';
import 'package:app/widgets/home_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {


  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final user=context.watch<UserProvider>();
    return Scaffold(
      backgroundColor: AppData.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 2,
                children: [
                  Text("Hello,", style: AppTextStyles.heading),
                  Text(user.name ?? "User", style: AppTextStyles.heading2),
                  Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(shape: BoxShape.circle),
                      child: CircleAvatar(
                        backgroundColor: AppData.background,
                        radius: 20,
                        backgroundImage:
                            (user.image != null && user.image!.isNotEmpty)
                            ? NetworkImage(user.image!)
                            : null,
                        child: (user.image == null || user.image!.isEmpty)
                            ? Icon(Icons.person, color: AppData.textLight)
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  "assets/images/home.png",
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  "Categories",
                  style: AppTextStyles.subHeading.copyWith(fontSize: 20),
                ),
              ),
              SizedBox(
                height: 90,
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    return CategoryTile(
                      image: categories[index].image,
                      categoryName: categories[index].categoryName,
                      onTap: () {
                        final itemId = Uuid().v4();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UploadItemScreen(
                              category: categories[index].categoryName,
                              itemid: itemId,
                              userId: user.id!,
                              userName: user.name!,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              SizedBox(height: 10),
              Text(
                "Pending Request",
                style: AppTextStyles.subHeading.copyWith(fontSize: 20),
              ),
              SizedBox(height: 10.0),
              user.id == null
                  ? const Center(child: CircularProgressIndicator())
                  : PendingRequestTile(uId: user.id!),
            ],
          ),
        ),
      ),
    );
  }
}
