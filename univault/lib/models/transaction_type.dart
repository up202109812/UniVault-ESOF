enum TransactionType {
  received,
  spent,
  initialBonus,
}

extension TransactionTypeExtension on TransactionType {
  String get displayName {
    switch (this) {
      case TransactionType.received:
        return 'Recebido';
      case TransactionType.spent:
        return 'Gasto';
      case TransactionType.initialBonus:
        return 'Bónus Inicial';
    }
  }
}
