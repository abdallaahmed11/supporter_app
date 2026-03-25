import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 1. مزود (Provider) لنسخة فايربيز الأساسية
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

// 2. مزود بيراقب حالة المستخدم (هل مسجل دخول ولا لأ) لحظة بلحظة
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

// 3. الكلاس الأساسي اللي فيه دوال تسجيل الدخول
class AuthService {
  final FirebaseAuth _auth;

  AuthService(this._auth);

  // دالة تسجيل الدخول المجهول
  Future<User?> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      return userCredential.user; // هيرجع الـ User اللي جواه الـ uid المخفي
    } on FirebaseAuthException catch (e) {
      // هنا نقدر نعرض رسالة خطأ للمستخدم لو حصلت مشكلة في النت مثلاً
      print("خطأ في تسجيل الدخول المجهول: ${e.message}");
      return null;
    }
  }

  // دالة تسجيل الخروج (هنحتاجها لو المستخدم قرر يمسح بياناته ويخرج)
  Future<void> signOut() async {
    await _auth.signOut();
  }
}

// 4. مزود لخدمة الـ AuthService عشان نستخدمه في أي شاشة بسهولة
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(firebaseAuthProvider));
});