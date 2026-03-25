import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_protector/screen_protector.dart';

// مسار شاشة البداية اللي عملناها (تأكد إن المسار مطابق لترتيب الفولدرات عندك)
import 'features/onboarding/onboarding_screen.dart';
import 'features/splash/splash_screen.dart';

void main() async {
  // 1. التأكد من تهيئة بيئة فلاتر قبل تشغيل أي أكواد خارجية
  WidgetsFlutterBinding.ensureInitialized();

  // 2. تهيئة فايربيز (هنا هيقرا الإعدادات تلقائياً من ملف google-services.json اللي ضفته في الأندرويد)
  await Firebase.initializeApp();

  // 3. تفعيل الحماية الصارمة: منع أخذ لقطات شاشة أو تسجيل فيديو للشاشة
  await ScreenProtector.preventScreenshotOn();

  // 4. تشغيل التطبيق وتغليفه بـ ProviderScope عشان نقدر نستخدم Riverpod في أي مكان
  runApp(const ProviderScope(child: SupporterApp()));
}

class SupporterApp extends StatelessWidget {
  const SupporterApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // إخفاء علامة الـ Debug
      title: 'داعم: رومات الشفاء',

      // إعدادات الـ Theme للجو المستقبلي الهادئ
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0F19), // كحلي غامق جداً ومريح للعين
        primaryColor: const Color(0xFF00E5FF), // لون تركواز نيون
      ),

      // توجيه المستخدم لأول شاشة في التطبيق
      home: const SplashScreen(),
    );
  }
}