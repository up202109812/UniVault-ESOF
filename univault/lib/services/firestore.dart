import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/study_material.dart';

class FirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Fetch all materials from Firestore (visible to all users).
  static Future<List<StudyMaterial>> getMaterials() async {
    try {
      final snapshot = await _firestore.collection('materials').get();
      return snapshot.docs.map((doc) {
        return StudyMaterial.fromMap(doc.data());
      }).toList();
    } catch (e) {
      print('Erro ao buscar materiais: $e');
      return [];
    }
  }

  /// Save a new material record to Firestore so all users can see it.
  static Future<void> saveMaterial(StudyMaterial material) async {
    await _firestore
        .collection('materials')
        .doc(material.id)
        .set(material.toMap());
  }
}