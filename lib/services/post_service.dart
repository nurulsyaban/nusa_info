import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/post.dart';

/// Error dengan pesan yang ramah dibaca pengguna.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

class PostService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration _timeout = Duration(seconds: 10);

  // GET /posts
  Future<List<Post>> fetchPosts() async {
    // 1. Buat alamat
    final uri = Uri.parse('$_baseUrl/posts');

    // 2. Kirim request
    final response = await _send(() => http.get(uri));

    // 3. Cek status code
    _checkStatus(response, 200);

    // 4. Ubah JSON menjadi objek
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => Post.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // GET /posts/{id}/comments
  Future<List<Comment>> fetchComments(int postId) async {
    // 1. Buat alamat
    final uri = Uri.parse('$_baseUrl/posts/$postId/comments');

    // 2. Kirim request
    final response = await _send(() => http.get(uri));

    // 3. Cek status code
    _checkStatus(response, 200);

    // 4. Ubah JSON menjadi objek
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => Comment.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // POST /posts
  Future<Post> createPost({
    required String title,
    required String body,
    int userId = 1,
  }) async {
    // 1. Buat alamat
    final uri = Uri.parse('$_baseUrl/posts');
    final newPost = Post(id: 0, userId: userId, title: title, body: body);
    final payload = newPost.toJson()..remove('id'); // id dibuat oleh server

    // 2. Kirim request
    final response = await _send(
      () => http.post(
        uri,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(payload),
      ),
    );

    // 3. Cek status code (201 = Created)
    _checkStatus(response, 201);

    // 4. Ubah JSON menjadi objek
    return Post.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  // ---------- Helper ----------

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on SocketException {
      throw const ApiException(
          'Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on TimeoutException {
      throw const ApiException('Koneksi terlalu lama. Silakan coba lagi.');
    } on http.ClientException {
      throw const ApiException(
          'Gagal terhubung ke server. Periksa jaringan Anda.');
    }
  }

  void _checkStatus(http.Response response, int expected) {
    if (response.statusCode != expected) {
      throw ApiException(
          'Server mengembalikan status ${response.statusCode}.');
    }
  }
}
