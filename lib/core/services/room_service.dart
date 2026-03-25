import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

class RoomService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String> findOrCreateRoom(UserModel currentUser, String topic) async {
    DocumentSnapshot userDoc = await _db.collection('Users').doc(currentUser.uid).get();
    List<dynamic> blockedUsers = [];
    if (userDoc.exists && (userDoc.data() as Map<String, dynamic>).containsKey('blockedUsers')) {
      blockedUsers = (userDoc.data() as Map<String, dynamic>)['blockedUsers'] ?? [];
    }

    QuerySnapshot availableRooms = await _db.collection('Rooms')
        .where('status', isEqualTo: 'waiting')
        .where('topic', isEqualTo: topic)
        .limit(10)
        .get();

    String? validRoomId;

    for (var doc in availableRooms.docs) {
      List<dynamic> participants = doc['participants'];
      String existingUserId = participants.isNotEmpty ? participants.first : '';

      if (!blockedUsers.contains(existingUserId)) {
        validRoomId = doc.id;
        break;
      }
    }

    if (validRoomId != null) {
      await _db.collection('Rooms').doc(validRoomId).update({
        'participants': FieldValue.arrayUnion([currentUser.uid]),
        'status': 'active',
      });
      return validRoomId;
    } else {
      DocumentReference newRoom = await _db.collection('Rooms').add({
        'participants': [currentUser.uid],
        'status': 'waiting',
        'typingUsers': [],
        'topic': topic,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await newRoom.update({'roomId': newRoom.id});
      return newRoom.id;
    }
  }

  Future<void> blockUser(String currentUserId, String userToBlockId) async {
    await _db.collection('Users').doc(currentUserId).set({
      'blockedUsers': FieldValue.arrayUnion([userToBlockId])
    }, SetOptions(merge: true));
  }

  Stream<RoomModel> getRoomStream(String roomId) {
    return _db.collection('Rooms').doc(roomId).snapshots().map((snapshot) {
      if (snapshot.exists) return RoomModel.fromMap(snapshot.data() as Map<String, dynamic>);
      throw Exception('الروم غير موجودة');
    });
  }

  Future<void> sendMessage(String roomId, MessageModel message) async {
    await _db.collection('Rooms').doc(roomId).collection('Messages').doc(message.messageId).set(message.toMap());
  }

  // 🟢 الدالة الجديدة للتفاعل مع الرسائل (Reactions)
  Future<void> reactToMessage(String roomId, String messageId, String emoji) async {
    try {
      await _db.collection('Rooms').doc(roomId).collection('Messages').doc(messageId).update({
        'reaction': emoji
      });
    } catch (e) {
      print("خطأ في التفاعل: $e");
    }
  }

  Stream<List<MessageModel>> getMessagesStream(String roomId) {
    return _db.collection('Rooms').doc(roomId).collection('Messages').orderBy('timestamp', descending: true)
        .snapshots().map((snapshot) => snapshot.docs.map((doc) => MessageModel.fromMap(doc.data())).toList());
  }

  Future<void> setTypingStatus(String roomId, String uid, bool isTyping) async {
    final roomRef = _db.collection('Rooms').doc(roomId);
    if (isTyping) {
      await roomRef.update({'typingUsers': FieldValue.arrayUnion([uid])});
    } else {
      await roomRef.update({'typingUsers': FieldValue.arrayRemove([uid])});
    }
  }

  Future<void> leaveRoom(String roomId, String uid) async {
    await _db.collection('Rooms').doc(roomId).update({
      'participants': FieldValue.arrayRemove([uid]),
      'status': 'closed',
    });
  }
}