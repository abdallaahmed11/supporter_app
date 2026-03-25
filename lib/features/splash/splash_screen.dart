import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/models/user_model.dart';
import '../../core/services/firestore_service.dart';
import '../auth/profile_setup_screen.dart';
import '../room/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// 🟢 ضفنا SingleTickerProviderStateMixin عشان الأنيميشن
class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _breathingController;
  late Animation<double> _squashAnimation;

  @override
  void initState() {
    super.initState();

    // 🟢 إعداد أنيميشن التنفس (رتم بطيء جداً: 3 ثواني)
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    // أنيميشن يخلي الحجم يتغير بين 0.9 و 1.1 من الحجم الأصلي
    _squashAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOutSine),
    );

    // تشغيل الأنيميشن رايح جاي (Like breathing)
    _breathingController.repeat(reverse: true);

    _checkUserAuth();
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.dispose();
  }

  Future<void> _checkUserAuth() async {
    // ندي وقت للأنيميشن يظهر (5 ثواني)
    await Future.delayed(const Duration(seconds: 5));

    if (!mounted) return;

    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      final firestoreService = FirestoreService();
      UserModel? userModel = await firestoreService.getUser(currentUser.uid);

      if (userModel != null && mounted) {
        Navigator.pushReplacement(
          context,
          // 🟢 تعديل: إضافة انتقال ناعم (FadeTransition) بدل الانتقال العادي
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => HomeScreen(uid: userModel.uid, nickname: userModel.nickname, role: userModel.role),
            transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
            transitionDuration: const Duration(milliseconds: 1500), // ثانية ونص نعومة
          ),
        );
        return;
      }
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const ProfileSetupScreen(role: 'listener'),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 1500),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B0F19), Color(0xFF1A1A2E)], // الوان هادية ومريحة
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 🟢 اللوجو بيتنفس
              ScaleTransition(
                scale: _squashAnimation,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF00E5FF).withOpacity(0.1),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF00E5FF).withOpacity(0.2), blurRadius: 40, spreadRadius: 10)
                    ],
                  ),
                  child: const Icon(Icons.favorite, size: 90, color: Color(0xFF00E5FF)),
                ),
              ),
              const SizedBox(height: 48),

              // 🟢 أنيميشن ظهور النصوص بنعومة تدريجية (AnimatedOpacity)
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(seconds: 2),
                curve: Curves.easeIn,
                builder: (context, double val, child) {
                  return Opacity(
                    opacity: val,
                    child: child,
                  );
                },
                child: const Column(
                  children: [
                    Text(
                      'المساحة الآمنة',
                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2, fontFamily: 'Cairo'),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'أغمض عينيك... وتنفس... أنت هنا بأمان',
                      style: TextStyle(fontSize: 16, color: Colors.white60, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 64),
              // مؤشر تحميل هادي جداً
              const SizedBox(
                width: 30, height: 30,
                child: CircularProgressIndicator(color: Colors.white24, strokeWidth: 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}