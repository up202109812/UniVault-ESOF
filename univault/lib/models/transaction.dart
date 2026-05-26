import 'transaction_type.dart';

class Transaction {
  final String id;
  final TransactionType type;
  final int amount;
  final String studentId;
  final String? materialId;
  final DateTime timestamp;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.studentId,
    this.materialId,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.index,
      'amount': amount,
      'studentId': studentId,
      'materialId': materialId,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      type: TransactionType.values[map['type']],
      amount: map['amount'],
      studentId: map['studentId'],
      materialId: map['materialId'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}
