import 'package:examen_app/features/groups/domain/group_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('groupShortCode', () {
    expect(groupShortCode('4to B'), '4B');
    expect(groupShortCode('3.º B'), '3B');
    expect(groupShortCode('Matemática 5'), 'M5');
    expect(groupShortCode('Ciencias'), 'CI');
    expect(groupShortCode('5A'), '5A');
    expect(groupShortCode('  '), '?');
  });
}
