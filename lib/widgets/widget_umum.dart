import 'package:flutter/material.dart';

import '../config/tema.dart';

/// Logo CHICUCI dari folder assets, dengan ikon pengganti jika gagal dimuat.
class LogoChicuci extends StatelessWidget {
  final double tinggi;

  const LogoChicuci({super.key, required this.tinggi});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo-chicuci.jpeg',
      height: tinggi,
      width: double.infinity,
      fit: BoxFit.cover,
      semanticLabel: 'Logo Chicuci',
      errorBuilder: (context, error, stackTrace) => Container(
        height: tinggi,
        color: Warna.lembut,
        alignment: Alignment.center,
        child: const Icon(
          Icons.local_laundry_service,
          size: 40,
          color: Warna.utama,
        ),
      ),
    );
  }
}

/// Tampilan saat data gagal dimuat, lengkap dengan tombol coba lagi.
class TampilanGagal extends StatelessWidget {
  final String pesan;
  final VoidCallback onCobaLagi;

  const TampilanGagal({
    super.key,
    required this.pesan,
    required this.onCobaLagi,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Warna.redup),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onCobaLagi,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol yang berubah menjadi indikator loading saat proses berjalan.
class TombolProses extends StatelessWidget {
  final String teks;
  final bool sedangProses;
  final VoidCallback onPressed;

  const TombolProses({
    super.key,
    required this.teks,
    required this.sedangProses,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: sedangProses ? null : onPressed,
        child: sedangProses
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : Text(teks),
      ),
    );
  }
}
