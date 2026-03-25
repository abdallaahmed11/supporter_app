import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. إنشاء أو حفظ مستخدم جديد
  Future<void> saveUser(UserModel user) async {
    await _db.collection('Users').doc(user.uid).set(user.toMap());
  }

  // 2. جلب بيانات مستخدم معين (عشان نعرضها في البروفايل)
  Future<UserModel?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('Users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print("خطأ في جلب بيانات المستخدم: $e");
      return null;
    }
  }

  // 3. تحديث إحصائيات المستخدم (الجلسات ونقاط التعاطف)
  // 3. تحديث إحصائيات المستخدم (الجلسات ونقاط التعاطف)
  Future<void> updateUserStats(String uid, int pointsToAdd) async {
    try {
      DocumentReference userRef = _db.collection('Users').doc(uid);

      // استخدمنا set مع merge بدل update عشان نتفادى إيرور not-found
      await userRef.set({
        'sessionsCompleted': FieldValue.increment(1),
        'empathyPoints': FieldValue.increment(pointsToAdd),
      }, SetOptions(merge: true)); // السطر ده هو السر

    } catch (e) {
      print("خطأ في تحديث الإحصائيات: $e");
    }
  }
}