import 'dart:io';

import 'package:firebase_ai/firebase_ai.dart';

import '../config/ai_config.dart';

// lab11 제공: 녹음한 설명을 AI가 문장으로 정리한다.
// 지난 실습까지는 OpenAI 키를 직접 넣었지만, 이제는 Firebase AI Logic으로
// 바꿔 키 없이 동작한다(S01에서 배우는 호출 방식과 같다).
class AiSpeechService {
  Future<String> cleanSpeech(String audioPath) async {
    final model = FirebaseAI.googleAI().generativeModel(model: aiModelName);
    final bytes = await File(audioPath).readAsBytes();
    final response = await model.generateContent([
      Content.multi([
        TextPart(
          '한국어 날씨 현장 설명 음성을 한 문장 또는 짧은 문단으로 정리하세요. '
          '음, 어 같은 군더더기와 반복은 제거하고, '
          '아니, 다시 말해 등으로 고친 표현은 마지막 표현을 사용하세요. '
          '원래 뜻과 사실은 유지하고 새 날씨 정보를 만들지 마세요. '
          '교정된 한국어 문장만 출력하세요.',
        ),
        InlineDataPart('audio/wav', bytes),
      ]),
    ]);
    final answer = response.text?.trim() ?? '';
    if (answer.isEmpty) throw Exception('교정된 문장이 없습니다.');
    return answer;
  }
}
