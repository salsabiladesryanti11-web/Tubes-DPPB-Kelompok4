import '../data/pengguna.dart';
import 'api_service.dart';

/// CRUD 2: /api/admin/users
class PenggunaService {
  static const _path = '/admin/users';

  static Future<List<Pengguna>> ambilSemua() async {
    final hasil = await ApiService.get(_path);
    return [for (final json in hasil['data']['users']) Pengguna.fromJson(json)];
  }

  static Future<Pengguna> ambilDetail(int id) async {
    final hasil = await ApiService.get('$_path/$id');
    return Pengguna.fromJson(hasil['data']['user']);
  }

  /// Mengembalikan pesan dari server untuk ditampilkan di SnackBar.
  static Future<String> tambah(Map<String, dynamic> data) async {
    final hasil = await ApiService.post(_path, data);
    return hasil['message'];
  }

  static Future<String> ubah(int id, Map<String, dynamic> data) async {
    final hasil = await ApiService.put('$_path/$id', data);
    return hasil['message'];
  }

  static Future<String> hapus(int id) async {
    final hasil = await ApiService.delete('$_path/$id');
    return hasil['message'];
  }
}
