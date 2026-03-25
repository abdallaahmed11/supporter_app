import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/models/room_model.dart';
import '../../core/models/message_model.dart';
import '../../core/services/room_service.dart';
import '../../core/theme/glass_card.dart';
import '../../core/constants/questions.dart';
import 'feedback_screen.dart';
import 'home_screen.dart';

class RoomScreen extends StatefulWidget {
  final String roomId;
  final String currentUserId;
  final String currentUserNickname;

  const RoomScreen({
    Key? key,
    required this.roomId,
    required this.currentUserId,
    this.currentUserNickname = 'لاعب',
  }) : super(key: key);

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> with WidgetsBindingObserver {
  final RoomService _roomService = RoomService();
  final TextEditingController _messageController = TextEditingController();

  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  bool _isTyping = false;

  final List<String> _badWords = ['غبي', 'حمار', 'كلب', 'زفت', 'قذر'];

  // 🟢 قائمة أسئلة كسر الجليد
  final List<String> _iceBreakerQuestions = [
    'لو كان بإمكانك السفر عبر الزمن، لأي لحظة ستعود؟ 🕰️',
    'ما هو أكثر شيء يجعلك تشعر بالسلام الداخلي؟ 🍃',
    'ما هي النصيحة التي كنت تتمنى أن تسمعها اليوم؟ 💌',
    'لو كانت حياتك فيلماً، ما هو عنوانه؟ 🎬',
    'ما هي أكبر عقبة تغلبت عليها مؤخراً؟ 🧗‍♂️',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _messageController.dispose();
    _audioRecorder.dispose();
    _roomService.setTypingStatus(widget.roomId, widget.currentUserId, false);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      _roomService.leaveRoom(widget.roomId, widget.currentUserId);
      _roomService.setTypingStatus(widget.roomId, widget.currentUserId, false);
    }
  }

  String _filterBadWords(String text) {
    String filteredText = text;
    for (String word in _badWords) {
      filteredText = filteredText.replaceAll(RegExp(word, caseSensitive: false), '***');
    }
    return filteredText;
  }

  String _formatTime(DateTime time) {
    int h = time.hour;
    int m = time.minute;
    String ampm = h >= 12 ? 'م' : 'ص';
    if (h > 12) h -= 12;
    if (h == 0) h = 12;
    String mm = m.toString().padLeft(2, '0');
    return '$h:$mm $ampm';
  }

  void _onTextChanged(String text) {
    if (text.isNotEmpty && !_isTyping) {
      setState(() => _isTyping = true);
      _roomService.setTypingStatus(widget.roomId, widget.currentUserId, true);
    } else if (text.isEmpty && _isTyping) {
      setState(() => _isTyping = false);
      _roomService.setTypingStatus(widget.roomId, widget.currentUserId, false);
    }
  }

  void _sendTextMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final cleanText = _filterBadWords(text);
    HapticFeedback.lightImpact();

    final message = MessageModel(
      messageId: FirebaseFirestore.instance.collection('Rooms').doc().id,
      senderId: widget.currentUserId,
      senderName: widget.currentUserNickname,
      text: cleanText,
      type: 'text',
      timestamp: DateTime.now(),
    );

    _roomService.sendMessage(widget.roomId, message);
    _messageController.clear();

    setState(() => _isTyping = false);
    _roomService.setTypingStatus(widget.roomId, widget.currentUserId, false);
  }

  // 🟢 دالة إرسال سؤال كسر الجليد (رسالة من النظام)
  void _sendIceBreakerMessage() {
    HapticFeedback.mediumImpact();
    String randomQ = _iceBreakerQuestions[Random().nextInt(_iceBreakerQuestions.length)];

    final message = MessageModel(
      messageId: FirebaseFirestore.instance.collection('Rooms').doc().id,
      senderId: 'system', // مرسل وهمي (النظام)
      senderName: 'المساحة الآمنة',
      text: '🧊 سؤال لكسر الجليد:\n$randomQ',
      type: 'system',
      timestamp: DateTime.now(),
    );
    _roomService.sendMessage(widget.roomId, message);
  }

  // 🟢 نافذة اختيار الرياكت
  void _showReactionMenu(String messageId, bool isMe) {
    if (isMe) return; // بنخلي اللاعب يعمل رياكت على رسايل الطرف التاني بس

    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['❤️', '🫂', '🩹', '✨', '👏'].map((emoji) => GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              _roomService.reactToMessage(widget.roomId, messageId, emoji);
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 32)),
            ),
          )).toList(),
        ),
      ),
    );
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final dir = await getTemporaryDirectory();
        final path = '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(
            const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 44100),
            path: path
        );
        setState(() => _isRecording = true);
        HapticFeedback.selectionClick();
      }
    } catch (e) { print("خطأ في بدء التسجيل: $e"); }
  }

  Future<void> _stopRecordingAndSend() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() => _isRecording = false);

      if (path != null) {
        File audioFile = File(path.replaceFirst('file://', ''));
        if (await audioFile.exists()) {
          List<int> fileBytes = await audioFile.readAsBytes();
          if (fileBytes.length < 1000) return;
          String base64String = base64Encode(fileBytes);

          HapticFeedback.lightImpact();

          final message = MessageModel(
            messageId: FirebaseFirestore.instance.collection('Rooms').doc().id,
            senderId: widget.currentUserId,
            senderName: widget.currentUserNickname,
            type: 'audio',
            audioBase64: base64String,
            timestamp: DateTime.now(),
          );

          _roomService.sendMessage(widget.roomId, message);
        }
      }
    } catch (e) { print("خطأ في إيقاف التسجيل: $e"); }
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('إنهاء الجلسة؟', style: TextStyle(color: Colors.white)),
        content: const Text('هل أنت متأكد أنك تريد مغادرة هذه المساحة الآمنة؟', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _roomService.leaveRoom(widget.roomId, widget.currentUserId);
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => FeedbackScreen(currentUserId: widget.currentUserId, currentUserNickname: widget.currentUserNickname, role: 'speaker'),
                    transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
                    transitionDuration: const Duration(seconds: 1),
                  ),
                );
              }
            },
            child: const Text('مغادرة', style: TextStyle(color: Color(0xFFFF8A80))),
          ),
        ],
      ),
    );
  }

  Future<void> _reportAndBlockUser() async {
    try {
      await FirebaseFirestore.instance.collection('Reports').add({
        'roomId': widget.roomId,
        'reporterId': widget.currentUserId,
        'timestamp': FieldValue.serverTimestamp(),
        'reason': 'انتهاك قواعد المساحة الآمنة (محظور)',
      });

      DocumentSnapshot roomDoc = await FirebaseFirestore.instance.collection('Rooms').doc(widget.roomId).get();
      if (roomDoc.exists) {
        List<dynamic> participants = roomDoc['participants'];
        String otherUserId = participants.firstWhere((id) => id != widget.currentUserId, orElse: () => '');
        if (otherUserId.isNotEmpty) {
          await _roomService.blockUser(widget.currentUserId, otherUserId);
        }
      }

      await _roomService.leaveRoom(widget.roomId, widget.currentUserId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حظر المستخدم وإبلاغ الإدارة.')));
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen(uid: widget.currentUserId, nickname: widget.currentUserNickname, role: 'speaker')),
              (route) => false,
        );
      }
    } catch (e) { print('خطأ: $e'); }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        _showExitDialog();
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent, elevation: 0, automaticallyImplyLeading: false,
          actions: [
            IconButton(icon: const Icon(Icons.block, color: Colors.orange, size: 20), onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: const Color(0xFF1A1A2E),
                  title: const Text('إبلاغ وحظر؟', style: TextStyle(color: Colors.white)),
                  content: const Text('هل قام هذا الشخص بانتهاك قواعد المساحة؟ سيتم حظره نهائياً ولن تقابله مرة أخرى.', style: TextStyle(color: Colors.white70)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
                    TextButton(onPressed: () {Navigator.pop(context); _reportAndBlockUser(); }, child: const Text('حظر ومغادرة', style: TextStyle(color: Colors.orange))),
                  ],
                ),
              );
            },
            ),
            TextButton.icon(onPressed: _showExitDialog, icon: const Icon(Icons.exit_to_app_rounded, color: Color(0xFFFF8A80), size: 18), label: const Text('مغادرة', style: TextStyle(color: Color(0xFFFF8A80), fontSize: 13))),
            const SizedBox(width: 8),
          ],
        ),

        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0B0F19), Color(0xFF1A1A2E)]),
          ),
          child: SafeArea(
            child: StreamBuilder<RoomModel>(
              stream: _roomService.getRoomStream(widget.roomId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF)));
                final room = snapshot.data!;

                return AnimatedSwitcher(
                  duration: const Duration(seconds: 1),
                  child: room.status == 'waiting'
                      ? Center(
                    key: const ValueKey('waiting'),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 60, height: 60,
                          child: CircularProgressIndicator(color: Color(0xFFB388FF), strokeWidth: 3),
                        ),
                        const SizedBox(height: 32),
                        Text('نهيئ لك المساحة الآن... التنفس بعمق يساعد', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16, fontStyle: FontStyle.italic)),
                        const SizedBox(height: 8),
                        Text('(${room.participants.length}/2)', style: const TextStyle(color: Colors.white38, fontSize: 14)),
                      ],
                    ),
                  )
                      : Column(
                    key: const ValueKey('active'),
                    children: [
                      TweenAnimationBuilder(
                        tween: Tween<Offset>(begin: const Offset(0, -1), end: const Offset(0, 0)),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOutBack,
                        builder: (context, Offset offset, child) {
                          return FractionalTranslation(translation: offset, child: child);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: GlassCard(
                            child: Column(
                              children: [
                                const Text('سؤال لتفتّح القلوب', style: TextStyle(color: Color(0xFF00E5FF), fontSize: 14)),
                                const SizedBox(height: 12),
                                Text(AppQuestions.roomQuestions[room.roomId.hashCode.abs() % AppQuestions.roomQuestions.length], textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, height: 1.4)),
                              ],
                            ),
                          ),
                        ),
                      ),

                      Expanded(
                        child: StreamBuilder<List<MessageModel>>(
                          stream: _roomService.getMessagesStream(widget.roomId),
                          builder: (context, chatSnapshot) {
                            if (!chatSnapshot.hasData) return const SizedBox();
                            final messages = chatSnapshot.data!;

                            return TweenAnimationBuilder(
                              tween: Tween<double>(begin: 0, end: 1),
                              duration: const Duration(seconds: 1),
                              builder: (context, double val, child) {
                                return Opacity(opacity: val, child: child);
                              },
                              child: ListView.builder(
                                reverse: true,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: messages.length,
                                itemBuilder: (context, index) {
                                  final msg = messages[index];
                                  final isMe = msg.senderId == widget.currentUserId;

                                  // 🟢 لو الرسالة من النظام (سؤال كسر الجليد)
                                  if (msg.type == 'system') {
                                    return Container(
                                      margin: const EdgeInsets.symmetric(vertical: 16),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF69F0AE).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: const Color(0xFF69F0AE).withOpacity(0.3)),
                                      ),
                                      child: Text(msg.text, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF69F0AE), fontSize: 15, fontWeight: FontWeight.bold, height: 1.5)),
                                    );
                                  }

                                  return TweenAnimationBuilder(
                                    duration: const Duration(milliseconds: 400),
                                    tween: Tween<double>(begin: 0.5, end: 1),
                                    curve: Curves.easeOutBack,
                                    builder: (context, double val, child) {
                                      return Transform.scale(scale: val, alignment: isMe ? Alignment.centerRight : Alignment.centerLeft, child: child);
                                    },
                                    // 🟢 إضافة GestureDetector عشان نقدر نعمل ضغطة مطولة وندي رياكت
                                    child: GestureDetector(
                                      onLongPress: () => _showReactionMenu(msg.messageId, isMe),
                                      child: Align(
                                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Container(
                                              margin: const EdgeInsets.only(bottom: 16), // زودنا المسافة عشان الرياكت
                                              padding: const EdgeInsets.all(12),
                                              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                                              decoration: BoxDecoration(
                                                color: isMe ? const Color(0xFF00E5FF).withOpacity(0.15) : Colors.white.withOpacity(0.08),
                                                borderRadius: BorderRadius.only(
                                                  topLeft: const Radius.circular(16), topRight: const Radius.circular(16),
                                                  bottomLeft: Radius.circular(isMe ? 16 : 2),
                                                  bottomRight: Radius.circular(isMe ? 2 : 16),
                                                ),
                                                border: Border.all(color: isMe ? const Color(0xFF00E5FF).withOpacity(0.3) : Colors.white.withOpacity(0.05)),
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (!isMe) ...[
                                                    Text(msg.senderName, style: const TextStyle(color: Color(0xFFB388FF), fontSize: 12, fontWeight: FontWeight.bold)),
                                                    const SizedBox(height: 4),
                                                  ],
                                                  if (msg.type == 'text') Text(msg.text, style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4))
                                                  else if (msg.type == 'audio' && msg.audioBase64 != null) AudioPlayerWidget(audioBase64: msg.audioBase64!),
                                                  const SizedBox(height: 6),
                                                  Align(alignment: Alignment.bottomRight, child: Text(_formatTime(msg.timestamp), style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10))),
                                                ],
                                              ),
                                            ),
                                            // 🟢 عرض الرياكت لو موجود
                                            if (msg.reaction != null)
                                              Positioned(
                                                bottom: 4,
                                                right: isMe ? null : -10,
                                                left: isMe ? -10 : null,
                                                child: Container(
                                                  padding: const EdgeInsets.all(6),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFF1A1A2E),
                                                    shape: BoxShape.circle,
                                                    border: Border.all(color: const Color(0xFFB388FF).withOpacity(0.6)),
                                                  ),
                                                  child: Text(msg.reaction!, style: const TextStyle(fontSize: 16)),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),

                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        child: (room.status == 'closed' || room.participants.length < 2)
                            ? Padding(
                          key: const ValueKey('closed_input'),
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                                child: const Text('لقد غادر الطرف الآخر المساحة هدوءاً.', textAlign: TextAlign.center, style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 14)),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  await _roomService.leaveRoom(widget.roomId, widget.currentUserId);
                                  if (mounted) {
                                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => FeedbackScreen(currentUserId: widget.currentUserId, currentUserNickname: widget.currentUserNickname, role: 'speaker')));
                                  }
                                },
                                icon: const Icon(Icons.spa_rounded, size: 20),
                                label: const Text('نهي الجلسة بسلام', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF8A80), foregroundColor: const Color(0xFF0B0F19), minimumSize: const Size(double.infinity, 56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                              ),
                            ],
                          ),
                        )
                            : Column(
                          key: const ValueKey('active_input'),
                          children: [
                            if (room.typingUsers.contains(room.participants.firstWhere((id) => id != widget.currentUserId, orElse: () => '')))
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                                child: Align(alignment: Alignment.centerLeft, child: Text('يكتب بصدق الآن...', style: TextStyle(color: Color(0xFFB388FF), fontSize: 13, fontStyle: FontStyle.italic))),
                              ),

                            // 🟢 زرار كسر الجليد السحري
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: ActionChip(
                                  backgroundColor: const Color(0xFF00E5FF).withOpacity(0.1),
                                  side: BorderSide(color: const Color(0xFF00E5FF).withOpacity(0.3)),
                                  label: const Text('🧊 كسر الجليد', style: TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.bold)),
                                  onPressed: _sendIceBreakerMessage,
                                ),
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: GlassCard(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                child: Row(
                                  children: [
                                    GestureDetector(
                                      onLongPress: _startRecording, onLongPressUp: _stopRecordingAndSend,
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 300),
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(shape: BoxShape.circle, color: _isRecording ? Colors.redAccent : const Color(0xFF00E5FF).withOpacity(0.15)),
                                        child: Icon(_isRecording ? Icons.mic_rounded : Icons.mic_none_rounded, color: _isRecording ? Colors.white : const Color(0xFF00E5FF)),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(child: TextField(controller: _messageController, onChanged: _onTextChanged, style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: _isRecording ? 'نسجل بوحك...' : 'تحدث... نحن هنا لنسمعك', hintStyle: TextStyle(color: _isRecording ? Colors.redAccent : Colors.white38), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 16)), enabled: !_isRecording)),
                                    IconButton(icon: const Icon(Icons.send_rounded, color: Color(0xFF00E5FF)), onPressed: _sendTextMessage),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class AudioPlayerWidget extends StatefulWidget {
  final String audioBase64;
  const AudioPlayerWidget({Key? key, required this.audioBase64}) : super(key: key);
  @override State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}
class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isLoading = false;

  @override void initState() {
    super.initState();
    _audioPlayer.onPlayerStateChanged.listen((state) { if (mounted) setState(() => _isPlaying = state == PlayerState.playing); });
    _audioPlayer.onPlayerComplete.listen((_) { if (mounted) setState(() => _isPlaying = false); });
  }
  @override void dispose() { _audioPlayer.dispose(); super.dispose(); }

  Future<void> _togglePlay() async {
    if (_isPlaying) { await _audioPlayer.pause(); } else {
      setState(() => _isLoading = true);
      try {
        Uint8List audioBytes = base64Decode(widget.audioBase64);
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/temp_play_${DateTime.now().millisecondsSinceEpoch}.m4a');
        await file.writeAsBytes(audioBytes);
        await _audioPlayer.play(DeviceFileSource(file.path));
      } catch (e) { print("Error: $e"); } finally { if (mounted) setState(() => _isLoading = false); }
    }
  }

  @override Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: _isLoading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Icon(_isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled, color: Colors.white, size: 36),
          onPressed: _isLoading ? null : _togglePlay,
        ),
        const Text('رسالة من القلب 🎵', style: TextStyle(color: Colors.white70, fontSize: 14)),
      ],
    );
  }
}