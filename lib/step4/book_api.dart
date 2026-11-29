// step4: Open Library 검색 API 호출
// 배우는 것: http 패키지, Future와 async/await (JS의 fetch + Promise와 거의 같다), JSON 파싱
// API 문서: https://openlibrary.org/dev/docs/api/search (API 키 필요 없음)
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'book.dart';

/// 검색어로 책을 찾는다.
/// JS로 쓰면: const res = await fetch(url); const json = await res.json();
Future<List<Book>> searchBooks(String query) async {
  final uri = Uri.https('openlibrary.org', '/search.json', {
    'q': query,
    'limit': '20',
    // 필요한 필드만 받으면 응답이 작고 빠르다
    'fields': 'key,title,author_name,first_publish_year,cover_i',
  });

  final response = await http.get(uri);

  if (response.statusCode != 200) {
    throw Exception('검색 요청 실패 (상태 코드 ${response.statusCode})');
  }

  // 한글이 깨지지 않도록 bytes를 UTF-8로 직접 읽는다.
  final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  final docs = json['docs'] as List<dynamic>;

  return docs.map((doc) => Book.fromJson(doc as Map<String, dynamic>)).toList();
}
