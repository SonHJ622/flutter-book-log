// step2: 내 서재에 담기와 읽음 표시
// 배우는 것: StatefulWidget, setState, 상태 끌어올리기, 콜백 전달, NavigationBar(하단 탭)
// 실행: flutter run -d chrome -t lib/step2/main.dart
import 'package:material_ui/material_ui.dart';

import 'book.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '독서 기록',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const HomePage(),
    );
  }
}

/// 두 탭이 같은 "내 서재" 데이터를 쓰므로, 상태는 두 탭의 부모인 HomePage가 가진다.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tabIndex = 0; // 0: 책 목록, 1: 내 서재
  final List<ShelfItem> _shelf = [];

  bool _isOnShelf(Book book) {
    return _shelf.any((item) => item.book.id == book.id);
  }

  void _toggleShelf(Book book) {
    // JS처럼 DOM을 고치지 않는다. 데이터만 바꾸고 setState로 "다시 그려 줘"라고 알린다.
    setState(() {
      if (_isOnShelf(book)) {
        _shelf.removeWhere((item) => item.book.id == book.id);
      } else {
        _shelf.add(ShelfItem(book: book));
      }
    });
  }

  void _toggleRead(ShelfItem item) {
    setState(() {
      item.isRead = !item.isRead;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_tabIndex == 0 ? '책 목록' : '내 서재')),
      body: _tabIndex == 0
          ? BookListView(
              books: dummyBooks,
              isOnShelf: _isOnShelf,
              onToggleShelf: _toggleShelf,
            )
          : ShelfView(shelf: _shelf, onToggleRead: _toggleRead),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) {
          setState(() {
            _tabIndex = index;
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: '책 목록',
          ),
          NavigationDestination(
            // 담은 책 수를 배지로 보여 준다. 상태가 바뀌면 배지도 저절로 바뀐다.
            icon: Badge(
              isLabelVisible: _shelf.isNotEmpty,
              label: Text('${_shelf.length}'),
              child: const Icon(Icons.bookmarks_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: _shelf.isNotEmpty,
              label: Text('${_shelf.length}'),
              child: const Icon(Icons.bookmarks),
            ),
            label: '내 서재',
          ),
        ],
      ),
    );
  }
}

/// 책 목록 탭. 데이터를 직접 바꾸지 않고, 부모가 준 함수(콜백)를 부른다.
class BookListView extends StatelessWidget {
  const BookListView({
    super.key,
    required this.books,
    required this.isOnShelf,
    required this.onToggleShelf,
  });

  final List<Book> books;
  final bool Function(Book book) isOnShelf;
  final void Function(Book book) onToggleShelf;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        final saved = isOnShelf(book);
        return BookCard(
          book: book,
          trailing: IconButton(
            tooltip: saved ? '서재에서 빼기' : '서재에 담기',
            icon: Icon(saved ? Icons.bookmark_added : Icons.bookmark_add_outlined),
            onPressed: () => onToggleShelf(book),
          ),
        );
      },
    );
  }
}

/// 내 서재 탭
class ShelfView extends StatelessWidget {
  const ShelfView({super.key, required this.shelf, required this.onToggleRead});

  final List<ShelfItem> shelf;
  final void Function(ShelfItem item) onToggleRead;

  @override
  Widget build(BuildContext context) {
    if (shelf.isEmpty) {
      return const Center(child: Text('아직 담은 책이 없어요.\n책 목록에서 책갈피 버튼을 눌러 보세요.', textAlign: TextAlign.center));
    }

    final readCount = shelf.where((item) => item.isRead).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Text('${shelf.length}권 중 $readCount권 읽음'),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: shelf.length,
            itemBuilder: (context, index) {
              final item = shelf[index];
              return BookCard(
                book: item.book,
                trailing: IconButton(
                  tooltip: item.isRead ? '안 읽음으로 바꾸기' : '읽음으로 표시',
                  icon: Icon(item.isRead ? Icons.check_circle : Icons.radio_button_unchecked),
                  onPressed: () => onToggleRead(item),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// 책 카드 (step1에서 오른쪽 버튼 자리 trailing이 추가됨)
class BookCard extends StatelessWidget {
  const BookCard({super.key, required this.book, this.trailing});

  final Book book;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookCover(book: book),
            const SizedBox(width: 16),
            Expanded(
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
            // ?trailing = trailing이 null이 아닐 때만 목록에 넣는다 (Dart 3.8 null-aware element)
            ?trailing,
          ],
        ),
      ),
    );
  }
}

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
