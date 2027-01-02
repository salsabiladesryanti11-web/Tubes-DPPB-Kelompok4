import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../config/tema.dart';
import '../data/paket.dart';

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
      fit: BoxFit.contain,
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

/// Gambar jenis paket. Dari server (Image.network) jika [dariServer] true,
/// selain itu atau jika server gagal, dari folder assets.
class GambarPaket extends StatelessWidget {
  final Paket paket;
  final double tinggi;
  final bool dariServer;

  const GambarPaket({
    super.key,
    required this.paket,
    required this.tinggi,
    this.dariServer = false,
  });

  @override
  Widget build(BuildContext context) {
    final gambarLokal = Image.asset(
      'assets/images/paket/${paket.gambar}',
      excludeFromSemantics: true,
    );
    return Container(
      height: tinggi,
      width: double.infinity,
      color: Warna.lembut,
      padding: const EdgeInsets.all(8),
      child: dariServer
          ? Image.network(
              '$urlGambarPaket/${paket.gambar}',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              // Supaya tetap tampil di Chrome walau server tanpa izin CORS.
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (context, error, stackTrace) => gambarLokal,
            )
          : gambarLokal,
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

/// Label kecil status Aktif / Tidak Aktif / Nonaktif.
class LabelStatus extends StatelessWidget {
  final String teks;
  final bool aktif;

  const LabelStatus({super.key, required this.teks, required this.aktif});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: aktif ? const Color(0xFFDCFCE7) : const Color(0xFFE8EDF3),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        teks,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: aktif ? Warna.sukses : Warna.redup,
        ),
      ),
    );
  }
}

/// Kotak pencarian dan pilihan filter di atas daftar.
class BarisFilter extends StatelessWidget {
  final String petunjuk;
  final List<String> pilihan;
  final String terpilih;
  final ValueChanged<String> onCari;
  final ValueChanged<String> onPilih;

  const BarisFilter({
    super.key,
    required this.petunjuk,
    required this.pilihan,
    required this.terpilih,
    required this.onCari,
    required this.onPilih,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: onCari,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: petunjuk,
              prefixIcon: const Icon(Icons.search),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final item in pilihan)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item),
                      selected: item == terpilih,
                      onSelected: (_) => onPilih(item),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu baris keterangan di halaman detail.
class BarisInfo extends StatelessWidget {
  final IconData ikon;
  final String label;
  final String isi;

  const BarisInfo({
    super.key,
    required this.ikon,
    required this.label,
    required this.isi,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(ikon, color: Warna.utama),
      title: Text(
        label,
        style: const TextStyle(fontSize: 13, color: Warna.redup),
      ),
      subtitle: Text(
        isi,
        style: const TextStyle(fontSize: 16, color: Warna.teks),
      ),
    );
  }
}

/// Tombol Ubah dan Hapus di halaman detail.
class TombolUbahHapus extends StatelessWidget {
  final VoidCallback? onUbah;
  final VoidCallback? onHapus;

  const TombolUbahHapus({
    super.key,
    required this.onUbah,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: Warna.bahaya),
            onPressed: onHapus,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Hapus'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: onUbah,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Ubah'),
          ),
        ),
      ],
    );
  }
}
