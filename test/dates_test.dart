import 'package:dinflow_app/core/utils/dates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parcelas somam o total e respeitam o fim do mês', () {
    final items = buildInstallments(100, 3, DateTime(2027, 1, 31));
    expect(items.map((i) => i.amount), [33.34, 33.33, 33.33]);
    expect(items.map((i) => i.date), [
      DateTime(2027, 1, 31),
      DateTime(2027, 2, 28),
      DateTime(2027, 3, 31),
    ]);
  });

  test('parcelas viram o ano', () {
    final items = buildInstallments(20, 2, DateTime(2026, 12, 15));
    expect(items.last.date, DateTime(2027, 1, 15));
  });

  test('vencimento no dia 31 fica dentro do mês curto', () {
    expect(dayInMonth(2027, 2, 31), DateTime(2027, 2, 28));
    expect(dayInMonth(2027, 4, 31), DateTime(2027, 4, 30));
    expect(dayInMonth(2027, 5, 10), DateTime(2027, 5, 10));
  });
}
