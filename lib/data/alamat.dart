class Alamat {
  final int id;
  final String label;
  final String namaPenerima;
  final String noTelepon;
  final String alamat;

  const Alamat({
    required this.id,
    required this.label,
    required this.namaPenerima,
    required this.noTelepon,
    required this.alamat,
  });

  factory Alamat.fromJson(Map<String, dynamic> json) {
    return Alamat(
      id: json['id'],
      label: json['label'] ?? '',
      namaPenerima: json['nama_penerima'] ?? '',
      noTelepon: json['no_telepon'] ?? '',
      alamat: json['alamat'] ?? '',
    );
  }
}
