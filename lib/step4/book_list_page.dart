// step4: 책 목록 탭에 검색 추가
// 배우는 것: FutureBuilder로 로딩 / 에러 / 결과 화면 나누기
import 'package:material_ui/material_ui.dart';

import 'book.dart';
import 'book_api.dart';
import 'widgets.dart';

class BookListPage extends StatefulWidget {
  const BookListPage({
    super.key,
    required this.isOnShelf,
    required this.onToggleShelf,
  });

  final bool Function(Book book) isOnShelf;
  final void Function(Book book) onToggleShelf;

  @override
  State<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends State<BookListPage> {
  final TextEditingController _searchController = TextEditingController();

  // 검색 결과를 기다리는 Future. null이면 아직 검색 전이라 추천 도서(더미)를 보여 준다.
  Future<List<Book>>? _searchFuture;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search() {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    // 짧은 검색어는 서버가 거절하므로 보내기 전에 알려 준다.
    if (query.length < minQueryLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('검색어는 세 글자 이상 입력해 주세요.')),
      );
      return;
    }

    // 중요: Future는 여기(버튼을 눌렀을 때)서 한 번만 만든다.
    // build 안에서 searchBooks()를 부르면 화면이 다시 그려질 때마다 API를 또 호출한다.
    // (AI가 자주 만드는 실수)
    setState(() {
      _searchFuture = searchBooks(query);
    });
  }

  void _clear() {
    _searchController.clear();
    setState(() {
      _searchFuture = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: '책 제목이나 저자 검색 (세 글자 이상)',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchFuture == null
                  ? null
                  : IconButton(
                      tooltip: '검색 지우기',
                      icon: const Icon(Icons.close),
                      onPressed: _clear,
                    ),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildBody() {
    final future = _searchFuture;
    if (future == null) {
      return _buildList(dummyBooks, header: '추천 도서');
    }

    return FutureBuilder<List<Book>>(
      future: future,
      builder: (context, snapshot) {
        // 1) 아직 응답이 오지 않았을 때
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        // 2) 인터넷이 끊겼거나 서버 오류
        if (snapshot.hasError) {
          return const _Message('검색 중 문제가 생겼어요.\n인터넷 연결을 확인하고 다시 검색해 보세요.');
        }
        // 3) 결과가 비었을 때
        final books = snapshot.data ?? [];
        if (books.isEmpty) {
          return const _Message('검색 결과가 없어요.\n띄어쓰기까지 제목과 같아야 찾을 수 있어요.\n(예: 어린 왕자 / 어린왕자) 영어 제목이나 저자 이름으로도 찾아보세요.');
        }
        // 4) 결과 목록
        return _buildList(books, header: '검색 결과 ${books.length}권');
      },
    );
  }

  Widget _buildList(List<Book> books, {required String header}) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: books.length + 1, // 맨 위 제목 한 줄
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(header, style: Theme.of(context).textTheme.titleSmall),
          );
        }

        final book = books[index - 1];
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

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(text, textAlign: TextAlign.center),
      ),
    );
  }
}
