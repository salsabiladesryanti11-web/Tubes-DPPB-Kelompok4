import 'package:flutter/material.dart';

import '../config/tema.dart';
import '../pages/login_page.dart';
import '../service/api_service.dart';
import '../service/auth_service.dart';

/// SnackBar hasil aksi. Hijau jika berhasil, merah jika gagal.
void tampilkanPesan(BuildContext context, String pesan, {bool gagal = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: gagal ? Warna.bahaya : Warna.sukses,
      ),
    );
}

/// AlertDialog konfirmasi. Mengembalikan true jika pengguna menyetujui.
Future<bool> konfirmasi(
  BuildContext context, {
  required String judul,
  required String isi,
  required String tombolYa,
}) async {
  final setuju = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(judul),
      content: Text(isi),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Warna.bahaya),
          onPressed: () => Navigator.pop(context, true),
          child: Text(tombolYa),
        ),
      ],
    ),
  );
  return setuju ?? false;
}

/// Kembali ke halaman login dan menutup semua halaman sebelumnya.
void keHalamanLogin(BuildContext context) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const LoginPage()),
    (_) => false,
  );
}

/// Menampilkan kesalahan API. Jika token tidak berlaku lagi, kembali ke login.
Future<void> tanganiError(BuildContext context, ApiException error) async {
  if (error.sesiHabis) {
    await AuthService.hapusSesi();
    if (!context.mounted) return;
    keHalamanLogin(context);
  }
  tampilkanPesan(context, error.pesan, gagal: true);
}

/// Konfirmasi lalu logout. Dipakai di semua role.
Future<void> prosesLogout(BuildContext context) async {
  final setuju = await konfirmasi(
    context,
    judul: 'Keluar dari akun?',
    isi: 'Anda perlu login lagi untuk membuka aplikasi.',
    tombolYa: 'Keluar',
  );
  if (!setuju) return;
  await AuthService.logout();
  if (!context.mounted) return;
  keHalamanLogin(context);
  tampilkanPesan(context, 'Anda sudah keluar.');
}
