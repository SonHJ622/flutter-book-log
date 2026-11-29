// step4 검색창 테스트: flutter test
// 세 글자보다 짧은 검색어는 서버에 보내지 않고 안내만 띄운다.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:book_log/step4/main.dart' as step4;

void main() {
  testWidgets('두 글자로 검색하면 세 글자 이상 입력하라는 안내가 뜬다', (tester) async {
    await tester.pumpWidget(const step4.MyApp());

    await tester.enterText(find.byType(TextField), '어린');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(find.text('검색어는 세 글자 이상 입력해 주세요.'), findsOneWidget);
    // 검색을 시작하지 않았으니 추천 도서 목록이 그대로 보인다
    expect(find.text('추천 도서'), findsOneWidget);
  });
}
