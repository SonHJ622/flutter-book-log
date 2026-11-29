// 공통 실습 앱의 기본 동작 테스트: flutter test
// (테스트 환경에서는 네트워크 이미지가 실패하므로 표지는 아이콘으로 대체되어 보인다)
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:book_log/step3/main.dart' as step3;

void main() {
  testWidgets('책을 서재에 담고 읽음 표시와 메모를 남길 수 있다', (tester) async {
    await tester.pumpWidget(const step3.MyApp());

    // 책 목록에 더미 데이터가 보인다
    expect(find.text('어린 왕자'), findsOneWidget);

    // 첫 번째 책을 서재에 담는다
    await tester.tap(find.byTooltip('서재에 담기').first);
    await tester.pump();

    // 내 서재 탭으로 이동
    await tester.tap(find.text('내 서재').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('1권 중 0권 읽음'), findsOneWidget);

    // 읽음 표시
    await tester.tap(find.byTooltip('읽음으로 표시'));
    await tester.pump();
    expect(find.textContaining('1권 중 1권 읽음'), findsOneWidget);

    // 상세 화면에서 메모 저장
    await tester.tap(find.text('어린 왕자'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '어른들은 숫자를 좋아한다');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect(find.text('“어른들은 숫자를 좋아한다”'), findsOneWidget);
  });
}
