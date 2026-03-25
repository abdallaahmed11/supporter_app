import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String messageId;
  final String senderId;
  final String senderName;
  final String text;
  final String type; // 'text', 'audio', أو 'system' (للأسئلة التلقائية)
  final String? audioBase64;
  final DateTime timestamp;
  final String? reaction; // 🟢 التعديل الجديد: تخزين الإيموجي بتاع الرياكت

  MessageModel({
    required this.messageId,
    required this.senderId,
    required this.senderName,
    this.text = '',
    required this.type,
    this.audioBase64,
    required this.timestamp,
    this.reaction, // 🟢
  });

  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'type': type,
      'audioBase64': audioBase64,
      'timestamp': timestamp,
      'reaction': reaction, // 🟢
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      messageId: map['messageId'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      text: map['text'] ?? '',
      type: map['type'] ?? 'text',
      audioBase64: map['audioBase64'],
      timestamp: map['timestamp'] != null ? (map['timestamp'] as Timestamp).toDate() : DateTime.now(),
      reaction: map['reaction'], // 🟢
    );
  }
}