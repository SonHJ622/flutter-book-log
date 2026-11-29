// 여러 화면에서 함께 쓰는 위젯 (step3부터 파일을 나눴다)
import 'package:material_ui/material_ui.dart';

import 'book.dart';

/// 책 카드: [표지] [제목 / 저자 / 연도 / 메모] [trailing]
class BookCard extends StatelessWidget {
  const BookCard({
    super.key,
    required this.book,
    this.memo,
    this.trailing,
    this.onTap,
  });

  final Book book;
  final String? memo;
  final Widget? trailing;
  final VoidCallback? onTap; // 카드를 눌렀을 때 할 일 (없으면 눌러도 반응 없음)

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final memoText = memo;

    return Card(
      clipBehavior: Clip.antiAlias, // 눌렀을 때 물결 효과가 카드 모서리를 넘지 않게
      child: InkWell(
        onTap: onTap,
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
                    if (memoText != null && memoText.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        '“$memoText”',
                        style: textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                      ),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// 표지 이미지. 상세 화면에서는 크게 쓰도록 크기를 받는다.
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    this.width = 60,
    this.height = 90,
    this.size = 'M',
  });

  final Book book;
  final double width;
  final double height;
  final String size; // 이미지 해상도: S, M, L

  @override
  Widget build(BuildContext context) {
    final url = book.coverUrl(size: size);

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
