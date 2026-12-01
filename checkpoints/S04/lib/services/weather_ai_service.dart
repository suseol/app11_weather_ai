import 'dart:io';

import 'package:firebase_ai/firebase_ai.dart';

import '../config/ai_config.dart';
import '../models/ai_models.dart';
import '../models/weather_models.dart';
import 'cloud_photo_service.dart';
import 'weather_service.dart';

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

  // S03 AI에게 건네는 함수 설명서(선언). AI는 이 설명만 보고, 실행은 앱이 한다.
  final _weatherTool = FunctionDeclaration(
    'getCurrentWeather', // 함수 이름
    '지원하는 도시의 지금 날씨(기온, 습도, 풍속, 하늘)를 조회한다.', // 언제 쓰는 함수인지
    parameters: {
      'regionId': Schema.enumString( // 매개변수: 정해진 도시 ID 중 하나
        enumValues: [for (final region in regions) region.id],
        description: '도시 ID. 예: seoul(서울), daejeon(대전), busan(부산)',
      ),
    },
  );

  // S04(선택) 두 번째 함수: 이 도시에 최근 올라온 사진 정보
  final _photoTool = FunctionDeclaration(
    'getRecentPhotos',
    '이 앱 사용자들이 그 도시에서 최근 올린 날씨 사진의 정보(촬영 시각, 설명, 좋아요)를 조회한다.',
    parameters: {
      'regionId': Schema.enumString(
        enumValues: [for (final region in regions) region.id],
        description: '도시 ID',
      ),
    },
  );

  // S03 함수 선언을 도구(tools)로 받은 모델
  late final _toolModel = FirebaseAI.googleAI().generativeModel(
    model: aiModelName,
    tools: [Tool.functionDeclarations([_weatherTool, _photoTool])], // S04 도구 추가
    systemInstruction: Content.system(
      '너는 날씨 앱 도우미야. 날씨 숫자는 함수로 조회한 값만 써. '
      '함수로 알 수 없는 것(예보 등)을 물으면 숫자를 지어내지 말고, '
      '이 앱은 지금 날씨만 알려 줄 수 있다고 설명해. 한국어로 짧게 답해.',
    ),
  );

  // S03 질문을 보내고, AI가 요청한 함수를 앱이 실행해 결과를 돌려준다.
  Future<String> ask(String question, void Function(String) log) async {
    final chat = _toolModel.startChat(); // 질문 하나마다 새 대화
    var response = await chat.sendMessage(Content.text(question));
    // AI가 함수를 요청하는 동안 반복 (최대 maxToolRounds번)
    for (var round = 0;
        round < maxToolRounds && response.functionCalls.isNotEmpty;
        round++) {
      final results = <FunctionResponse>[];
      for (final call in response.functionCalls) {
        log('AI 요청: ${call.name}(${call.args})');
        final result = await _runTool(call); // 앱이 진짜 함수를 실행
        log('앱 실행 결과: $result');
        results.add(FunctionResponse(call.name, result, id: call.id));
      }
      response = await chat.sendMessage(Content.functionResponses(results));
    }
    return response.text ?? '(AI가 답을 만들지 못했어요)';
  }

  // S03 AI가 요청한 이름과 인자를 보고 앱의 실제 함수를 부른다.
  Future<Map<String, Object?>> _runTool(FunctionCall call) async {
    final region = findRegion(call.args['regionId']); // 제공: ID → Region
    if (region == null) return {'error': '지원하지 않는 도시예요.'};
    switch (call.name) {
      case 'getCurrentWeather':
        final weather = await WeatherService().fetch(region); // lab09 날씨 조회
        return weatherToMap(region, weather); // 제공: 결과 → Map
      case 'getRecentPhotos': // S04 사진 조회 실행
        final photos = await CloudPhotoService().recentPhotos(region.id, 3);
        return photosToMap(region, photos); // 제공: 사진 목록 → Map
      default:
        return {'error': '모르는 함수: ${call.name}'};
    }
  }
}
