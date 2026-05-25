import 'package:flutter_test/flutter_test.dart';

int calculateBonus(int totalPurchases) {
  return (totalPurchases % 5 == 0 && totalPurchases > 0) ? 1 : 0;
}

void main() {
  test('Bónus a cada 5 compras', () {
    expect(calculateBonus(0), 0);
    expect(calculateBonus(1), 0);
    expect(calculateBonus(4), 0);
    expect(calculateBonus(5), 1);
    expect(calculateBonus(6), 0);
    expect(calculateBonus(10), 1);
    expect(calculateBonus(11), 0);
  });
}