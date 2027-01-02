import '../data/paket.dart';
import 'api_service.dart';

/// CRUD 1: /api/admin/packages
class PaketService {
  static const _path = '/admin/packages';

  static Future<List<Paket>> ambilSemua() async {
    final hasil = await ApiService.get(_path);
    return [for (final json in hasil['data']['packages']) Paket.fromJson(json)];
  }

  static Future<Paket> ambilDetail(int id) async {
    final hasil = await ApiService.get('$_path/$id');
    return Paket.fromJson(hasil['data']['package']);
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
