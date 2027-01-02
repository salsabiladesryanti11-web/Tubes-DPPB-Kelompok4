class Pengguna {
  final int id;
  final String namaLengkap;
  final String email;
  final String role;
  final String noTelepon;
  final String alamat;
  final String statusAkun;

  const Pengguna({
    required this.id,
    required this.namaLengkap,
    required this.email,
    required this.role,
    required this.noTelepon,
    required this.alamat,
    required this.statusAkun,
  });

  bool get aktif => statusAkun == 'Aktif';

  factory Pengguna.fromJson(Map<String, dynamic> json) {
    return Pengguna(
      id: json['id'],
      namaLengkap: json['nama_lengkap'],
      email: json['email'],
      role: json['role'],
      noTelepon: json['no_telepon'] ?? '',
      alamat: json['alamat'] ?? '',
      statusAkun: json['status_akun'],
    );
  }
}
