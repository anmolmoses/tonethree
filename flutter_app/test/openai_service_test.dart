import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tonethree_flutter/src/services/openai_service.dart';

void main() {
  test(
    'builds a strict Natural Personal Viral schema without a length limit',
    () {
      final request = OpenAiService.buildRequest(
        model: 'gpt-5.6-sol',
        draft: 'A rough thought',
      );

      expect(request['model'], 'gpt-5.6-sol');
      final text = request['text'] as Map<String, dynamic>;
      final format = text['format'] as Map<String, dynamic>;
      final schema = format['schema'] as Map<String, dynamic>;
      final properties = schema['properties'] as Map<String, dynamic>;
      expect(properties.keys, containsAll(['natural', 'personal', 'viral']));
      expect(jsonEncode(schema), isNot(contains('maxLength')));
    },
  );

  test('extracts output text from a Responses API message', () {
    final value = OpenAiService.extractOutputText({
      'output': [
        {
          'type': 'message',
          'content': [
            {
              'type': 'output_text',
              'text': '{"natural":"a","personal":"b","viral":"c"}',
            },
          ],
        },
      ],
    });

    expect(value, contains('natural'));
  });
}
