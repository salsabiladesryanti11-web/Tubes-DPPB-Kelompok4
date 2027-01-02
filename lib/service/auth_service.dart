import '../data/pengguna.dart';
import 'api_service.dart';

class AuthService {
  /// Akun yang sedang login.
  static Pengguna? pengguna;

  /// POST /login, lalu token disimpan di perangkat.
  static Future<Pengguna> login(String email, String password) async {
    final hasil = await ApiService.post('/login', {
      'email': email,
      'password': password,
    });
    await ApiService.simpanToken(hasil['data']['token']);
    return pengguna = Pengguna.fromJson(hasil['data']['user']);
  }

  /// POST /register. Mengembalikan pesan dari server.
  /// Role yang diizinkan API hanya Pelanggan dan Kurir.
  static Future<String> daftar(Map<String, dynamic> data) async {
    final hasil = await ApiService.post('/register', data);
    return hasil['message'];
  }

  /// Dipanggil saat aplikasi dibuka. Mengembalikan null jika belum login.
  static Future<Pengguna?> cekLogin() async {
    if (await ApiService.bacaToken() == null) return null;
    try {
      final hasil = await ApiService.get('/me');
      return pengguna = Pengguna.fromJson(hasil['data']['user']);
    } on ApiException catch (e) {
      // 401 = token sudah tidak berlaku, 403 = akun dinonaktifkan.
      if (e.kode == 401 || e.kode == 403) {
        await hapusSesi();
        return null;
      }
      rethrow;
    }
  }

  /// POST /logout. Token di perangkat tetap dihapus walaupun server gagal dihubungi.
  static Future<void> logout() async {
    try {
      await ApiService.post('/logout');
    } on ApiException {
      // Diabaikan: pengguna tetap harus bisa keluar.
    } finally {
      await hapusSesi();
    }
  }

  static Future<void> hapusSesi() async {
    pengguna = null;
    await ApiService.hapusToken();
  }
}
