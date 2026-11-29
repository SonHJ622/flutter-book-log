// step3: 상세 화면과 한 줄 메모 (강사 시연, 1차)
// 배우는 것: Navigator.push / pop, 화면 사이 데이터 주고받기, async/await, 파일 나누기
// 실행: flutter run -d chrome -t lib/step3/main.dart
import 'package:material_ui/material_ui.dart';

import 'book.dart';
import 'detail_page.dart';
import 'widgets.dart';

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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tabIndex = 0;
  final List<ShelfItem> _shelf = [];

  bool _isOnShelf(Book book) {
    return _shelf.any((item) => item.book.id == book.id);
  }

  void _toggleShelf(Book book) {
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

  /// 상세 화면을 열고, 돌아올 때 받은 메모를 저장한다.
  Future<void> _openDetail(ShelfItem item) async {
    // push는 "새 화면을 위에 쌓기". 그 화면이 pop될 때까지 await로 기다린다.
    final newMemo = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => DetailPage(item: item)),
    );

    // 저장 없이 뒤로 가기를 누르면 null이 온다.
    if (newMemo == null || !mounted) return;

    setState(() {
      item.memo = newMemo;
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
          : ShelfView(
              shelf: _shelf,
              onToggleRead: _toggleRead,
              onOpen: _openDetail,
            ),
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

class ShelfView extends StatelessWidget {
  const ShelfView({
    super.key,
    required this.shelf,
    required this.onToggleRead,
    required this.onOpen,
  });

  final List<ShelfItem> shelf;
  final void Function(ShelfItem item) onToggleRead;
  final void Function(ShelfItem item) onOpen;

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
          child: Text('${shelf.length}권 중 $readCount권 읽음 · 책을 누르면 메모를 남길 수 있어요'),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: shelf.length,
            itemBuilder: (context, index) {
              final item = shelf[index];
              return BookCard(
                book: item.book,
                memo: item.memo,
                onTap: () => onOpen(item),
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
