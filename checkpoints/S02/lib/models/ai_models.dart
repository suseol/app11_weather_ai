import 'dart:convert';

import 'weather_models.dart';

// lab11 제공: AI가 사진을 보고 돌려준 판정 (S02)
class PhotoCheck {
  final String suitability; // suitable(적합), unsuitable(부적합), uncertain(애매함) 중 하나
  final String reason; // 그렇게 판단한 이유
  final String caption; // 사진에 보이는 장면 설명

  const PhotoCheck({
    required this.suitability,
    required this.reason,
    required this.caption,
  });

  bool get isSuitable => suitability == 'suitable';

  // 화면에 보여 줄 한국어 이름
  String get label => switch (suitability) {
        'suitable' => '날씨 사진으로 적합',
        'unsuitable' => '날씨를 알기 어려운 사진',
        _ => '판단하기 애매한 사진',
      };

  // AI가 돌려준 JSON 글자 → PhotoCheck. 모양이 약속과 다르면 예외를 던진다.
  // JSON 모양이 맞아도 내용까지 맞다는 보장은 없다(사람이 확인).
  factory PhotoCheck.fromJsonText(String? text) {
    if (text == null || text.trim().isEmpty) {
      throw const FormatException('AI 답이 비어 있어요.');
    }
    final data = jsonDecode(text) as Map<String, dynamic>;
    final suitability = data['suitability'];
    if (suitability is! String ||
        !['suitable', 'unsuitable', 'uncertain'].contains(suitability)) {
      throw FormatException('suitability 값이 약속과 달라요: $suitability');
    }
    return PhotoCheck(
      suitability: suitability,
      reason: data['reason'] as String? ?? '',
      caption: data['caption'] as String? ?? '',
    );
  }
}

// lab11 제공: 지역 ID('daejeon') → Region. 목록에 없으면 null
Region? findRegion(Object? id) {
  for (final region in regions) {
    if (region.id == id) return region;
  }
  return null;
}

// lab11 제공: 날씨 조회 결과 → AI에게 돌려줄 Map (함수 호출 결과, S03)
Map<String, Object?> weatherToMap(Region region, WeatherInfo weather) {
  return {
    'region': region.name,
    'temperatureC': weather.temperature,
    'humidityPercent': weather.humidity,
    'windSpeedKmh': weather.windSpeed,
    'condition': weather.condition,
    'observedAt': weather.observedAt.toIso8601String(),
    'source': 'Open-Meteo',
  };
}

// lab11 제공: 최근 사진 목록 → AI에게 돌려줄 Map (함수 호출 결과, S04)
// 사진 파일이 아니라 글로 된 정보만 보낸다. AI는 사진을 직접 보지 않는다.
Map<String, Object?> photosToMap(Region region, List<CloudPhoto> photos) {
  return {
    'region': region.name,
    'count': photos.length,
    'photos': [
      for (final photo in photos)
        {
          'capturedAt': photo.capturedAt.toIso8601String(),
          'userNote': photo.description, // 올린 사람이 말한 설명
          'aiCaption': photo.aiCaption, // 올릴 때 AI가 본 장면 (없으면 빈 글자)
          'likes': photo.likeCount,
        },
    ],
  };
}
