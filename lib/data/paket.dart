class Paket {
  final int id;
  final String namaPaket;
  final String deskripsi;
  final int harga;
  final String satuan;
  final int estimasiHari;
  final String status;
  final int jumlahPesanan;

  const Paket({
    required this.id,
    required this.namaPaket,
    required this.deskripsi,
    required this.harga,
    required this.satuan,
    required this.estimasiHari,
    required this.status,
    required this.jumlahPesanan,
  });

  bool get aktif => status == 'Aktif';

  /// Nama file gambar, dipilih dari kata yang ada di nama paket.
  String get gambar {
    final nama = namaPaket.toLowerCase();
    for (final MapEntry(key: kata, value: file) in _gambarPaket.entries) {
      if (nama.contains(kata)) return file;
    }
    return 'mesin.png';
  }

  factory Paket.fromJson(Map<String, dynamic> json) {
    return Paket(
      id: json['id'],
      namaPaket: json['nama_paket'],
      deskripsi: json['deskripsi'] ?? '',
      harga: json['harga'],
      satuan: json['satuan'],
      estimasiHari: json['estimasi_hari'],
      status: json['status'],
      jumlahPesanan: json['jumlah_pesanan'] ?? 0,
    );
  }
}

/// Kata di nama paket dan gambarnya. Diperiksa dari atas ke bawah.
/// Jika tidak ada yang cocok, dipakai gambar mesin cuci.
const _gambarPaket = {
  'sepatu': 'sepatu.png',
  'kulit': 'kulit.png',
  'jaket': 'jaket.png',
  'boneka': 'boneka.png',
  'gorden': 'gorden.png',
  'karpet': 'karpet.png',
  'tas ': 'tas.png',
  'helm': 'helm.png',
  'topi': 'topi.png',
  'mukena': 'sajadah.png',
  'sajadah': 'sajadah.png',
  'handuk': 'handuk.png',
  'sprei': 'selimut.png',
  'bedcover': 'selimut.png',
  'selimut': 'selimut.png',
  'gaun': 'gaun.png',
  'jas ': 'jas.png',
  'bayi': 'bayi.png',
  'seragam': 'seragam.png',
  'olahraga': 'olahraga.png',
  'express': 'kilat.png',
  'kilat': 'kilat.png',
  'lipat': 'lipat.png',
  'setrika': 'setrika.png',
};
