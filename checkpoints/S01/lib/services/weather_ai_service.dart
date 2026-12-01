import 'package:firebase_ai/firebase_ai.dart';

import '../config/ai_config.dart';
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
}
