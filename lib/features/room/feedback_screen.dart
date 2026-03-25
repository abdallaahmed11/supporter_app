import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/glass_card.dart';
import 'home_screen.dart';

class FeedbackScreen extends StatefulWidget {
  final String currentUserId;
  final String currentUserNickname;
  final String role;

  const FeedbackScreen({
    Key? key,
    required this.currentUserId,
    required this.currentUserNickname,
    required this.role,
  }) : super(key: key);

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> with TickerProviderStateMixin {
  int _selectedRating = 0;
  bool _isCelebrating = false; // 🟢 للتحكم في أنيميشن الجايزة
  late AnimationController _celebrationController;

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    if (_selectedRating == 0) return;

    // 🟢 نظهر أنيميشن الجايزة
    setState(() => _isCelebrating = true);
    _celebrationController.forward();

    try {
      // تحديث نقاط التعاطف وعدد الجلسات في الفايربيز
      await FirebaseFirestore.instance.collection('Users').doc(widget.currentUserId).update({
        'empathyPoints': FieldValue.increment(10), // +10 نقاط
        'sessionsCompleted': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error updating points: $e');
    }

    // 🟢 نستنى ثانيتين اليوزر يفرح بالأنيميشن وبعدين نرجعه للرئيسية
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => HomeScreen(uid: widget.currentUserId, nickname: widget.currentUserNickname, role: widget.role),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0B0F19), Color(0xFF1A1A2E)]),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.spa_rounded, color: Color(0xFF69F0AE), size: 64),
                      const SizedBox(height: 24),
                      const Text('انتهت الجلسة بسلام', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 12),
                      const Text('كيف تشعر الآن بعد هذه المساحة؟', style: TextStyle(fontSize: 16, color: Colors.white70), textAlign: TextAlign.center),
                      const SizedBox(height: 48),

                      GlassCard(
                        padding: const EdgeInsets.all(24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildRatingEmoji('😞', 1),
                            _buildRatingEmoji('😐', 2),
                            _buildRatingEmoji('😌', 3),
                            _buildRatingEmoji('✨', 4),
                          ],
                        ),
                      ),
                      const SizedBox(height: 48),

                      SizedBox(
                        width: double.infinity, height: 56,
                        child: ElevatedButton(
                          onPressed: _selectedRating == 0 || _isCelebrating ? null : _submitFeedback,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00E5FF),
                            foregroundColor: const Color(0xFF0B0F19),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            disabledBackgroundColor: Colors.white12,
                          ),
                          child: const Text('إرسال العودة للرئيسية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 🟢 أنيميشن الجايزة والنقاط
              if (_isCelebrating)
                Container(
                  color: const Color(0xFF0B0F19).withOpacity(0.8), // تظليم الخلفية
                  child: Center(
                    child: ScaleTransition(
                      scale: CurvedAnimation(parent: _celebrationController, curve: Curves.elasticOut),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🏆', style: TextStyle(fontSize: 100)),
                          const SizedBox(height: 16),
                          const Text('+10', style: TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Color(0xFFFFD180))),
                          Text('نقاط تعاطف!', style: TextStyle(fontSize: 24, color: Colors.white.withOpacity(0.9))),
                          const SizedBox(height: 8),
                          const Text('شكراً لكونك سبباً في راحة إنسان اليوم', style: TextStyle(fontSize: 14, color: Color(0xFF69F0AE))),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRatingEmoji(String emoji, int ratingValue) {
    bool isSelected = _selectedRating == ratingValue;
    return GestureDetector(
      onTap: () => setState(() => _selectedRating = ratingValue),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00E5FF).withOpacity(0.3) : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(color: isSelected ? const Color(0xFF00E5FF) : Colors.transparent, width: 2),
        ),
        child: AnimatedScale(
          scale: isSelected ? 1.3 : 1.0,
          duration: const Duration(milliseconds: 300),
          child: Text(emoji, style: const TextStyle(fontSize: 32)),
        ),
      ),
    );
  }
}