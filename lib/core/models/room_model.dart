class RoomModel {
  final String roomId;
  final List<String> participants;
  final String status;
  final List<String> typingUsers;
  final String topic; // 🟢 التعديل الجديد: موضوع الغرفة

  RoomModel({
    required this.roomId,
    required this.participants,
    required this.status,
    this.typingUsers = const [],
    this.topic = 'عام', // 🟢 الموضوع الافتراضي
  });

  Map<String, dynamic> toMap() {
    return {
      'roomId': roomId,
      'participants': participants,
      'status': status,
      'typingUsers': typingUsers,
      'topic': topic,
    };
  }

  factory RoomModel.fromMap(Map<String, dynamic> map) {
    return RoomModel(
      roomId: map['roomId'] ?? '',
      participants: List<String>.from(map['participants'] ?? []),
      status: map['status'] ?? 'waiting',
      typingUsers: List<String>.from(map['typingUsers'] ?? []),
      topic: map['topic'] ?? 'عام',
    );
  }
}