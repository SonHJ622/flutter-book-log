// step4: 상세 화면 (step3과 같음)
// 배우는 것: 생성자로 데이터 받기, TextField + TextEditingController, Navigator.pop으로 결과 돌려주기
import 'package:material_ui/material_ui.dart';

import 'book.dart';
import 'widgets.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.item});

  // 화면 이동할 때 생성자로 데이터를 넘겨받는다. (웹의 쿼리스트링 대신)
  final ShelfItem item;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  // 입력칸의 글자를 읽고 쓰는 리모컨. 처음 값은 기존 메모.
  late final TextEditingController _memoController =
      TextEditingController(text: widget.item.memo);

  @override
  void dispose() {
    _memoController.dispose(); // 화면이 사라질 때 정리 (메모리 누수 방지)
    super.dispose();
  }

  void _save() {
    // 이전 화면으로 돌아가면서 결과(메모)를 함께 돌려준다.
    Navigator.pop(context, _memoController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.item.book;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(child: BookCover(book: book, width: 160, height: 240, size: 'L')),
          const SizedBox(height: 24),
          Text(book.title, style: textTheme.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            book.year == null ? book.author : '${book.author} · ${book.year}년',
            style: textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Text('한 줄 메모', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _memoController,
            maxLength: 50,
            decoration: const InputDecoration(
              hintText: '이 책을 한 줄로 남겨 보세요',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _save(), // 키보드 Enter로도 저장
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('저장'),
          ),
        ],
      ),
    );
  }
}
