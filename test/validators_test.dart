import 'package:cite_2026_app/utils/helpers/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('email validator', () {
    expect(Validators.email('a@b.co'), isNull);
    expect(Validators.email('bad'), isNotNull);
  });

  test('password validator', () {
    expect(Validators.password('123456'), isNull);
    expect(Validators.password('123'), isNotNull);
  });
}
