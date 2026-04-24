import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/material.dart';

class FirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<List<StudyMaterial>> getMaterials() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('materials').get();
      print("Número de documentos encontrados: ${snapshot.docs.length}");
      if (snapshot.docs.isNotEmpty) {
        print("Primeiro documento: ${snapshot.docs.first.data()}");
      }
      return snapshot.docs.map((doc) {
        return StudyMaterial.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print("Erro ao buscar materiais: $e");
      return [];
    }
  }
}