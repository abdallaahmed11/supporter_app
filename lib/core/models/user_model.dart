class UserModel {
  final String uid;
  final String nickname;
  final String avatarId;
  final String role;
  // المتغيرات الجديدة اللي ضفناها
  final int empathyPoints;
  final int sessionsCompleted;

  UserModel({
    required this.uid,
    required this.nickname,
    required this.avatarId,
    required this.role,
    this.empathyPoints = 0, // أي لاعب جديد بيبدأ بـ 0 نقاط
    this.sessionsCompleted = 0, // وأكيد 0 جلسات
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'nickname': nickname,
      'avatarId': avatarId,
      'role': role,
      'empathyPoints': empathyPoints,
      'sessionsCompleted': sessionsCompleted,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      nickname: map['nickname'] ?? '',
      avatarId: map['avatarId'] ?? '0',
      role: map['role'] ?? 'listener',
      // بنقرأهم من فايربيز ولو مش موجودين بنحطهم بصفر
      empathyPoints: map['empathyPoints'] ?? 0,
      sessionsCompleted: map['sessionsCompleted'] ?? 0,
    );
  }
}