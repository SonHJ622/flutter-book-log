# 프로젝트 규칙

AI 코딩 에이전트가 작업할 때마다 읽는 지침이에요.
프로젝트 맨 위 폴더에 `AGENTS.md`로 두면 GitHub Copilot(VS Code), Cursor, Codex가 읽어요.
Claude Code는 `CLAUDE.md`를 읽으니, 같은 폴더에 `CLAUDE.md`를 만들고 `@AGENTS.md` 한 줄만 적어요.

## 프로젝트

- Flutter로 만드는 독서 기록 앱이에요. 책 목록, 내 서재, 상세·메모 화면이 있어요.
- Flutter 3.50 stable, Dart 3.14를 써요. 실행은 Chrome(웹)을 기준으로 해요.
- 코드를 읽는 사람은 Flutter 입문자예요. 코드는 단순하게 쓰고, 주석은 한국어로 짧게 달아요.

## 꼭 지킬 것

- Material 위젯은 `package:material_ui/material_ui.dart`로 import해요. `package:flutter/material.dart`는 Flutter 3.47부터 deprecated예요.
- deprecated API는 쓰지 않아요. 예: `withOpacity` 대신 `withValues(alpha: ...)`, `WillPopScope` 대신 `PopScope`.
- 상태 관리는 `setState`만 써요. Provider, Riverpod, GetX 같은 패키지는 추가하지 않아요.
- 새 패키지는 추가하기 전에 먼저 물어봐요. 지금 허용된 패키지는 `http`예요.
- `TextEditingController` 같은 컨트롤러는 `dispose`에서 정리해요.
- `await` 다음에 `setState`나 `context`를 쓰기 전에는 `mounted`를 확인해요.

## 폴더 구조

- `lib/main.dart`: 앱 시작, `HomePage`(서재 상태 보관), 탭 화면
- `lib/book.dart`: `Book`, `ShelfItem` 모델과 더미 데이터
- `lib/widgets.dart`: `BookCard`, `BookCover` 같은 공통 위젯
- 새 화면은 `lib/<이름>_page.dart`, API 호출은 `lib/<이름>_api.dart`로 만들어요.

## 작업 방식

- 한 번에 기능 하나만 바꿔요. 요청과 관계없는 코드는 고치지 않아요.
- 작업이 끝나면 `flutter analyze`를 실행해서 경고를 0개로 만들어요.
- 바꾼 파일과 이유를 세 줄 안으로 요약해요.
