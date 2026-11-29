// step4: 책 검색 (강사 AI 라이브, 2차) - 최종 완성본
// 배우는 것: http, Future, FutureBuilder, JSON → 모델 클래스, IndexedStack
// 실행: flutter run -d chrome -t lib/step4/main.dart  (또는 그냥 flutter run -d chrome)
import 'package:material_ui/material_ui.dart';

import 'book.dart';
import 'book_list_page.dart';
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

  Future<void> _openDetail(ShelfItem item) async {
    final newMemo = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => DetailPage(item: item)),
    );
    if (newMemo == null || !mounted) return;
    setState(() {
      item.memo = newMemo;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_tabIndex == 0 ? '책 목록' : '내 서재')),
      // step3까지는 삼항 연산자로 탭을 바꿨다. 그러면 탭을 옮길 때 책 목록 화면이 사라져서
      // 검색어와 검색 결과도 함께 사라진다. IndexedStack은 두 화면을 모두 살려 두고 하나만 보여 준다.
      body: IndexedStack(
        index: _tabIndex,
        children: [
          BookListPage(isOnShelf: _isOnShelf, onToggleShelf: _toggleShelf),
          ShelfView(shelf: _shelf, onToggleRead: _toggleRead, onOpen: _openDetail),
        ],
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
