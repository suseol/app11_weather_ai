import 'dart:io';

import 'package:firebase_ai/firebase_ai.dart';

import '../config/ai_config.dart';
import '../models/ai_models.dart';
import '../models/weather_models.dart';

// lab11: AI(Gemini)와 이야기하는 코드를 모은다.
class WeatherAiService {
  // S01 Firebase AI Logic으로 Gemini 모델을 준비한다(키 없음, Firebase 설정 재사용).
  final _model = FirebaseAI.googleAI().generativeModel(model: aiModelName);

  // S01 조회한 날씨 숫자를 근거로 넣고, 두 문장 설명을 받는다.
  Future<String> briefWeather(Region region, WeatherInfo weather) async {
    final prompt = '''
아래 관측값만 근거로 ${region.name}의 지금 날씨를 두 문장으로 알려 줘.
숫자는 바꾸지 말고, 관측값에 없는 내용(예보, 미세먼지 등)은 말하지 마.
- 기온: ${weather.temperature}°C
- 습도: ${weather.humidity}%
- 풍속: ${weather.windSpeed}km/h
- 하늘: ${weather.condition}
- 기준 시각: ${weather.observedAt.hour}시 ${weather.observedAt.minute}분
''';
    final response = await _model.generateContent([Content.text(prompt)]);
    return response.text?.trim() ?? ''; // 답이 비면 빈 문자열
  }

  // S02 답의 모양(JSON 스키마)을 정해 둔 모델: 이 세 칸만 채워서 답한다.
  final _photoModel = FirebaseAI.googleAI().generativeModel(
    model: aiModelName,
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      responseSchema: Schema.object(properties: {
        'suitability': Schema.enumString(
          enumValues: ['suitable', 'unsuitable', 'uncertain'],
        ),
        'reason': Schema.string(description: '그렇게 판단한 이유 한 문장'),
        'caption': Schema.string(description: '사진에 보이는 장면 한 문장'),
      }),
    ),
  );

  // S02 사진과 질문을 함께 보내고, 정해진 모양의 JSON 판정을 받는다.
  Future<PhotoCheck> checkPhoto(File image) async {
    const prompt = '이 사진으로 바깥 날씨(하늘, 비, 눈, 거리 모습)를 알 수 있는지 판단해 줘. '
        '사진에 보이는 것만 말하고, 기온 같은 숫자는 짐작하지 마. 한국어로 답해.';
    final bytes = await image.readAsBytes();
    final response = await _photoModel.generateContent([
      Content.multi([TextPart(prompt), InlineDataPart('image/jpeg', bytes)]),
    ]);
    return PhotoCheck.fromJsonText(response.text); // 제공: JSON 글자 → PhotoCheck
  }
}
