// step2: 모델 클래스 + 더미 데이터

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.year,
    this.coverId,
  });

  final String id; // Open Library 작품 ID (예: OL10263W)
  final String title;
  final String author;
  final int? year; // 모르는 경우가 있으니 null 허용
  final int? coverId; // 표지가 없는 책도 있다

  /// 표지 이미지 주소. size는 S, M, L 중 하나.
  String? coverUrl({String size = 'M'}) {
    if (coverId == null) return null;
    return 'https://covers.openlibrary.org/b/id/$coverId-$size.jpg';
  }
}

/// 내 서재에 담은 책 한 권의 기록.
/// Book은 "책 정보"라서 바뀌지 않고(final), ShelfItem은 "내 기록"이라서 바뀐다.
class ShelfItem {
  ShelfItem({required this.book});

  final Book book;
  bool isRead = false;
}

const dummyBooks = [
  Book(id: 'OL10263W', title: '어린 왕자', author: '앙투안 드 생텍쥐페리', year: 1943, coverId: 10708272),
  Book(id: 'OL30457295W', title: '데미안', author: '헤르만 헤세', year: 1919, coverId: 12569297),
  Book(id: 'OL1168083W', title: '1984', author: '조지 오웰', year: 1949, coverId: 9267242),
  Book(id: 'OL1168007W', title: '동물농장', author: '조지 오웰', year: 1945, coverId: 11261770),
  Book(id: 'OL796465W', title: '연금술사', author: '파울로 코엘료', year: 1988, coverId: 7414780),
  Book(id: 'OL468431W', title: '위대한 개츠비', author: 'F. 스콧 피츠제럴드', year: 1925, coverId: 10590366),
  Book(id: 'OL17075811W', title: '사피엔스', author: '유발 하라리', year: 2011, coverId: 8634250),
  Book(id: 'OL82563W', title: '해리 포터와 마법사의 돌', author: 'J.K. 롤링', year: 1997, coverId: 15155833),
  Book(id: 'OL17334243W', title: '채식주의자', author: '한강', year: 2007, coverId: 7412625),
  Book(id: 'OL17930368W', title: '아주 작은 습관의 힘', author: '제임스 클리어', year: 2018, coverId: 12539702),
  Book(id: 'OL63073W', title: '노인과 바다', author: '어니스트 헤밍웨이', year: 1952, coverId: 463307),
  Book(id: 'OL17762217W', title: '파친코', author: '이민진', year: 2017, coverId: 8044605),
];
