# 독서 기록 앱 (Flutter 특강 공통 실습)

책을 검색해 내 서재에 담고, 읽음 표시와 한 줄 메모를 남기는 앱이에요.
4단계(step1~4)로 나뉘어 있고, 단계마다 완성본이 `lib/stepN/` 폴더에 들어 있어요.
실습 중에 뒤처지면 해당 단계 폴더의 코드를 받아서 다시 따라오면 돼요.

## 코드 받기

git을 몰라도 돼요. 둘 중 편한 방법을 쓰세요.

- **ZIP으로 받기:** 이 페이지 위쪽의 초록색 **Code** 버튼 → **Download ZIP** → 압축을 풀고 VS Code에서 폴더 열기
- **git으로 받기:** `git clone https://github.com/SonHJ622/flutter-book-log.git`

받은 폴더에서 패키지를 한 번 받아요.

```bash
flutter pub get
```

## 단계별 실행

수업에서는 Chrome(웹)으로 실행해요. Android 에뮬레이터나 폰이 있으면 `-d chrome`을 빼고 실행해도 돼요.

| 단계 | 실행 명령 | 만드는 것 | 배우는 것 | 수업 |
| --- | --- | --- | --- | --- |
| step1 | `flutter run -d chrome -t lib/step1/main.dart` | 책 목록 화면 | 위젯 트리, `StatelessWidget`, `ListView.builder`, `Row`/`Column`/`Expanded` | 1차, 직접 작성 |
| step2 | `flutter run -d chrome -t lib/step2/main.dart` | 내 서재에 담기, 읽음 표시, 하단 탭 | `StatefulWidget`, `setState`, 상태 끌어올리기, 콜백, `NavigationBar` | 1차, 직접 작성 |
| step3 | `flutter run -d chrome -t lib/step3/main.dart` | 상세 화면과 한 줄 메모 | `Navigator.push`/`pop`, 화면 사이 데이터 전달, `TextField`, 파일 나누기 | 1차, 강사 시연 |
| step4 | `flutter run -d chrome -t lib/step4/main.dart` | 책 검색 | `http`, `Future`, `async`/`await`, `FutureBuilder`, JSON → 모델, `IndexedStack` | 2차, 강사 AI 라이브 |

그냥 `flutter run -d chrome`을 실행하면 최종본인 step4가 떠요.

## 파일 구조

```
lib/
  main.dart                 기본 실행 → step4
  step1/  book.dart         Book 모델 + 더미 데이터 12권 (학생에게 나눠 주는 파일)
          main.dart         책 목록 화면
  step2/  book.dart         + ShelfItem (내 서재 기록: 읽음 여부)
          main.dart         HomePage(상태 보관) + 책 목록 탭 + 내 서재 탭
  step3/  book.dart         + ShelfItem.memo
          widgets.dart      BookCard, BookCover (여러 화면에서 공통으로 사용)
          detail_page.dart  상세 화면, 메모 입력
          main.dart         HomePage, 탭 화면
  step4/  book.dart         + Book.fromJson
          book_api.dart     Open Library 검색 API 호출
          book_list_page.dart  검색창 + FutureBuilder
          widgets.dart, detail_page.dart  (step3과 같음)
          main.dart         HomePage (IndexedStack으로 탭 상태 유지)
test/widget_test.dart       담기 → 읽음 → 메모 흐름 테스트 (flutter test)
```

step끼리 비교해 보면 무엇이 바뀌었는지 바로 보여요. VS Code에서 두 파일을 선택하고 오른쪽 클릭 → "Compare Selected"를 누르면 돼요.

## 코드 리뷰 활동 (2차)

`review/main.dart`는 AI가 만든 것처럼 꾸민 코드예요. 실행은 잘 되지만 문제가 숨어 있어요. 수업 시간에 같이 찾아봐요.
일부러 넣은 문제가 있어서 `flutter analyze`를 실행하면 이 파일에서 1건이 나와요.

```bash
flutter run -d chrome -t review/main.dart
```

## AI 규칙 파일

`templates/AGENTS.md`는 AI 코딩 도구에게 주는 규칙 예시예요.
에디터형 AI(Copilot, Cursor 등)는 프로젝트 맨 위에 `AGENTS.md`로 두면 읽어요.
채팅형 AI(ChatGPT, Claude, Gemini 등)에는 같은 내용을 첫 메시지에 붙여 넣어요.

## 버전 메모

- Flutter 3.50.1(Dart 3.14)에서 `flutter analyze` 경고 0개, `flutter test` 통과, Chrome 동작을 확인했어요(2026-11-29).
- Flutter 3.47부터 `package:flutter/material.dart`가 deprecated되었어요. 이 코드는 새 방식인 `package:material_ui/material_ui.dart`를 써요.
- AI나 예전 강의 자료는 여전히 `flutter/material.dart`를 쓰는 경우가 많아요. `flutter analyze`로 이런 deprecated 코드를 잡아내는 좋은 예시예요.

## Open Library API 메모

- API 키가 필요 없어요. 검색: `https://openlibrary.org/search.json?q=검색어`
- 표지 이미지: `https://covers.openlibrary.org/b/id/{cover_i}-M.jpg` (S, M, L 크기)
- 두 주소 모두 CORS가 열려 있어서 Chrome(웹)에서도 바로 동작해요.
- 한글 검색 결과는 적어요. 예를 들어 "해리포터"는 7건이에요. 영어 제목이나 저자 이름으로 검색하면 결과가 훨씬 많아요.
- 더미 데이터의 표지 ID는 2026-11-29에 모두 열리는 것을 확인했어요.

## 2차 자유 실습: AI로 더해 볼 기능

| 난이도 | 과제 |
| --- | --- |
| ★ | 서재에서 빼기 전 확인 다이얼로그, 읽은 책만 보기 필터, 다크모드 |
| ★★ | `shared_preferences`로 앱을 껐다 켜도 서재와 메모 유지 |
| ★★★ | Provider나 Riverpod로 상태 관리 리팩터링, 또는 Firebase 연동 |

AI가 만든 코드는 실행하고, `flutter analyze` 경고를 확인하고, 위젯 트리를 설명할 수 있을 때만 받아들여요.
