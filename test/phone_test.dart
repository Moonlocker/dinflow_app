import 'package:dinflow_app/core/utils/phone.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('salva sempre com o código do país', () {
    expect(fullPhone('BR', '(19) 99783-8974'), '5519997838974');
    expect(fullPhone('BR', '+55 19 99783-8974'), '5519997838974');
    expect(fullPhone('BR', '5519997838974'), '5519997838974');
    expect(fullPhone('BR', '(55) 99783-8974'), '5555997838974');
    expect(fullPhone('PT', '912 345 678'), '351912345678');
    expect(fullPhone('BR', ''), '');
  });

  test('exibe sem o código do país e volta igual', () {
    for (final stored in ['5519997838974', '5555997838974', '551933334444']) {
      expect(fullPhone('BR', localPhone('BR', stored)), stored);
    }
    expect(localPhone('BR', '19997838974'), '19997838974');
    expect(localPhone('US', '15551234567'), '5551234567');
    expect(localPhone('BR', null), '');
  });

  test('recusa número incompleto', () {
    expect(isValidPhone('BR', '19997838974'), isTrue);
    expect(isValidPhone('BR', '997838974'), isFalse);
    expect(isValidPhone('BR', ''), isFalse);
  });
}
