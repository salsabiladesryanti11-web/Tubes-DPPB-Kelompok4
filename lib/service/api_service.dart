import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Kesalahan dari API atau jaringan. [pesan] siap ditampilkan ke pengguna.
class ApiException implements Exception {
  final String pesan;
  final int? kode;

  /// Pesan validasi per kolom, contoh: {'email': 'Email sudah terdaftar.'}
  final Map<String, String> errorKolom;

  const ApiException(this.pesan, {this.kode, this.errorKolom = const {}});

  /// 401 = token tidak ada, salah, atau sudah dihapus.
  bool get sesiHabis => kode == 401;

  @override
  String toString() => pesan;
}

/// Dipakai bersama oleh semua fitur: mengirim request GET, POST, PUT, PATCH,
/// DELETE dan menambahkan header Authorization: Bearer token.
class ApiService {
  static const _storage = FlutterSecureStorage();
  static const _kunciToken = 'access_token';
  static const _batasWaktu = Duration(seconds: 20);

  /// Bisa diganti saat pengujian.
  static http.Client client = http.Client();

  static Future<String?> bacaToken() => _storage.read(key: _kunciToken);

  static Future<void> simpanToken(String token) =>
      _storage.write(key: _kunciToken, value: token);

  static Future<void> hapusToken() => _storage.delete(key: _kunciToken);

  static Future<Map<String, dynamic>> get(String path) => _kirim('GET', path);

  static Future<Map<String, dynamic>> post(
    String path, [
    Map<String, dynamic>? body,
  ]) => _kirim('POST', path, body);

  static Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body,
  ) => _kirim('PUT', path, body);

  static Future<Map<String, dynamic>> patch(
    String path,
    Map<String, dynamic> body,
  ) => _kirim('PATCH', path, body);

  static Future<Map<String, dynamic>> delete(String path) =>
      _kirim('DELETE', path);

  static Future<Map<String, dynamic>> _kirim(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final token = await bacaToken();
    final request = http.Request(method, Uri.parse('$baseUrl$path'));
    request.headers['Accept'] = 'application/json';
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_batasWaktu);
    } on TimeoutException {
      throw const ApiException('Server terlalu lama merespons. Coba lagi.');
    } catch (_) {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    }

    final Map<String, dynamic> hasil;
    try {
      hasil = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(
        'Respons server tidak dikenali (kode ${response.statusCode}).',
        kode: response.statusCode,
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return hasil;
    }

    throw ApiException(
      hasil['message']?.toString() ?? 'Terjadi kesalahan pada server.',
      kode: response.statusCode,
      errorKolom: _bacaErrorKolom(hasil['data']),
    );
  }

  /// Laravel mengirim {"errors": {"email": ["pesan 1", "pesan 2"]}}.
  static Map<String, String> _bacaErrorKolom(dynamic data) {
    if (data is! Map || data['errors'] is! Map) return const {};
    return (data['errors'] as Map).map(
      (kolom, pesan) => MapEntry(
        kolom.toString(),
        pesan is List ? pesan.first.toString() : pesan.toString(),
      ),
    );
  }
}