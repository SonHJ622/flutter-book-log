// 코드 리뷰용: AI가 만든 "책 검색 기능" (step3에 검색을 추가한 버전)
// 실행은 잘 되지만 문제가 5개 숨어 있어요. 찾아보세요!
// 실행: flutter run -d chrome -t review/main.dart
// 정답: review/ANSWERS.md (수업 전에는 학생에게 보여 주지 않기)
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:book_log/step4/book.dart';
import 'package:book_log/step4/detail_page.dart';
import 'package:book_log/step4/widgets.dart';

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

/// Open Library API로 책을 검색합니다.
Future<List<Book>> searchBooks(String query) async {
  final uri = Uri.https('openlibrary.org', '/search.json', {'q': query, 'limit': '20'});
  final response = await http.get(uri);
  final data = jsonDecode(response.body) as Map<String, dynamic>;
  final docs = data['docs'] as List<dynamic>;
  return docs.map((doc) => Book.fromJson(doc as Map<String, dynamic>)).toList();
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tabIndex = 0;
  final List<ShelfItem> _shelf = [];

  bool _isOnShelf(Book book) => _shelf.any((item) => item.book.id == book.id);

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
    setState(() => item.isRead = !item.isRead);
  }

  // 상세 화면에서 돌아오면 메모를 저장합니다.
  Future<void> _openDetail(ShelfItem item) async {
    final newMemo = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => DetailPage(item: item)),
    );
    if (newMemo != null) {
      setState(() => item.memo = newMemo);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_tabIndex == 0 ? '책 목록' : '내 서재')),
      // 선택된 탭에 맞는 화면을 보여줍니다.
      body: _tabIndex == 0
          ? BookListPage(isOnShelf: _isOnShelf, onToggleShelf: _toggleShelf)
          : ShelfView(shelf: _shelf, onToggleRead: _toggleRead, onOpen: _openDetail),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: '책 목록'),
          NavigationDestination(icon: Icon(Icons.bookmarks_outlined), label: '내 서재'),
        ],
      ),
    );
  }
}

class BookListPage extends StatefulWidget {
  const BookListPage({super.key, required this.isOnShelf, required this.onToggleShelf});

  final bool Function(Book book) isOnShelf;
  final void Function(Book book) onToggleShelf;

  @override
  State<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends State<BookListPage> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: '책 제목이나 저자 검색',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) => setState(() => _query = value.trim()),
          ),
        ),
        Expanded(
          child: _query.isEmpty
              ? _buildList(dummyBooks)
              // 검색어가 있으면 API 결과를 보여줍니다.
              : FutureBuilder<List<Book>>(
                  future: searchBooks(_query),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return _buildList(snapshot.data!);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildList(List<Book> books) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        final saved = widget.isOnShelf(book);
        return BookCard(
          book: book,
          trailing: IconButton(
            tooltip: saved ? '서재에서 빼기' : '서재에 담기',
            icon: Icon(saved ? Icons.bookmark_added : Icons.bookmark_add_outlined),
            onPressed: () => widget.onToggleShelf(book),
          ),
        );
      },
    );
  }
}

class ShelfView extends StatelessWidget {
  const ShelfView({super.key, required this.shelf, required this.onToggleRead, required this.onOpen});

  final List<ShelfItem> shelf;
  final void Function(ShelfItem item) onToggleRead;
  final void Function(ShelfItem item) onOpen;

  @override
  Widget build(BuildContext context) {
    if (shelf.isEmpty) {
      return const Center(child: Text('아직 담은 책이 없어요.'));
    }
    return ListView.builder(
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
    );
  }
}
