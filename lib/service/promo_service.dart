import '../data/promo.dart';
import 'api_service.dart';

/// CRUD Promo: /api/owner/promos
class PromoService {
  static const _path = '/owner/promos';

  /// Mengambil seluruh data promo.
  static Future<List<Promo>> ambilSemua() async {
    final hasil = await ApiService.get(_path);

    return [
      for (final json in hasil['data']['promos'])
        Promo.fromJson(json),
    ];
  }

  /// Mengambil detail satu promo.
  static Future<Promo> ambilDetail(int id) async {
    final hasil = await ApiService.get('$_path/$id');
    return Promo.fromJson(hasil['data']['promo']);
  }

  /// Menambahkan promo baru.
  static Future<String> tambah(Map<String, dynamic> data) async {
    final hasil = await ApiService.post(_path, data);
    return hasil['message'];
  }

  /// Mengubah data promo.
  static Future<String> ubah(
    int id,
    Map<String, dynamic> data,
  ) async {
    final hasil = await ApiService.put('$_path/$id', data);
    return hasil['message'];
  }

  /// Menghapus promo.
  static Future<String> hapus(int id) async {
    final hasil = await ApiService.delete('$_path/$id');
    return hasil['message'];
  }

  /// Mengaktifkan atau menonaktifkan promo.
  static Future<String> ubahStatus(int id) async {
    final hasil = await ApiService.patch(
      '$_path/$id/status',
      {},
    );
    return hasil['message'];
  }
}
