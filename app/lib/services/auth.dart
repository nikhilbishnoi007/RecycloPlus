import 'package:app/services/database.dart';
import 'package:app/services/shared_prefrence.dart';
import 'package:app/services/widget_supporter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthMethods {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseMethods _db = DatabaseMethods();
  Future<User?> signInWithGoogle() async {
    final clientId = dotenv.env['GOOGLE_CLIENT_ID'] ?? "";
    try {
      final signIn = GoogleSignIn.instance;
      await signIn.initialize(serverClientId: clientId);
      GoogleSignInAccount result = await signIn.authenticate();
      GoogleSignInAuthentication googleauth = result.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleauth.idToken,
      );
      UserCredential res = await _auth.signInWithCredential(credential);
      User? userDetail = res.user;
      if (userDetail == null) {
        throw const AuthException("Sign-in failed. Please try again.");
      }
      Map<String, dynamic> userInfoMap = {
        "uid": userDetail.uid,
        "name": userDetail.displayName,
        "email": userDetail.email,
        "image": userDetail.photoURL,
        "points": 0,
        "createdAt": FieldValue.serverTimestamp(),
      };
      await _db.createUserIfNotExists(userDetail.uid, userInfoMap);
      final helper = SharedPrefrenceHelper();
      await helper.saveUserId(userDetail.uid);
      await helper.saveUserName(userDetail.displayName!);
      await helper.saveUserEmail(userDetail.email!);
      await helper.saveUserImage(userDetail.photoURL ?? "");
      return userDetail;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw const AuthException("Google sign-in failed. Please try again.");
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? "Authentication failed");
    } catch (_) {
      throw const AuthException("Something went wrong. Please try again.");
    }
  }

  bool get isAdmin {
    final email = _auth.currentUser?.email?.toLowerCase();
    return email != null && email == AppData.adminEmail.toLowerCase();
  }

  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
    await SharedPrefrenceHelper().clear();
  }

  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException("No user logged in");
    try {
      final signIn = GoogleSignIn.instance;
      await signIn.initialize(
        serverClientId: dotenv.env['GOOGLE_CLIENT_ID'] ?? "",
      );
      final account = await signIn.authenticate();
      final credential = GoogleAuthProvider.credential(
        idToken: account.authentication.idToken,
      );
      await user.reauthenticateWithCredential(credential);
      await _db.deleteUserData(user.uid);
      await user.delete();
      await signIn.signOut();
      await SharedPrefrenceHelper().clear();
    } catch (e) {
      throw AuthException(e.toString());
    }
  }
}
