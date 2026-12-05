import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../models/upload_file.dart';
import '../models/user.dart';

// ============================================================
// API SERVICE
// ============================================================
// Semua komunikasi dengan REST API Peukan Rumoh ada di file ini.
//
// | Method | Endpoint                | Butuh token? |
// |--------|-------------------------|--------------|
// | POST   | /auth/register          | Tidak        |
// | POST   | /auth/login             | Tidak        |
// | GET    | /auth/me                | Ya           |
// | POST   | /auth/logout            | Ya           |
// | GET    | /products               | Tidak        |
// | GET    | /products/{id}          | Tidak        |
// | POST   | /products               | Ya           |
// | POST   | /products/{id} + PATCH  | Ya           |
// | DELETE | /products/{id}          | Ya           |
// | GET    | /products/{id}/image    | Tidak        |
// | GET    | /reviews                | Tidak        |
// | POST   | /reviews                | Ya           |
// | PATCH  | /reviews/{id}           | Ya           |
// | DELETE | /reviews/{id}           | Ya           |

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
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (withToken) {
      final token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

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
      message = _defaultMessage(401);
    } else if (data is Map && data['errors'] is Map) {
      // Error validasi 422: {"errors": {"price": ["..."]}}
      final errors = data['errors'] as Map;
      message = errors.values.map((e) => (e as List).first).join('\n');
    } else if (data is Map && data['message'] != null) {
      // 401 login, 403, 404, dan 409: ambil pesan dari Laravel
      message = data['message'].toString();
    }
    throw ApiException(message, response.statusCode);
  }

  // ----------------------------------------------------------
  // 3. AUTENTIKASI
  // ----------------------------------------------------------
  Future<void> register(
    String name,
    String email,
    String password,
    String role,
  ) async {
    await _send(
      () async => client.post(
        _url('/auth/register'),
        headers: await _headers(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': password,
          'role': role,
        }),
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
    return User.fromJson(data['user']);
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
  // 4. CRUD PRODUK
  // ----------------------------------------------------------
  Future<List<Product>> getProducts({String search = ''}) async {
    final query = {'per_page': '50', if (search.isNotEmpty) 'search': search};
    final data = await _send(
      () async => client.get(
        _url('/products').replace(queryParameters: query),
        headers: await _headers(),
      ),
    );
    return (data['data']['data'] as List)
        .map((item) => Product.fromJson(item))
        .toList();
  }

  Future<Product> getProduct(int id) async {
    final data = await _send(
      () async => client.get(_url('/products/$id'), headers: await _headers()),
    );
    return Product.fromJson(data['data']);
  }

  /// Mengirim form + gambar (multipart/form-data) untuk tambah dan ubah.
  Future<http.Response> _sendMultipart(
    String path,
    Map<String, String> fields,
    UploadFile? image,
  ) async {
    final request = http.MultipartRequest('POST', _url(path));

    final headers = await _headers(withToken: true);
    headers.remove('Content-Type'); // diisi otomatis: multipart/form-data
    request.headers.addAll(headers);

    request.fields.addAll(fields);

    if (image != null) {
      // 'image' harus sama dengan $request->file('image') di Laravel
      request.files.add(
        http.MultipartFile.fromBytes('image', image.bytes, filename: image.name),
      );
    }

    final streamed = await client.send(request);
    return http.Response.fromStream(streamed);
  }

  /// CREATE: POST /products (gambar boleh null)
  Future<Product> createProduct(
    Map<String, String> fields, {
    UploadFile? image,
  }) async {
    final data = await _send(() => _sendMultipart('/products', fields, image));
    return Product.fromJson(data['data']);
  }

  /// UPDATE: PATCH /products/{id}
  ///
  /// PHP tidak membaca file dari request PATCH, jadi dikirim sebagai
  /// POST dengan field `_method=PATCH` (method spoofing Laravel).
  Future<Product> updateProduct(
    int id,
    Map<String, String> fields, {
    UploadFile? image,
    bool removeImage = false,
  }) async {
    final data = await _send(
      () => _sendMultipart('/products/$id', {
        '_method': 'PATCH',
        ...fields,
        if (removeImage) 'remove_image': '1',
      }, image),
    );
    return Product.fromJson(data['data']);
  }

  Future<void> deleteProduct(int id) async {
    await _send(
      () async => client.delete(
        _url('/products/$id'),
        headers: await _headers(withToken: true),
      ),
    );
  }

  // ----------------------------------------------------------
  // 5. ULASAN
  // ----------------------------------------------------------
  Future<List<Review>> getReviews() async {
    final data = await _send(
      () async => client.get(_url('/reviews'), headers: await _headers()),
    );
    return (data['data']['data'] as List)
        .map((item) => Review.fromJson(item))
        .toList();
  }

  Future<Review> createReview(int productId, int rating, String comment) async {
    final data = await _send(
      () async => client.post(
        _url('/reviews'),
        headers: await _headers(withToken: true),
        body: jsonEncode({
          'product_id': productId,
          'rating': rating,
          'comment': comment,
        }),
      ),
    );
    return Review.fromJson(data['data']);
  }

  Future<Review> updateReview(int id, int rating, String comment) async {
    final data = await _send(
      () async => client.patch(
        _url('/reviews/$id'),
        headers: await _headers(withToken: true),
        body: jsonEncode({'rating': rating, 'comment': comment}),
      ),
    );
    return Review.fromJson(data['data']);
  }

  Future<void> deleteReview(int id) async {
    await _send(
      () async => client.delete(
        _url('/reviews/$id'),
        headers: await _headers(withToken: true),
      ),
    );
  }
}
