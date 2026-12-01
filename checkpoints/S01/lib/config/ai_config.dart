// lab11 제공: AI 모델 설정을 한곳에 모은다.
//
// 앱은 API 키를 따로 갖지 않는다. Firebase AI Logic이 firebase_config.dart의
// 프로젝트 정보로 Gemini를 불러 준다(교수 프로젝트에서 AI Logic을 켜 둠).
//
// 모델 이름은 바뀔 수 있다. 수업 직전에 Firebase 문서의 지원 모델 목록에서
// 확인하고 이 한 줄만 고친다.
// 2026-12 기준: 3.5 Flash-Lite가 빠르고(사진 판정 약 4초) 값도 싸다.
const aiModelName = 'gemini-3.5-flash-lite';

// 함수 호출(Function Calling)에서 AI와 주고받는 최대 횟수(무한 반복 방지)
const maxToolRounds = 3;
