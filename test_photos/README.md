# 사진 판정 시험용 사진

사진 등록 화면의 **AI 사진 판정**을 시험할 때 기기 갤러리에 넣어 쓰는 사진입니다. 앱 코드에서는 쓰지 않으므로 `pubspec.yaml`의 assets에도 넣지 않았습니다.

## 갤러리에 넣는 방법

- **에뮬레이터:** 이 폴더의 jpg 파일들을 에뮬레이터 창에 끌어다 놓습니다. Download 폴더에 저장되고, 앱에서 **갤러리**를 누르면 사진 선택 창에 나타납니다.
- **실제 폰:** 폰의 브라우저에서 GitHub의 이 폴더를 열고, 사진을 하나씩 눌러 다운로드합니다. 또는 USB로 연결해 PC에서 폰의 `Pictures` 폴더로 복사합니다.
- **명령으로 넣기(선택):** `adb push`로 넣은 뒤 미디어 검색을 알려 줍니다.

```bash
adb push weather_rain.jpg /sdcard/Pictures/
adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Pictures/weather_rain.jpg
```

사진 선택 창에서는 파일 이름이 보이지 않습니다. 아래 표의 설명을 보고 사진 모양으로 찾습니다.

## 사진과 판정 결과

모든 사진(rule_ 제외)에는 촬영 시각(EXIF)이 **2026-12-01 18:00 무렵**으로 들어 있습니다. 앱은 2160시간(약 3개월) 안에 찍은 사진만 받으므로, **2027-02-28 이후에는 모든 사진이 시각 규칙에 걸립니다.** 그때는 교수자가 촬영 시각을 바꿔 다시 올립니다.

결과는 2026-12-02 에뮬레이터에서 `gemini-3.5-flash-lite`로 판정한 것입니다. AI 판정은 실행할 때마다 문장이 달라지고, 경계 사례는 적합과 부적합이 바뀔 수도 있습니다.

| 파일 | 내용 | 판정 결과 |
|---|---|---|
| `weather_clear.jpg` | 맑은 하늘, 공원과 남산 | 적합 |
| `weather_cloudy.jpg` | 흐린 하늘, 강과 도시 | 적합 |
| `weather_rain.jpg` | 비 내리는 산책로 | 적합 |
| `weather_snow.jpg` | 눈 내리는 공원 | 적합 |
| `other_selfie_indoor.jpg` | 실내 작업실 셀카(날씨와 무관) | 부적합: 실내라 바깥 날씨를 알 수 없음 |
| `edge_raindrops_window_lake.jpg` | 빗방울 맺힌 창문 너머 호수와 흐린 하늘 | 적합: 창문 너머로 비와 흐린 날씨가 보임 |
| `edge_selfie_night_outdoor.jpg` | 밤 야외 셀카 | 부적합: 인물 위주, 하늘 상태를 알기 어려움 |
| `edge_bokeh_raindrops_night.jpg` | 흐릿한 밤 창문 빗방울(빛 번짐) | 부적합: 추상적인 빛 번짐만 보임 |
| `edge_frost_car_window.jpg` | 물방울, 성에 낀 유리 근접 사진 | 부적합: 하늘이나 거리가 보이지 않음 |
| `edge_weather_app_screen.jpg` | 날씨 앱 화면 캡처 | 부적합: 실제 풍경이 아니라 앱 화면 |
| `edge_weather_drawing.jpg` | 해, 구름, 비를 그린 그림 | 부적합: 실제 풍경이 아니라 그림 |
| `rule_no_exif.jpg` | 맑은 하늘(촬영 시각 없음) | AI 판정 전에 앱이 거절: "촬영 시각 정보가 없는 사진은 올릴 수 없어요." |
| `rule_too_old.jpg` | 비 오는 산책로(촬영 시각 2026-01-05) | AI 판정 전에 앱이 거절: "2160시간 안에 찍은 사진만 올릴 수 있어요." |

`edge_` 사진은 AI가 어디까지를 "날씨 사진"으로 보는지 확인하는 경계 사례입니다. 프롬프트의 판정 기준을 바꿔 보고 결과가 어떻게 달라지는지 비교해 보세요.

## 출처

- `weather_*`, `rule_*`: 이 앱의 배경 이미지(`assets/images/weather/`)에 촬영 시각만 넣은 것
- `edge_weather_app_screen.jpg`: 이 앱의 실행 화면(사용자 번호 줄은 흐리게 가림)
- `edge_weather_drawing.jpg`: 스크립트로 그린 그림
- 아래 사진은 Wikimedia Commons의 **CC0(퍼블릭 도메인 기증)** 사진을 1200px 이하로 줄이고 원본 EXIF를 지운 뒤 촬영 시각만 넣은 것입니다.

| 파일 | 원본 |
|---|---|
| `other_selfie_indoor.jpg` | [Lucia Schmieder.jpg](https://commons.wikimedia.org/wiki/File:Lucia_Schmieder.jpg) |
| `edge_selfie_night_outdoor.jpg` | [Selfie at Top Cebu.jpg](https://commons.wikimedia.org/wiki/File:Selfie_at_Top_Cebu.jpg) |
| `edge_bokeh_raindrops_night.jpg` | [Bokeh raindrops on a window 1.jpg](https://commons.wikimedia.org/wiki/File:Bokeh_raindrops_on_a_window_1.jpg) |
| `edge_raindrops_window_lake.jpg` | [Raindrops on the Window of a Gondola, With Sun Moon Lake in the Background.jpg](https://commons.wikimedia.org/wiki/File:Raindrops_on_the_Window_of_a_Gondola,_With_Sun_Moon_Lake_in_the_Background.jpg) |
| `edge_frost_car_window.jpg` | [Ice on rear window of minivan.JPG](https://commons.wikimedia.org/wiki/File:Ice_on_rear_window_of_minivan.JPG) |
