import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefrenceHelper{
 static String userIdKey="USERKEY";
 static String userNameKey="USERNAMEKEY";
 static String userEmailKey="USEREMAILKEY";
 static String userImageKey="USERIMAGEKEY";

 Future<bool> saveUserId(String getUserIdKey)async{
  final pref=await SharedPreferences.getInstance();
  return pref.setString(userIdKey, getUserIdKey);
 }
 Future<bool> saveUserName(String getUserName)async{
  final pref=await SharedPreferences.getInstance();
  return pref.setString(userNameKey, getUserName);
 }
  Future<bool> saveUserEmail(String getUserEmail)async{
  final pref=await SharedPreferences.getInstance();
  return pref.setString(userEmailKey, getUserEmail);
 }
 Future<bool> saveUserImage(String getUserImage)async{
  final pref=await SharedPreferences.getInstance();
  return pref.setString(userImageKey, getUserImage);
 }
 Future<String?> getUserId()async{
  final pref=await SharedPreferences.getInstance();
  return pref.getString(userIdKey);
 }
 Future<String?>getUserName()async{
  final pref=await SharedPreferences.getInstance();
  return pref.getString(userNameKey);
 }
  Future<String?>getUserEmail()async{
  final pref=await SharedPreferences.getInstance();
  return pref.getString(userEmailKey);
 }
  Future<String?>getUserImage()async{
  final pref=await SharedPreferences.getInstance();
  return pref.getString(userImageKey);
 }
 Future<void>clear()async{
  final pref=await SharedPreferences.getInstance();
  await Future.wait([
  pref.remove(userIdKey),
  pref.remove(userEmailKey),
  pref.remove(userNameKey),
  pref.remove(userImageKey)
]);
 }
}