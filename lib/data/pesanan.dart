class Pesanan {
  final Map<String, dynamic> data;

  const Pesanan({required this.data});

  factory Pesanan.fromJson(Map<String, dynamic> json) {
    return Pesanan(data: Map<String, dynamic>.from(json));
  }

  int get id => int.tryParse(data['id'].toString()) ?? 0;

  int get paketLaundryId =>
      int.tryParse(data['paket_laundry_id'].toString()) ?? 0;

  String get layanan => data['layanan']?.toString() ?? '';

  String get alamat => data['alamat']?.toString() ?? '';

  String get catatan => data['catatan']?.toString() ?? '';

  String get status => data['status']?.toString() ?? '';

  num? get estimasiQty => data['estimasi_qty'] is num
      ? data['estimasi_qty'] as num
      : num.tryParse(data['estimasi_qty']?.toString() ?? '');

  bool get bisaDiubah => data['bisa_diubah'] == true;
}