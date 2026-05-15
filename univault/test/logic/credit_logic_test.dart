// Pure unit tests for credit-related business rules — no Firebase required.

import 'package:flutter_test/flutter_test.dart';

// Credit earn/spend rules (pure Dart)

// ── Replicated credit helpers (mirror Firestore transaction logic) ─────────────

int applyUnlock(int currentBalance, int cost) {
  if (currentBalance < cost) throw Exception('Saldo insuficiente');
  return currentBalance - cost;
}

int applyUploadReward(int currentBalance, int reward) {
  return currentBalance + reward;
}

int applyInitialBonus(int bonus) {
  return bonus;
}

bool canAfford(int balance, int cost) => balance >= cost;

void main() {
  group('applyUnlock (spend credits)', () {
    test('deducts cost from balance', () {
      expect(applyUnlock(10, 5), 5);
    });

    test('exact balance is permitted (zero result)', () {
      expect(applyUnlock(5, 5), 0);
    });

    test('throws when balance is insufficient', () {
      expect(() => applyUnlock(3, 5), throwsException);
    });

    test('zero cost deducts nothing', () {
      expect(applyUnlock(10, 0), 10);
    });
  });

  group('applyUploadReward (earn credits)', () {
    test('adds reward to balance', () {
      expect(applyUploadReward(5, 5), 10);
    });

    test('adds reward to zero balance', () {
      expect(applyUploadReward(0, 5), 5);
    });

    test('multiple uploads accumulate correctly', () {
      int balance = 5;
      for (int i = 0; i < 3; i++) {
        balance = applyUploadReward(balance, 5);
      }
      expect(balance, 20);
    });
  });

  group('canAfford', () {
    test('returns true when balance >= cost', () {
      expect(canAfford(10, 5), isTrue);
      expect(canAfford(5, 5), isTrue);
    });

    test('returns false when balance < cost', () {
      expect(canAfford(4, 5), isFalse);
      expect(canAfford(0, 5), isFalse);
    });
  });

  group('credit flow scenarios', () {
    test('new user receives 5 credits, uploads once, gets 10 total', () {
      int balance = applyInitialBonus(5);
      expect(balance, 5);
      balance = applyUploadReward(balance, 5);
      expect(balance, 10);
    });

    test('user uploads, then unlocks two materials, balance is correct', () {
      int balance = applyInitialBonus(5);
      balance = applyUploadReward(balance, 5); // 10
      balance = applyUnlock(balance, 5);        // 5
      balance = applyUnlock(balance, 5);        // 0
      expect(balance, 0);
    });

    test('user cannot unlock when balance is zero', () {
      expect(canAfford(0, 5), isFalse);
      expect(() => applyUnlock(0, 5), throwsException);
    });
  });
}