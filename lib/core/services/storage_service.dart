import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String?> uploadAudio(String roomId, String filePath) async {
    try {
      // 1. تنظيف المسار عشان فلاتر يقدر يقرأه صح على الأندرويد
      String cleanPath = filePath.replaceFirst('file://', '');
      File file = File(cleanPath);

      // 2. التأكد إن الملف فعلاً اتعمل على الموبايل وحجمه مش صفر
      if (!await file.exists()) {
        print("خطأ: الملف الصوتي لم يتم حفظه على الجهاز.");
        return null;
      }

      int fileSize = await file.length();
      if (fileSize == 0) {
        print("خطأ: الملف الصوتي فارغ (يبدو أن التسجيل كان قصيراً جداً).");
        return null;
      }

      print("جاري رفع ملف بحجم: $fileSize بايت...");

      // 3. رفع الملف على Storage
      String fileName = '${DateTime.now().millisecondsSinceEpoch}.m4a';
      Reference ref = _storage.ref().child('rooms/$roomId/audio/$fileName');

      UploadTask uploadTask = ref.putFile(file);
      TaskSnapshot snapshot = await uploadTask;

      // 4. التأكد إن الرفع تم بنجاح قبل طلب الرابط
      if (snapshot.state == TaskState.success) {
        String downloadUrl = await snapshot.ref.getDownloadURL();
        print("تم الرفع بنجاح!");
        return downloadUrl;
      } else {
        print("فشلت عملية الرفع لأسباب غير معروفة.");
        return null;
      }

    } catch (e) {
      print("خطأ في رفع الملف الصوتي: $e");
      return null;
    }
  }
}