import 'package:flutter/material.dart';

import '../../config/tema.dart';
import '../../data/pesanan.dart';
import '../../service/api_service.dart';
import '../../service/pesanan_service.dart';
import '../../widgets/umpan_balik.dart';
import 'pesanan_form_page.dart';

class PesananDetailPage extends StatefulWidget {
  final int id;

  const PesananDetailPage({
    super.key,
    required this.id,
  });

  @override
  State<PesananDetailPage> createState() => _PesananDetailPageState();
}

class _PesananDetailPageState extends State<PesananDetailPage> {
  Pesanan? _pesanan;
  bool _memuat = true;
  bool _menghapus = false;

  @override
  void initState() {
    super.initState();
    _ambilDetail();
  }

  Future<void> _ambilDetail() async {
    setState(() => _memuat = true);

    try {
      final hasil = await PesananService.ambilDetail(widget.id);

      if (!mounted) return;

      setState(() {
        _pesanan = hasil;
        _memuat = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() => _memuat = false);
      await tanganiError(context, e);
    }
  }

  Future<void> _ubah() async {
    if (_pesanan == null) return;

    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PesananFormPage(pesanan: _pesanan),
      ),
    );

    if (hasil == true) {
      _ambilDetail();
    }
  }

  Future<void> _hapus() async {
    final setuju = await konfirmasi(
      context,
      judul: 'Hapus Pesanan',
      isi: 'Apakah kamu yakin ingin menghapus pesanan ini?',
      tombolYa: 'Hapus',
    );

    if (!setuju || !mounted) return;

    setState(() => _menghapus = true);

    try {
      final pesan = await PesananService.hapus(widget.id);

      if (!mounted) return;

      Navigator.pop(context, true);
      tampilkanPesan(context, pesan);
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() => _menghapus = false);
      await tanganiError(context, e);
    }
  }

  Widget _baris(String judul, String isi) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isi.isEmpty ? '-' : isi,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_memuat) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Pesanan')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_pesanan == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Pesanan')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Data pesanan tidak ditemukan.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _ambilDetail,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final pesanan = _pesanan!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pesanan #${pesanan.id}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Divider(height: 24),
                _baris('Layanan', pesanan.layanan),
                _baris('Alamat', pesanan.alamat),
                _baris('Estimasi Jumlah', pesanan.estimasiQty?.toString() ?? '-'),
                _baris('Catatan', pesanan.catatan),
                _baris('Status', pesanan.status),
                const SizedBox(height: 20),
                if (pesanan.bisaDiubah) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _ubah,
                      icon: const Icon(Icons.edit),
                      label: const Text('Ubah Pesanan'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _menghapus ? null : _hapus,
                      icon: const Icon(Icons.delete, color: Warna.bahaya),
                      label: const Text(
                        'Hapus Pesanan',
                        style: TextStyle(color: Warna.bahaya),
                      ),
                    ),
                  ),
                ] else
                  const Text(
                    'Pesanan tidak dapat diubah atau dihapus karena sudah diproses.',
                    style: TextStyle(color: Colors.grey),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
