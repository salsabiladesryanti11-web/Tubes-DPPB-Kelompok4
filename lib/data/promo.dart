class Promo {
  final int id;
  final String kodePromo;
  final String namaPromo;
  final String tipe;
  final int nilai;
  final String tanggalMulai;
  final String tanggalBerakhir;
  final String status;
  final int jumlahPesanan;

  const Promo({
    required this.id,
    required this.kodePromo,
    required this.namaPromo,
    required this.tipe,
    required this.nilai,
    required this.tanggalMulai,
    required this.tanggalBerakhir,
    required this.status,
    required this.jumlahPesanan,
  });

  bool get aktif => status == 'Aktif';

  factory Promo.fromJson(Map<String, dynamic> json) {
    return Promo(
      id: json['id'],
      kodePromo: json['kode_promo'] ?? '',
      namaPromo: json['nama_promo'] ?? '',
      tipe: json['tipe'] ?? '',
      nilai: json['nilai'] ?? 0,
      tanggalMulai: json['tanggal_mulai'] ?? '',
      tanggalBerakhir: json['tanggal_berakhir'] ?? '',
      status: json['status'] ?? '',
      jumlahPesanan: json['jumlah_pesanan'] ?? 0,
    );
  }
}
