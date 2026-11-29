// step1: 책 목록 화면
// 배우는 것: 위젯 트리, StatelessWidget, Scaffold, ListView.builder, Row/Column, Expanded
// 실행: flutter run -d chrome -t lib/step1/main.dart
import 'package:material_ui/material_ui.dart';

import 'book.dart';

void main() {
  runApp(const MyApp());
}

// 위젯 트리: MyApp → MaterialApp → Scaffold → AppBar / ListView → BookCard
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '독서 기록',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const BookListPage(),
    );
  }
}

class BookListPage extends StatelessWidget {
  const BookListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('책 목록')),
      // HTML의 <ul> + 반복문과 비슷하다. 화면에 보이는 것만 그려서 목록이 길어도 빠르다.
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: dummyBooks.length,
        itemBuilder: (context, index) {
          return BookCard(book: dummyBooks[index]);
        },
      ),
    );
  }
}

/// 책 한 권을 보여 주는 카드: [표지] [제목 / 저자 / 연도]
class BookCard extends StatelessWidget {
  const BookCard({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        // Row = CSS의 display: flex (가로 방향)
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookCover(book: book),
            const SizedBox(width: 16),
            // Expanded = flex: 1. 남은 가로 공간을 모두 차지한다.
            Expanded(
              // Column = flex-direction: column (세로 방향)
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title, style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(book.author, style: textTheme.bodyMedium),
                  if (book.year != null)
                    Text('${book.year}년', style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 표지 이미지. 표지가 없거나 불러오지 못하면 아이콘을 대신 보여 준다.
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    const width = 60.0;
    const height = 90.0;
    final url = book.coverUrl();

    final placeholder = Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Icon(Icons.menu_book),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: url == null
          ? placeholder
          : Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => placeholder,
            ),
    );
  }
}
