import 'package:flutter/material.dart';

import '../data/pengguna.dart';
import '../service/api_service.dart';
import '../service/auth_service.dart';
import '../widgets/umpan_balik.dart';
import '../widgets/widget_umum.dart';
import 'admin/admin_home_page.dart';
import 'owner/owner_home_page.dart';
import 'pelanggan/beranda_pelanggan_page.dart';
import 'login_page.dart';

/// Halaman pertama: memeriksa token yang tersimpan, lalu membuka halaman
/// login atau langsung ke menu sesuai role.
class PembukaPage extends StatefulWidget {
  const PembukaPage({super.key});

  @override
  State<PembukaPage> createState() => _PembukaPageState();
}

class _PembukaPageState extends State<PembukaPage> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _periksa();
  }

  Future<void> _periksa() async {
    try {
      final pengguna = await AuthService.cekLogin();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              pengguna == null ? const LoginPage() : halamanUtama(pengguna),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = e.pesan);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _error == null
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : TampilanGagal(
              pesan: _error!,
              onCobaLagi: () {
                setState(() => _error = null);
                _periksa();
              },
            ),
    );
  }
}

/// Menentukan halaman utama menurut role.
Widget halamanUtama(Pengguna pengguna) {
  if (pengguna.role == 'Admin') {
    return const AdminHomePage();
  }

  if (pengguna.role == 'Owner') {
    return const OwnerHomePage();
  }

  if (pengguna.role == 'Pelanggan') {
    return const BerandaPelangganPage();
  }

  return BerandaSementaraPage(pengguna: pengguna);
}

/// Dipakai sampai halaman utama tiap role selesai dibuat.
class BerandaSementaraPage extends StatelessWidget {
  final Pengguna pengguna;

  const BerandaSementaraPage({
    super.key,
    required this.pengguna,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chicuci'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: () => prosesLogout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Halo, ${pengguna.namaLengkap}.\n'
            'Anda masuk sebagai ${pengguna.role}.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
