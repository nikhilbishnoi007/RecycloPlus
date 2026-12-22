import 'package:app/services/shared_prefrence.dart';
import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier{
  final helper=SharedPrefrenceHelper();
  String? id;
  String? name;
  String? email;
  String? image;
  Future<void>loadUser()async{
    id=await helper.getUserId();
    name=await helper.getUserName();
    email=await helper.getUserEmail();
    image=await helper.getUserImage();
    notifyListeners();
  }
  Future<void> clear()async{
   await  helper.clear();
    id=null;
    name=null;
    email=null;
    image=null;
    notifyListeners();
  }
}