import '../data/alamat.dart';
import 'api_service.dart';

/// CRUD Alamat Pelanggan: /api/pelanggan/addresses
class AlamatService {
  static const String _path = '/pelanggan/addresses';

  /// Mengambil seluruh alamat tersimpan.
  static Future<List<Alamat>> ambilSemua() async {
    final hasil = await ApiService.get(_path);

    return [
      for (final json in hasil['data']['addresses'])
        Alamat.fromJson(Map<String, dynamic>.from(json)),
    ];
  }

  /// Mengambil detail alamat.
  static Future<Alamat> ambilDetail(int id) async {
    final hasil = await ApiService.get('$_path/$id');

    return Alamat.fromJson(
      Map<String, dynamic>.from(hasil['data']['address']),
    );
  }

  /// Menambahkan alamat baru.
  static Future<String> tambah(Map<String, dynamic> data) async {
    final hasil = await ApiService.post(_path, data);
    return hasil['message'];
  }

  /// Mengubah alamat.
  static Future<String> ubah(
    int id,
    Map<String, dynamic> data,
  ) async {
    final hasil = await ApiService.put('$_path/$id', data);
    return hasil['message'];
  }

  /// Menghapus alamat.
  static Future<String> hapus(int id) async {
    final hasil = await ApiService.delete('$_path/$id');
    return hasil['message'];
  }
}
