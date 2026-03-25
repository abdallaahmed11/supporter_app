import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/glass_card.dart';
import '../../core/models/user_model.dart';
import '../../core/services/room_service.dart';
import 'room_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final String uid;
  final String nickname;
  final String role;

  const HomeScreen({
    Key? key,
    required this.uid,
    required this.nickname,
    required this.role
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isSearching = false;

  final List<String> _topics = ['فضفضة عامة ☕', 'ضغط دراسة 📚', 'عاطفي 💔', 'اكتئاب ووحدة 🌧️'];
  String _selectedTopic = 'فضفضة عامة ☕';

  // 🟢 رسائل الطمأنينة
  final List<String> _dailyQuotes = [
    'لا بأس ألا تكون بخير دائماً 💙',
    'أنت لست وحدك، نحن هنا لنسمعك 🌿',
    'كل يوم هو بداية جديدة ✨',
    'خذ نفساً عميقاً.. كل شيء سيمضي 🍃',
    'صوتك مسموع ومشاعرك مقدرة 🕊️'
  ];
  late String _todaysQuote;

  late AnimationController _radarController;
  late AnimationController _floatController; // 🟢 متحكم الطفو للرسالة

  @override
  void initState() {
    super.initState();
    _todaysQuote = _dailyQuotes[Random().nextInt(_dailyQuotes.length)]; // نختار رسالة عشوائية

    _radarController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000));

    // 🟢 إعداد أنيميشن الطفو (رسالة الطمأنينة)
    _floatController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _radarController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  Future<void> _startMatchmaking() async {
    setState(() {
      _isSearching = true;
      _radarController.repeat();
    });

    try {
      UserModel currentUser = UserModel(uid: widget.uid, nickname: widget.nickname, avatarId: '0', role: widget.role);
      RoomService roomService = RoomService();
      String roomId = await roomService.findOrCreateRoom(currentUser, _selectedTopic);

      if (mounted) {
        _radarController.stop();
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => RoomScreen(roomId: roomId, currentUserId: widget.uid, currentUserNickname: widget.nickname),
            transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
            transitionDuration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
    } finally {
      if (mounted) {
        setState(() => _isSearching = false);
        _radarController.stop();
      }
    }
  }

  void _showCommunityGuidelines() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: const BoxDecoration(color: Color(0xFF1A1A2E), borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 24),
            const Row(children: [Icon(Icons.shield_outlined, color: Color(0xFF69F0AE), size: 32), SizedBox(width: 12), Text('ميثاق المساحة الآمنة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white))]),
            const SizedBox(height: 24),
            _buildRuleItem(Icons.visibility_off, 'السرية التامة', 'ما يقال هنا يبقى هنا. هويتك وهويتهم بأمان.'),
            _buildRuleItem(Icons.favorite_border, 'الاحترام والتعاطف', 'نحن هنا لندعم بعضنا، لا مكان للتنمر أو الاستهزاء.'),
            _buildRuleItem(Icons.gavel, 'بدون أحكام', 'استمع لتفهم، لا لتُطلق الأحكام أو المواعظ.'),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () { Navigator.pop(context); _startMatchmaking(); },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF69F0AE).withOpacity(0.2), foregroundColor: const Color(0xFF69F0AE), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: const Color(0xFF69F0AE).withOpacity(0.5)))),
              child: const Text('أوافق وأتعهد بالالتزام', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleItem(IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF00E5FF), size: 24), const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)), const SizedBox(height: 4), Text(desc, style: const TextStyle(fontSize: 14, color: Colors.white60, height: 1.4))])),
        ],
      ),
    );
  }

  Widget _buildRadarAnimation() {
    return AnimatedBuilder(
      animation: _radarController,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(width: 180 + (_radarController.value * 120), height: 180 + (_radarController.value * 120), decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF00E5FF).withOpacity(1.0 - _radarController.value))),
            Container(width: 120 + (_radarController.value * 90), height: 120 + (_radarController.value * 90), decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF00E5FF).withOpacity((1.0 - _radarController.value) * 0.6))),
            Container(padding: const EdgeInsets.all(28), decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF1A1A2E), boxShadow: [BoxShadow(color: const Color(0xFF00E5FF).withOpacity(0.4), blurRadius: 30, spreadRadius: 8)]), child: const Icon(Icons.radar, color: Color(0xFF00E5FF), size: 56)),
          ],
        );
      },
    );
  }

  Widget _buildAnimatedItem({required int index, required Widget child}) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + (index * 200)),
      curve: Curves.easeOutQuart,
      builder: (context, double val, child) {
        return Opacity(opacity: val, child: Transform.translate(offset: Offset(0, 30 * (1 - val)), child: child));
      },
      child: child,
    );
  }

  Widget _buildMatchmakingView() {
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0B0F19), Color(0xFF1A1A2E)])),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 🟢 رسالة الطمأنينة العائمة
              _buildAnimatedItem(index: 0, child: AnimatedBuilder(
                animation: _floatController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, 5 * sin(_floatController.value * 2 * pi)), // حركة طفو ناعمة
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.self_improvement_rounded, color: Color(0xFFB388FF)),
                          const SizedBox(width: 12),
                          Expanded(child: Text(_todaysQuote, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))),
                        ],
                      ),
                    ),
                  );
                },
              )),

              const SizedBox(height: 32),

              _buildAnimatedItem(index: 1, child: Text('أهلاً بك، ${widget.nickname}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white))),
              _buildAnimatedItem(index: 2, child: Text(widget.role == 'listener' ? 'دورك اليوم: مستمع وداعم 💙' : 'دورك اليوم: مشارك 💜', style: const TextStyle(fontSize: 16, color: Colors.white70))),

              const SizedBox(height: 48),
              _buildAnimatedItem(index: 3, child: const Text('بماذا تشعر اليوم؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white))),
              const SizedBox(height: 16),

              _buildAnimatedItem(index: 4, child: Wrap(
                spacing: 12, runSpacing: 12,
                children: _topics.map((topic) {
                  bool isSelected = _selectedTopic == topic;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedTopic = topic),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF00E5FF).withOpacity(0.2) : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: isSelected ? const Color(0xFF00E5FF) : Colors.transparent),
                      ),
                      child: Text(topic, style: TextStyle(color: isSelected ? const Color(0xFF00E5FF) : Colors.white70, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    ),
                  );
                }).toList(),
              )),

              const Spacer(),

              if (_isSearching)
                _buildRadarAnimation()
              else
                _buildAnimatedItem(index: 5, child: GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(Icons.radar, color: Color(0xFF00E5FF), size: 64),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _showCommunityGuidelines,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00E5FF).withOpacity(0.2),
                          foregroundColor: const Color(0xFF00E5FF),
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: const Color(0xFF00E5FF).withOpacity(0.5))),
                        ),
                        child: const Text('البحث في هذه المساحة', style: TextStyle(fontSize: 18)),
                      ),
                    ],
                  ),
                )),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildMatchmakingView(),
      ProfileScreen(uid: widget.uid),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05), width: 1))),
        child: BottomNavigationBar(
          elevation: 0, backgroundColor: const Color(0xFF0B0F19), selectedItemColor: const Color(0xFF00E5FF), unselectedItemColor: Colors.white38,
          currentIndex: _currentIndex, onTap: (index) => setState(() => _currentIndex = index),
          items: const [BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'الرئيسية'), BottomNavigationBarItem(icon: Icon(Icons.person_pin_rounded), label: 'حسابي')],
        ),
      ),
    );
  }
}