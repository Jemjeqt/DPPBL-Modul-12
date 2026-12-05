import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../models/upload_file.dart';
import '../models/user.dart';

// ============================================================
// API SERVICE
// ============================================================
// Semua komunikasi dengan REST API SiPustaka ada di file ini.
//
// | Method | Endpoint             | Butuh token? |
// |--------|----------------------|--------------|
// | POST   | /auth/register       | Tidak        |
// | POST   | /auth/login          | Tidak        |
// | GET    | /auth/me             | Ya           |
// | POST   | /auth/logout         | Ya           |
// | GET    | /books               | Tidak        |
// | GET    | /books/{id}          | Tidak        |
// | POST   | /books               | Ya           |
// | PATCH  | /books/{id}          | Ya           |
// | DELETE | /books/{id}          | Ya           |
// | GET    | /books/{id}/cover    | Tidak        |
// | GET    | /loans               | Ya           |
// | POST   | /loans               | Ya           |
// | PATCH  | /loans/{id}          | Ya           |
// | DELETE | /loans/{id}          | Ya           |

/// Error yang dikirim ketika request ke API gagal.
class ApiException implements Exception {
  final String message;
  final int statusCode; // 0 artinya tidak bisa terhubung ke server

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

class ApiService {
  final http.Client client;

  ApiService({http.Client? client}) : client = client ?? http.Client();

  // ----------------------------------------------------------
  // 1. MENYIMPAN TOKEN
  // ----------------------------------------------------------
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  // ----------------------------------------------------------
  // 2. FUNGSI BANTUAN
  // ----------------------------------------------------------
  Uri _url(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<Map<String, String>> _headers({bool withToken = false}) async {
    final headers = {
      'Accept': 'application/json', // agar Laravel membalas dalam JSON
      'Content-Type': 'application/json',
    };
    if (withToken) {
      final token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Pesan bawaan jika Laravel tidak mengirim pesan error.
  String _defaultMessage(int statusCode) {
    switch (statusCode) {
      case 401:
        return 'Sesi login habis, silakan login ulang';
      case 403:
        return 'Anda tidak memiliki izin untuk aksi ini';
      case 404:
        return 'Data tidak ditemukan';
      case 409:
        return 'Data sudah ada';
      case 422:
        return 'Data yang dikirim tidak valid';
      default:
        return 'Terjadi kesalahan (kode $statusCode)';
    }
  }

  /// Mengirim request lalu memeriksa hasilnya.
  /// - Status 200-299  -> kembalikan data JSON
  /// - Status lainnya  -> lempar ApiException berisi pesan error
  Future<dynamic> _send(Future<http.Response> Function() request) async {
    http.Response response;
    try {
      response = await request().timeout(const Duration(seconds: 10));
    } catch (e) {
      throw ApiException(
        'Tidak bisa terhubung ke server.\n'
        'Pastikan Laravel berjalan di ${ApiConfig.baseUrl}',
        0,
      );
    }

    dynamic data;
    try {
      data = response.body.isEmpty ? null : jsonDecode(response.body);
    } catch (_) {
      data = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    String message = _defaultMessage(response.statusCode);
    if (data is Map && data['message'] == 'Unauthenticated.') {
      // 401 dari middleware auth:sanctum (token salah / sudah logout)
      message = _defaultMessage(401);
    } else if (data is Map && data['errors'] is Map) {
      // Error validasi 422, contoh: {"errors": {"judul": ["..."]}}
      final errors = data['errors'] as Map;
      message = errors.values.map((e) => (e as List).first).join('\n');
    } else if (data is Map && data['message'] != null) {
      // 401 login, 403, 404, 409, dan 422 dari abort(): ambil pesan Laravel
      message = data['message'].toString();
    }
    throw ApiException(message, response.statusCode);
  }

  // ----------------------------------------------------------
  // 3. AUTENTIKASI
  // ----------------------------------------------------------
  Future<void> register(String name, String email, String password) async {
    await _send(
      () async => client.post(
        _url('/auth/register'),
        headers: await _headers(),
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      ),
    );
  }

  Future<User> login(String email, String password) async {
    final data = await _send(
      () async => client.post(
        _url('/auth/login'),
        headers: await _headers(),
        body: jsonEncode({'email': email, 'password': password}),
      ),
    );

    await saveToken(data['access_token']);
    return User.fromJson(data['user']);
  }

  Future<User> getMe() async {
    final data = await _send(
      () async => client.get(
        _url('/auth/me'),
        headers: await _headers(withToken: true),
      ),
    );
    return User.fromJson(data);
  }

  Future<void> logout() async {
    try {
      await _send(
        () async => client.post(
          _url('/auth/logout'),
          headers: await _headers(withToken: true),
        ),
      );
    } finally {
      // Token di HP tetap dihapus walaupun request gagal
      await removeToken();
    }
  }

  // ----------------------------------------------------------
  // 4. CRUD BUKU
  // ----------------------------------------------------------
  Future<List<Book>> getBooks() async {
    final data = await _send(
      () async => client.get(_url('/books'), headers: await _headers()),
    );
    return (data as List).map((item) => Book.fromJson(item)).toList();
  }

  Future<Book> getBook(int id) async {
    final data = await _send(
      () async => client.get(_url('/books/$id'), headers: await _headers()),
    );
    return Book.fromJson(data);
  }

  /// Mengirim form + sampul (multipart/form-data).
  /// Dipakai untuk tambah dan ubah buku.
  Future<http.Response> _sendMultipart(
    String path,
    Map<String, String> fields,
    UploadFile? cover,
  ) async {
    final request = http.MultipartRequest('POST', _url(path));

    final headers = await _headers(withToken: true);
    headers.remove('Content-Type'); // diisi otomatis: multipart/form-data
    request.headers.addAll(headers);

    request.fields.addAll(fields);

    if (cover != null) {
      // 'cover' harus sama dengan nama field di Laravel: $request->file('cover')
      request.files.add(
        http.MultipartFile.fromBytes(
          'cover',
          cover.bytes,
          filename: cover.name,
        ),
      );
    }

    final streamed = await client.send(request);
    return http.Response.fromStream(streamed);
  }

  /// CREATE: POST /books (sampul boleh null)
  Future<Book> createBook(
    Map<String, String> fields, {
    UploadFile? cover,
  }) async {
    final data = await _send(() => _sendMultipart('/books', fields, cover));
    return Book.fromJson(data);
  }

  /// UPDATE: PATCH /books/{id}
  ///
  /// PHP tidak bisa membaca file dari request PATCH, jadi kita kirim
  /// POST dengan field `_method=PATCH` (method spoofing Laravel).
  Future<Book> updateBook(
    int id,
    Map<String, String> fields, {
    UploadFile? cover,
    bool removeCover = false,
  }) async {
    final data = await _send(
      () => _sendMultipart('/books/$id', {
        '_method': 'PATCH',
        ...fields,
        if (removeCover) 'remove_cover': '1',
      }, cover),
    );
    return Book.fromJson(data);
  }

  Future<void> deleteBook(int id) async {
    await _send(
      () async => client.delete(
        _url('/books/$id'),
        headers: await _headers(withToken: true),
      ),
    );
  }

  // ----------------------------------------------------------
  // 5. PEMINJAMAN
  // ----------------------------------------------------------
  Future<List<Loan>> getLoans() async {
    final data = await _send(
      () async =>
          client.get(_url('/loans'), headers: await _headers(withToken: true)),
    );
    return (data as List).map((item) => Loan.fromJson(item)).toList();
  }

  Future<Loan> createLoan(int bookId, String tanggalPinjam) async {
    final data = await _send(
      () async => client.post(
        _url('/loans'),
        headers: await _headers(withToken: true),
        body: jsonEncode({'book_id': bookId, 'tanggal_pinjam': tanggalPinjam}),
      ),
    );
    return Loan.fromJson(data);
  }

  Future<Loan> updateLoanStatus(int id, String status) async {
    final data = await _send(
      () async => client.patch(
        _url('/loans/$id'),
        headers: await _headers(withToken: true),
        body: jsonEncode({'status': status}),
      ),
    );
    return Loan.fromJson(data);
  }

  Future<void> deleteLoan(int id) async {
    await _send(
      () async => client.delete(
        _url('/loans/$id'),
        headers: await _headers(withToken: true),
      ),
    );
  }
}
