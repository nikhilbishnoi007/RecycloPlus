import 'package:flutter/material.dart';

class AppData{
  AppData._(); 
  static const String appName = 'Recyclo';
  static const String appNamePlus = '+';
  static const Color primary = Color(0xFF2E7D32);
  static const Color accent = Colors.lightGreenAccent;
  static const Color background = Colors.white;
  static const Color textDark = Colors.black87;
  static const Color textLight = Colors.black54;
  static const Color panel = Color(0xFFF1F1F9);

  static const String logo = 'assets/icon/icon.png';
  static const String hiiImage = 'assets/images/hii.png';
  static const String homeImage = 'assets/images/home.png';
  static const Duration fast = Duration(milliseconds: 200);
  static const String adminEmail = "bishnoinikhil35@gmail.com"; 

}


class AppTextStyles {
  AppTextStyles._(); 

  static const TextStyle heading = TextStyle(
    color: Colors.black87,
    fontSize: 24,
    fontWeight: FontWeight.bold,
    height: 1.3,
  );
    static const TextStyle heading2 = TextStyle(
    color: Colors.green,
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle subHeading = TextStyle(
    color: Colors.black87,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );


  static const TextStyle body = TextStyle(
    color: Colors.black54,
    fontSize: 16,
    height: 1.4,
  );

  static const TextStyle caption = TextStyle(
    color: Colors.black45,
    fontSize: 12,
  );


  static const TextStyle logo = TextStyle(
    color: Colors.white,
    fontSize: 28,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle logoPlus = TextStyle(
    // color:  Color(0xFF345F02),
    color: Colors.green,
    fontSize: 28,
    fontWeight: FontWeight.bold,
  );

}