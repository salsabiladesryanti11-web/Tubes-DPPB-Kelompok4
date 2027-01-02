import '../data/pesanan.dart';
import 'api_service.dart';

/// CRUD Pesanan Pelanggan: /api/pelanggan/orders
class PesananService {
  static const String _path = '/pelanggan/orders';

  /// Mengambil seluruh pesanan pelanggan.
  static Future<List<Pesanan>> ambilSemua() async {
    final hasil = await ApiService.get(_path);

    return [
      for (final json in hasil['data']['orders'])
        Pesanan.fromJson(Map<String, dynamic>.from(json)),
    ];
  }

  /// Mengambil detail pesanan berdasarkan ID.
  static Future<Pesanan> ambilDetail(int id) async {
    final hasil = await ApiService.get('$_path/$id');

    return Pesanan.fromJson(
      Map<String, dynamic>.from(hasil['data']['order']),
    );
  }

  /// Membuat pesanan baru.
  static Future<String> tambah(Map<String, dynamic> data) async {
    final hasil = await ApiService.post(_path, data);
    return hasil['message'];
  }

  /// Mengubah pesanan.
  static Future<String> ubah(
    int id,
    Map<String, dynamic> data,
  ) async {
    final hasil = await ApiService.put('$_path/$id', data);
    return hasil['message'];
  }

  /// Menghapus pesanan.
  static Future<String> hapus(int id) async {
    final hasil = await ApiService.delete('$_path/$id');
    return hasil['message'];
  }
}
