import 'package:flutter/foundation.dart' show debugPrint;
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
      debugPrint('Erro ao buscar materiais: $e');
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

  /// Fetch materials uploaded by a specific author (authorId = userId)
  static Future<List<StudyMaterial>> getMaterialsByAuthor(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('materials')
          .where('authorId', isEqualTo: userId)
          .get();
      return snapshot.docs.map((doc) => StudyMaterial.fromMap(doc.data())).toList();
    } catch (e) {
      debugPrint('Erro ao buscar materiais do autor: $e');
      return [];
    }
  }

  /// Finds an existing course by its code, or creates a new one.
  /// Returns the course document ID.
  static Future<String> findOrCreateCourse({
    required String name,
    required String code,
    required String degreeId,
    required int year,
    required int semester,
  }) async {
    try {
      // Try to find existing course with same code
      final query = await _firestore
          .collection('courses')
          .where('code', isEqualTo: code)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return query.docs.first.id;
      }

      // Create new course
      const newId = 'course_\${DateTime.now().millisecondsSinceEpoch}';
      final courseData = {
        'id': newId,
        'name': name,
        'code': code,
        'degreeId': degreeId,
        'year': year,
        'semester': semester,
      };
      await _firestore.collection('courses').doc(newId).set(courseData);
      return newId;
    } catch (e) {
      debugPrint('Erro em findOrCreateCourse: $e');
      rethrow;
    }
  }

  /// Get the current credit balance of a student.
  static Future<int> getStudentCredits(String userId) async {
    try {
      final doc = await _firestore.collection('students').doc(userId).get();
      if (doc.exists) {
        return (doc.data()?['creditBalance'] as int?) ?? 0;
      } else {
        // If student document doesn't exist, create one with default credits
        await _firestore.collection('students').doc(userId).set({
          'id': userId,
          'creditBalance': 5,
          'createdAt': FieldValue.serverTimestamp(),
        });
        return 5;
      }
    } catch (e) {
      debugPrint('Erro ao obter créditos: $e');
      return 0;
    }
  }

  /// Add credits to a student (e.g., after uploading a material).
  static Future<void> addCredits(String userId, int amount) async {
    if (amount == 0) return;
    try {
      final studentRef = _firestore.collection('students').doc(userId);
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(studentRef);
        final currentBalance = snapshot.exists
            ? (snapshot.data()?['creditBalance'] as int?) ?? 0
            : 5; // default if missing
        final newBalance = currentBalance + amount;
        transaction.set(studentRef, {
          'id': userId,
          'creditBalance': newBalance,
        }, SetOptions(merge: true));
      });
    } catch (e) {
      debugPrint('Erro ao adicionar créditos: $e');
      rethrow;
    }
  }

  /// Subtract credits when a user unlocks a material.
  static Future<void> spendCredits(String userId, int amount) async {
    if (amount <= 0) return;
    try {
      final studentRef = _firestore.collection('students').doc(userId);
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(studentRef);
        final currentBalance = snapshot.exists
            ? (snapshot.data()?['creditBalance'] as int?) ?? 0
            : 0;
        if (currentBalance < amount) {
          throw Exception('Saldo insuficiente');
        }
        transaction.update(studentRef, {'creditBalance': currentBalance - amount});
      });
    } catch (e) {
      debugPrint('Erro ao gastar créditos: $e');
      rethrow;
    }
  }

  /// Returns the list of materials that the user has unlocked (based on transactions of type SPENT)
  static Future<List<StudyMaterial>> getUnlockedMaterials(String userId) async {
    try {
      // 1. Fetch all transaction documents where studentId = userId and type = SPENT (2)
      final transactions = await _firestore
          .collection('transactions')
          .where('studentId', isEqualTo: userId)
          .where('type', isEqualTo: 2) // 2 = TransactionType.spent.index
          .get();

      if (transactions.docs.isEmpty) return [];

      // 2. Extract the material IDs from those transactions
      final materialIds = transactions.docs
          .map((doc) => doc['materialId'] as String)
          .toList();

      // 3. Fetch the corresponding materials from the 'materials' collection
      final materialsSnapshot = await _firestore
          .collection('materials')
          .where(FieldPath.documentId, whereIn: materialIds)
          .get();

      return materialsSnapshot.docs
          .map((doc) => StudyMaterial.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Erro ao buscar materiais desbloqueados: $e');
      return [];
    }
  }

  /// Records a transaction when a user unlocks a material (spends credits)
  static Future<void> recordUnlock({
    required String studentId,
    required String materialId,
    required int cost,
  }) async {
    try {
      // Get the material's author
      final materialDoc =
      await _firestore.collection('materials').doc(materialId).get();

      final authorId = materialDoc.data()?['authorId'];
      if (authorId == null) return;

      // Avoid buying our own material
      if (authorId == studentId) return;
      // Spend buyer's credits
      await spendCredits(studentId, cost);

      // Create transactions
      const transactionId =
          'tx_\${DateTime.now().millisecondsSinceEpoch}_\$studentId';

      await _firestore.collection('transactions').doc(transactionId).set({
        'id': transactionId,
        'studentId': studentId,
        'materialId': materialId,
        'type': 2,
        'amount': cost,
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Count how many purchases
      final purchases = await _firestore
          .collection('transactions')
          .where('materialId', isEqualTo: materialId)
          .where('type', isEqualTo: 2)
          .get();

      int total = purchases.docs.length;

      // Every 5 purchases → +1 bonus credit for the author
      if (total % 5 == 0) {
        await addCredits(authorId, 1);
      }
    } catch (e) {
      debugPrint('Erro ao registrar desbloqueio: $e');
      rethrow;
    }
  }

  static Future<Set<String>> getUnlockedMaterialIds(String userId) async {
    try {
      final transactions = await _firestore
          .collection('transactions')
          .where('studentId', isEqualTo: userId)
          .where('type', isEqualTo: 2) // SPENT
          .get();
      return transactions.docs.map((doc) => doc['materialId'] as String).toSet();
    } catch (e) {
      debugPrint('Erro ao buscar unlockedMaterialIds: $e');
      return <String>{};
    }
  }

  static Future<void> deleteMaterial(String id) async {
    await _firestore.collection('materials').doc(id).delete();
  }

  static Stream<List<StudyMaterial>> streamMaterialsByAuthor(String userId) {
    return _firestore
        .collection('materials')
        .where('authorId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => StudyMaterial.fromMap(doc.data()))
        .toList());
  }

  static Stream<List<StudyMaterial>> streamUnlockedMaterials(String userId) {
    return _firestore
        .collection('transactions')
        .where('studentId', isEqualTo: userId)
        .where('type', isEqualTo: 2)
        .snapshots()
        .asyncMap((transactions) async {
      final materialIds = transactions.docs.map((doc) => doc['materialId'] as String).toList();
      if (materialIds.isEmpty) return <StudyMaterial>[];
      final snapshot = await _firestore
          .collection('materials')
          .where(FieldPath.documentId, whereIn: materialIds)
          .get();
      return snapshot.docs.map((doc) => StudyMaterial.fromMap(doc.data())).toList();
    });
  }

  static Future<void> toggleLikeMaterial({
    required String materialId,
    required String userId,
    required bool isLiked,
  }) async {
    try {
      final materialRef = _firestore.collection('materials').doc(materialId);

      await materialRef.update({
        'likeCount': FieldValue.increment(isLiked ? -1 : 1),
        'likedBy': isLiked
            ? FieldValue.arrayRemove([userId])
            : FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      debugPrint('Erro ao atualizar like: $e');
      rethrow;
    }
  }
}
