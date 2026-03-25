import 'package:flutter/material.dart';
import '../../core/theme/glass_card.dart';
import '../auth/profile_setup_screen.dart'; // تأكد إن مسار الملف صح

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // عملنا خلفية متدرجة (Gradient) عشان تأثير الزجاج الشفاف يبان بشكل أوضح
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0B0F19), // كحلي غامق جداً
              Color(0xFF1A1A2E), // بنفسجي ليلي
              Color(0xFF0F3460), // أزرق تركواز غامق
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // العنوان مع تأثير النيون الخفيف
                const Text(
                  'مرحباً بك في داعم',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(color: Color(0xFF00E5FF), blurRadius: 12),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // رسالة الطمأنينة
                const Text(
                  'مساحتك الآمنة للتعبير أو لدعم الآخرين.\nاختر كيف تود أن تتواجد معنا اليوم؟',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 48),

                // الخيار الأول: المستمع والداعم
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfileSetupScreen(role: 'listener'), // أو 'speaker' للكارت التاني
                      ),
                    );                  },
                  child: const GlassCard(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.hearing, color: Color(0xFF00E5FF), size: 48), // لون تركواز
                        SizedBox(height: 16),
                        Text(
                          'أريد أن أكون مستمعاً وداعماً',
                          style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // الخيار الثاني: المشارك
                GestureDetector(
                  onTap: () {
                    // TODO: تسجيل الدخول كمشارك والانتقال لاختيار الأفاتار
                  },
                  child: const GlassCard(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.spa, color: Color(0xFFB388FF), size: 48), // لون بنفسجي مريح
                        SizedBox(height: 16),
                        Text(
                          'أريد أن أشارك وأعبّر عن نفسي',
                          style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}