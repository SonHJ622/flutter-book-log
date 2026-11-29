// Book.fromJson이 검색 결과의 제목을 고르는 규칙 테스트: flutter test
import 'package:flutter_test/flutter_test.dart';

import 'package:book_log/step4/book.dart';

void main() {
  test('한국어판이 맞으면 그 판의 제목을 쓴다', () {
    final book = Book.fromJson({
      'key': '/works/OL10263W',
      'title': 'Le petit prince',
      'author_name': ['Antoine de Saint-Exupéry'],
      'editions': {
        'docs': [
          {'title': '어린 왕자'},
        ],
      },
    });
    expect(book.title, '어린 왕자');
    expect(book.id, 'OL10263W');
  });

  test('맞은 판이 한국어가 아니면 작품 제목을 쓴다', () {
    final book = Book.fromJson({
      'key': '/works/OL10263W',
      'title': 'Le petit prince',
      'editions': {
        'docs': [
          {'title': 'El Principito / The Little Prince'},
        ],
      },
    });
    expect(book.title, 'Le petit prince');
    expect(book.author, '저자 미상');
  });
}
