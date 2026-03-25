import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/glass_card.dart';
import '../../core/models/user_model.dart';
import '../../core/services/firestore_service.dart';
import '../auth/profile_setup_screen.dart';

class ProfileScreen extends StatelessWidget {
  final String uid;

  const ProfileScreen({
    Key? key,
    required this.uid,
  }) : super(key: key);

  // 🟢 دالة حساب الرتبة والتقدم
  Map<String, dynamic> _getRankDetails(int points) {
    if (points < 50) return {'rank': 'مستمع جديد 🌱', 'nextRank': 'صديق داعم 🤝', 'max': 50, 'current': points};
    if (points < 200) return {'rank': 'صديق داعم 🤝', 'nextRank': 'ملاك الرحمة 🕊️', 'max': 200, 'current': points - 50, 'totalRequired': 150};
    if (points < 500) return {'rank': 'ملاك الرحمة 🕊️', 'nextRank': 'أسطورة الدعم 👑', 'max': 500, 'current': points - 200, 'totalRequired': 300};
    return {'rank': 'أسطورة الدعم 👑', 'nextRank': 'القمة', 'max': points, 'current': points, 'totalRequired': points}; // وصل للماكس
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        title: const Text('هويتك', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B0F19), Color(0xFF1A1A2E)]),
        ),
        child: SafeArea(
          child: FutureBuilder<UserModel?>(
            future: firestoreService.getUser(uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF)));
              if (!snapshot.hasData || snapshot.data == null) return const Center(child: Text('حدث خطأ في تحميل البيانات', style: TextStyle(color: Colors.white)));

              final user = snapshot.data!;
              String displayAvatar = user.avatarId.isNotEmpty && user.avatarId != '0' ? user.avatarId : '👤';

              var rankDetails = _getRankDetails(user.empathyPoints);
              String currentRank = rankDetails['rank'];
              double progress = rankDetails['rank'] == 'أسطورة الدعم 👑' ? 1.0 : (rankDetails['current'] / (rankDetails['totalRequired'] ?? rankDetails['max']));

              return TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 800),
                builder: (context, double val, child) {
                  return Opacity(
                    opacity: val,
                    child: Transform.translate(offset: Offset(0, 20 * (1 - val)), child: child),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        width: 120, height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle, color: const Color(0xFF00E5FF).withOpacity(0.2),
                          border: Border.all(color: const Color(0xFF00E5FF), width: 3),
                          boxShadow: [BoxShadow(color: const Color(0xFF00E5FF).withOpacity(0.3), blurRadius: 20, spreadRadius: 5)],
                        ),
                        child: Center(child: Text(displayAvatar, style: const TextStyle(fontSize: 64))),
                      ),
                      const SizedBox(height: 24),
                      Text(user.nickname, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(color: const Color(0xFFFFD180).withOpacity(0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFFFD180).withOpacity(0.5))),
                        child: Text('الرتبة: $currentRank', style: const TextStyle(color: Color(0xFFFFD180), fontWeight: FontWeight.bold)),
                      ),

                      const SizedBox(height: 32),

                      // 🟢 شريط التقدم السحري
                      if (currentRank != 'أسطورة الدعم 👑')
                        GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('الرتبة القادمة: ${rankDetails['nextRank']}', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                                  Text('${user.empathyPoints} / ${rankDetails['max']} نقطة', style: const TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold, fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 10,
                                  backgroundColor: Colors.white.withOpacity(0.1),
                                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E5FF)),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 24),

                      Row(
                        children: [
                          Expanded(
                            child: GlassCard(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  const Icon(Icons.favorite, color: Color(0xFFFF8A80), size: 36),
                                  const SizedBox(height: 12),
                                  Text('${user.empathyPoints}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                                  const Text('نقاط التعاطف', style: TextStyle(color: Colors.white70)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: GlassCard(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  const Icon(Icons.chat_bubble_outline, color: Color(0xFF00E5FF), size: 36),
                                  const SizedBox(height: 12),
                                  Text('${user.sessionsCompleted}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                                  const Text('الجلسات', style: TextStyle(color: Colors.white70)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const Spacer(),

                      OutlinedButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor: const Color(0xFF1A1A2E),
                              title: const Text('تسجيل الخروج؟', style: TextStyle(color: Colors.white)),
                              content: const Text('تسجيل الخروج سيؤدي لفقدان نقاطك وجلساتك السابقة للأبد. هل أنت متأكد؟', style: TextStyle(color: Colors.white70)),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
                                TextButton(
                                  onPressed: () async {
                                    await FirebaseAuth.instance.signOut();
                                    if (context.mounted) {
                                      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const ProfileSetupScreen(role: 'listener')), (route) => false);
                                    }
                                  },
                                  child: const Text('متأكد، تسجيل الخروج', style: TextStyle(color: Color(0xFFFF8A80))),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.logout, color: Color(0xFFFF8A80)),
                        label: const Text('تسجيل الخروج (حذف الهوية)', style: TextStyle(color: Color(0xFFFF8A80), fontSize: 16)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                          side: BorderSide(color: const Color(0xFFFF8A80).withOpacity(0.5)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}