import 'package:app/data/category_data.dart';
import 'package:app/screens/uploaditem_screen.dart';
import 'package:app/services/shared_prefrence.dart';
import 'package:app/services/widget_supporter.dart';
import 'package:app/widgets/home_widget.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  String? myUsername, myImage, myId, myEmail;
  Future<void> _getUserDetail() async {
    final helper = SharedPrefrenceHelper();
    final username = await helper.getUserName();
    final userimage = await helper.getUserImage();
    final email = await helper.getUserEmail();
    final id = await helper.getUserId();
    if (!mounted) return;
    setState(() {
      myUsername = username;
      myImage = userimage;
      myEmail = email;
      myId = id;
    });
  }

  @override
  void initState() {
    super.initState();
    _getUserDetail();
  }

  @override
  Widget build(BuildContext context) {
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
                  Text(myUsername ?? "User", style: AppTextStyles.heading2),
                  Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                      ),
                      child: CircleAvatar(
                        backgroundColor: AppData.background,
                        radius: 20,
                        backgroundImage:
                            (myImage != null && myImage!.isNotEmpty)
                            ? NetworkImage(myImage!)
                            : null,
                        child: (myImage == null || myImage!.isEmpty)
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
                    return GestureDetector(
                      onTap: () => setState(() => selectedIndex = index),
                      child: CategoryTile(
                        image: categories[index].image,
                        categoryName: categories[index].categoryName,
                        isSelected: selectedIndex == index,
                        onTap: () {
                          setState(() => selectedIndex = index);
                              final itemId = Uuid().v4();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UploadItemScreen(
                                category: categories[index].categoryName,
                                itemid:itemId,
                                userId: myId!,
                                userName: myUsername!,
                              ),
                            ),
                          );
                        },
                      ),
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
              Container(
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
                        Icon(
                          Icons.location_on,
                          color: AppData.primary,
                          size: 30,
                        ),
                        SizedBox(width: 10.0),
                        Text("Main Market Rawatsar", style: AppTextStyles.body),
                      ],
                    ),
                    Divider(),
                    Image.asset(
                      "assets/images/papper.jpg",
                      height: 120,
                      width: 120,
                      fit: BoxFit.cover,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.layers, color: AppData.primary, size: 30),
                        SizedBox(width: 10.0),
                        Text("2", style: AppTextStyles.body),
                      ],
                    ),
                    SizedBox(height: 10.0),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
