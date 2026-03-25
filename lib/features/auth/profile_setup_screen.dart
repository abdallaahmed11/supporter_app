import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/models/user_model.dart';
import '../../core/services/firestore_service.dart';
import '../../core/theme/glass_card.dart';
import '../room/home_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  final String role;

  const ProfileSetupScreen({Key? key, required this.role}) : super(key: key);

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

// 🟢 TickerProviderStateMixin عشان نشغل كذا أنيميشن مع بعض
class _ProfileSetupScreenState extends State<ProfileSetupScreen> with TickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;

  final List<String> _avatars = ['🦊', '🐼', '🦁', '🦉', '👻', '🤖', '👽', '🦖'];
  int _selectedAvatarIndex = 0;

  // 🟢 الأسماء العشوائية السحرية
  final List<String> _randomNames = [
    'سحابة هادئة ☁️', 'نجم ساطع ✨', 'نسمة فجر 🌅', 'بحر هادئ 🌊',
    'طائر حر 🕊️', 'قمر منير 🌙', 'زهرة برية 🌸', 'غيمة مطر 🌧️'
  ];

  // 🟢 متحكمات الأنيميشن
  late AnimationController _diceController;
  late AnimationController _entranceController;

  @override
  void initState() {
    super.initState();

    // أنيميشن النرد
    _diceController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));

    // أنيميشن الدخول السينمائي للشاشة
    _entranceController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _entranceController.forward(); // نشغله أول ما الشاشة تفتح
  }

  @override
  void dispose() {
    _diceController.dispose();
    _entranceController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  // 🟢 دالة توليد الاسم مع أنيميشن النرد
  void _generateRandomName() {
    _diceController.forward(from: 0.0); // نلف النرد
    setState(() {
      _nameController.text = _randomNames[Random().nextInt(_randomNames.length)];
    });
  }

  Future<void> _createProfile() async {
    final nickname = _nameController.text.trim();
    if (nickname.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى كتابة اسم أو استخدام النرد 🎲')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      UserCredential userCred = await FirebaseAuth.instance.signInAnonymously();

      UserModel newUser = UserModel(
        uid: userCred.user!.uid,
        nickname: nickname,
        avatarId: _avatars[_selectedAvatarIndex],
        role: widget.role,
        empathyPoints: 0,
        sessionsCompleted: 0,
      );

      await FirestoreService().saveUser(newUser);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => HomeScreen(uid: newUser.uid, nickname: newUser.nickname, role: newUser.role),
            transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
            transitionDuration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 🟢 ويدجت مساعدة للأنيميشن التدريجي
  Widget _buildAnimatedItem(int index, Widget child) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _entranceController,
          curve: Interval(index * 0.1, 1.0, curve: Curves.easeOutBack),
        ),
      ),
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: _entranceController,
          curve: Interval(index * 0.1, 1.0, curve: Curves.easeIn),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0B0F19), Color(0xFF1A1A2E)]),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildAnimatedItem(0, const Text('اختر هويتك', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white))),
                  const SizedBox(height: 8),
                  _buildAnimatedItem(1, const Text('ستظل هويتك الحقيقية مجهولة دائماً', style: TextStyle(color: Colors.white70, fontSize: 16))),
                  const SizedBox(height: 40),

                  _buildAnimatedItem(2, GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 16, mainAxisSpacing: 16),
                    itemCount: _avatars.length,
                    itemBuilder: (context, index) {
                      bool isSelected = _selectedAvatarIndex == index;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedAvatarIndex = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.elasticOut,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? const Color(0xFF00E5FF).withOpacity(0.3) : Colors.white.withOpacity(0.05),
                            border: Border.all(color: isSelected ? const Color(0xFF00E5FF) : Colors.transparent, width: 2),
                          ),
                          child: Center(
                            child: AnimatedScale(
                              scale: isSelected ? 1.2 : 1.0,
                              duration: const Duration(milliseconds: 300),
                              child: Text(_avatars[index], style: const TextStyle(fontSize: 32)),
                            ),
                          ),
                        ),
                      );
                    },
                  )),

                  const SizedBox(height: 40),

                  _buildAnimatedItem(3, GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Row(
                      children: [
                        // 🟢 زرار النرد بالأنيميشن
                        RotationTransition(
                          turns: Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _diceController, curve: Curves.easeOut)),
                          child: IconButton(
                            icon: const Icon(Icons.casino_rounded, color: Color(0xFF00E5FF), size: 32),
                            onPressed: _generateRandomName,
                            tooltip: 'اسم عشوائي',
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _nameController,
                            style: const TextStyle(color: Colors.white, fontSize: 18),
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              hintText: 'اكتب اسماً مستعاراً...',
                              hintStyle: TextStyle(color: Colors.white38),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48), // عشان نوزن المساحة قصاد النرد
                      ],
                    ),
                  )),

                  const SizedBox(height: 40),

                  _buildAnimatedItem(4, SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _createProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E5FF),
                        foregroundColor: const Color(0xFF0B0F19),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Color(0xFF0B0F19))
                          : const Text('دخول المساحة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}