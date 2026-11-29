# 2차 AI 라이브 시연용 (demo-start 브랜치)

step3 완성본(책 목록, 내 서재, 상세·메모)에서 시작해요. 여기에 AI로 책 검색(step4)을 추가해요.
정답인 step4 코드는 일부러 이 브랜치에 넣지 않았어요. AI가 정답 코드를 보고 따라 하지 못하게 하려는 거예요.

## 받기

둘 중 하나를 써요. 시연 중에 git으로 되돌리기를 보여 주려면 git으로 받는 쪽이 편해요.

```bash
git clone -b demo-start https://github.com/SonHJ622/flutter-book-log.git book-log-demo
```

ZIP으로 받았다면(`archive/refs/heads/demo-start.zip`) 폴더에서 한 번만 실행해요.

```bash
git init
git add .
git commit -m "시연 시작점: step3"
```

그다음 패키지를 받아요.

```bash
flutter pub get
```

## 시연 중에 쓰는 명령

```bash
flutter run -d chrome
flutter analyze
git add . && git commit -m "검색 기능 추가"
git restore . && git clean -fd
```

마지막 명령은 AI가 코드를 망쳤을 때 직전 커밋으로 되돌려요. 새로 생긴 파일까지 지워요.

## 규칙 파일

시연 첫 단계에서 `templates/AGENTS.md`를 폴더 맨 위로 복사해요.
Claude Code를 쓰면 `CLAUDE.md`에 `@AGENTS.md` 한 줄을 적어서 같이 만들어요.
채팅형 AI를 쓰면 같은 내용을 첫 메시지에 붙여 넣어요.
