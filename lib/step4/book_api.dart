// step4: Open Library 검색 API 호출
// 배우는 것: http 패키지, Future와 async/await (JS의 fetch + Promise와 거의 같다), JSON 파싱
// API 문서: https://openlibrary.org/dev/docs/api/search (API 키 필요 없음)
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'book.dart';

/// Open Library는 세 글자보다 짧은 검색어를 거절한다(상태 코드 422).
const minQueryLength = 3;

/// 검색어로 책을 찾는다.
/// JS로 쓰면: const res = await fetch(url); const json = await res.json();
/// Open Library는 띄어쓰기로 나뉜 단어 단위로 찾는다. '어린왕'처럼 단어 일부로는 못 찾고,
/// '어린 왕자'와 '어린왕자'도 서로 다른 결과가 나온다.
Future<List<Book>> searchBooks(String query) async {
  final uri = Uri.https('openlibrary.org', '/search.json', {
    'q': query,
    'limit': '20',
    // 필요한 필드만 받으면 응답이 작고 빠르다.
    // editions.title: 검색어와 맞은 판(번역본)의 제목. 한국어 제목을 보여 줄 때 쓴다.
    'fields': 'key,title,author_name,first_publish_year,cover_i,editions,editions.title',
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
