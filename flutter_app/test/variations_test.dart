import 'package:flutter_test/flutter_test.dart';
import 'package:tonethree_flutter/src/models/variations.dart';

void main() {
  test('parses all three variations', () {
    final result = Variations.fromJson({
      'natural': 'Natural copy',
      'personal': 'Personal copy',
      'viral': 'Viral copy',
    });

    expect(result.natural, 'Natural copy');
    expect(result.personal, 'Personal copy');
    expect(result.viral, 'Viral copy');
  });

  test('rejects missing variation', () {
    expect(
      () => Variations.fromJson({'natural': 'Only one'}),
      throwsFormatException,
    );
  });
}
