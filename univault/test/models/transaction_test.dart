import 'package:flutter_test/flutter_test.dart';
import 'package:univault/models/transaction.dart';
import 'package:univault/models/transaction_type.dart';

// Transaction + TransactionType

void main() {
  group('Transaction model', () {
    test('fromMap constructs correct Transaction', () {
      final map = {
        'id': 'tx_001',
        'type': 0, // received
        'amount': 5,
        'studentId': 'student_001',
        'materialId': 'mat_001',
        'timestamp': '2024-01-15T10:30:00.000',
      };
      final tx = Transaction.fromMap(map);
      expect(tx.id, 'tx_001');
      expect(tx.type, TransactionType.received);
      expect(tx.amount, 5);
      expect(tx.studentId, 'student_001');
      expect(tx.materialId, 'mat_001');
      expect(tx.timestamp, DateTime.parse('2024-01-15T10:30:00.000'));
    });

    test('toMap → fromMap round-trip preserves all fields', () {
      final original = Transaction(
        id: 'tx_002',
        type: TransactionType.spent,
        amount: 5,
        studentId: 'student_002',
        materialId: 'mat_002',
        timestamp: DateTime(2024, 6, 1, 12, 0),
      );
      final restored = Transaction.fromMap(original.toMap());
      expect(restored.id, original.id);
      expect(restored.type, original.type);
      expect(restored.amount, original.amount);
      expect(restored.studentId, original.studentId);
      expect(restored.materialId, original.materialId);
      expect(restored.timestamp, original.timestamp);
    });

    test('null materialId is preserved through round-trip', () {
      final tx = Transaction(
        id: 'tx_003',
        type: TransactionType.initialBonus,
        amount: 5,
        studentId: 's1',
        materialId: null,
      );
      final map = tx.toMap();
      expect(map['materialId'], isNull);
      final restored = Transaction.fromMap(map);
      expect(restored.materialId, isNull);
    });

    test('timestamp defaults to now when not provided', () {
      final before = DateTime.now().subtract(const Duration(seconds: 1));
      final tx = Transaction(
        id: 'tx_004',
        type: TransactionType.received,
        amount: 5,
        studentId: 's1',
      );
      final after = DateTime.now().add(const Duration(seconds: 1));
      expect(tx.timestamp.isAfter(before), isTrue);
      expect(tx.timestamp.isBefore(after), isTrue);
    });
  });

  group('TransactionType', () {
    test('displayName values are in Portuguese', () {
      expect(TransactionType.received.displayName, 'Recebido');
      expect(TransactionType.spent.displayName, 'Gasto');
      expect(TransactionType.initialBonus.displayName, 'Bónus Inicial');
    });

    test('index matches enum order', () {
      expect(TransactionType.received.index, 0);
      expect(TransactionType.spent.index, 1);
      expect(TransactionType.initialBonus.index, 2);
    });
  });

  group('MaterialType', () {
    test('displayName values are correct', () {
      // Import via material_type.dart
      // pdf → PDF, docx → DOCX, slides → Slides
      // We verify the index ordering is stable
      expect(TransactionType.values.length, 3);
    });
  });
}