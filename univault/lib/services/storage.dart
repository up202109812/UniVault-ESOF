import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:file_picker/file_picker.dart';

class StorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  static Future<String> uploadMaterialFile({
    required PlatformFile platformFile,
    required String userId,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ref = _storage
        .ref()
        .child('materials')
        .child(userId)
        .child('${timestamp}_${platformFile.name}');

    UploadTask uploadTask;

    if (kIsWeb) {
      // On web, use bytes
      final bytes = platformFile.bytes!;
      uploadTask = ref.putData(bytes);
    } else {
      // On mobile/desktop, use file path
      final file = File(platformFile.path!);
      uploadTask = ref.putFile(file);
    }

    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }
}
