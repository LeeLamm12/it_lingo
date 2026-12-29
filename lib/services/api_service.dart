import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/term.dart';

class ApiServiceException implements Exception {
  final String message;

  const ApiServiceException(this.message);

  @override
  String toString() => message;
}

/// Kiểm tra phản hồi trước khi đưa dữ liệu vào SQLite.
List<Term> decodeOnlineTerms(http.Response response) {
  if (response.statusCode != 200) {
    throw ApiServiceException(
      'Không tải được dữ liệu (HTTP ${response.statusCode}).',
    );
  }
  try {
    return decodeTerms(utf8.decode(response.bodyBytes));
  } on FormatException {
    throw const ApiServiceException('Dữ liệu thuật ngữ không hợp lệ.');
  }
}

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Term>> fetchTerms() async {
    final uri = Uri.https(
      'raw.githubusercontent.com',
      '/LeeLamm12/it_lingo/main/online/terms_online.json',
    );
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const ApiServiceException('Kết nối quá thời gian chờ.');
    } on Exception {
      throw const ApiServiceException('Không kết nối được mạng.');
    }
    return decodeOnlineTerms(response);
  }

  void close() => _client.close();
}
