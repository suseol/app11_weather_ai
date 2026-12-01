# App11 - 지금 날씨 보여줘 (AI 연결)

lab11 실습 starter입니다. 지난 실습(app10)에서 만든 "지금 날씨 보여줘"에 생성형 AI(Gemini)를 연결합니다.

- **AI 브리핑**: 조회한 날씨 숫자를 근거로 AI가 두 문장으로 설명
- **사진 판정**: AI가 사진을 보고 날씨 사진으로 적합한지 JSON으로 판정, 적합한 사진만 등록
- **AI에게 묻기**: "부산이랑 제주 중 어디가 더 따뜻해?"처럼 물으면 AI가 날씨 함수 호출을 요청하고, 앱이 실제로 조회해 답을 만든다(Function Calling)

AI는 Firebase AI Logic으로 부릅니다. **API 키를 따로 넣지 않습니다.** 지난 실습에서 쓰던 Firebase 설정 파일 하나로 동작합니다.

## 준비

1. 영문 경로에 내려받습니다. 예: `C:\dev\app11` (한글이 들어간 경로에서는 Android 빌드가 실패합니다)
2. 폴더에서 다음을 실행합니다. `--org kr.ac.koreatech`를 꼭 넣어야 Firebase에 연결됩니다.

```bash
flutter create --platforms=android --org kr.ac.koreatech --project-name show_me_weather .
flutter pub get
flutter run
```

3. `test/widget_test.dart`는 지워도 됩니다.
4. **지난 실습(app10)에서 쓰던 `lib/config/firebase_config.dart`를 이 프로젝트의 `lib/config/`에 복사**합니다. 없으면 LMS에서 다시 받습니다.
   - 이 파일은 `.gitignore`에 들어 있어 GitHub에 올라가지 않습니다. 직접 커밋하지 마세요.

## 폴더 구성

| 경로 | 내용 |
|---|---|
| `lib/config/ai_config.dart` | AI 모델 이름(한곳에서 관리), 함수 호출 최대 횟수 |
| `lib/models/ai_models.dart` | 사진 판정 결과(`PhotoCheck`), 함수 결과를 AI에게 돌려줄 Map 변환 |
| `lib/screens/ask_ai_page.dart` | AI에게 묻기 화면(질문, 예시, 함수 호출 기록) |
| `lib/screens/` | 홈 화면, 사진 등록 화면 |
| `lib/services/` | 날씨, 위치, 클라우드 사진, 음성 정리(이제 AI Logic 사용) |
| `checkpoints/` | 단계(S01~S04)를 마친 코드. 수업 중 놓쳤을 때 따라잡는다. **`S04/`가 최종 완성본**(폴더 안 README) |
| `firebase/` | 보안 규칙 원본(지난 실습과 같음) |
| `test_photos/` | 사진 판정 시험용 사진. 갤러리에 넣어 쓴다(앱 코드에서는 쓰지 않음) |

## 에뮬레이터 준비

- 위치 정확도 창이 나오면 **Turn on**
- Extended controls → Location에서 위치를 천안 부근으로
- 카메라가 바로 꺼지면 Device Manager → 편집 → Camera Back을 **VirtualScene**으로
- 갤러리 사진: 촬영 시각(EXIF)이 있는 JPEG를 에뮬레이터 창에 끌어다 놓기. 사진 판정 시험용 사진(날씨, 셀카, 경계 사례)은 `test_photos/`에 있다(폴더 안 README)

## 팀 프로젝트에서 AI Logic을 쓰려면

수업은 교수 프로젝트의 AI를 함께 씁니다. 내 Firebase 프로젝트에서 쓰려면 콘솔 → AI 서비스 → AI Logic → Gemini Developer API를 켭니다. 결제 계정이 없는 Spark 요금제면 무료 등급으로 쓸 수 있습니다(호출 횟수 제한 있음). 앱을 배포하기 전에는 App Check를 꼭 설정하세요.
