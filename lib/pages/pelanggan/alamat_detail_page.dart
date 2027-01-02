import 'package:flutter/material.dart';

import '../../data/alamat.dart';
import '../../service/alamat_service.dart';
import '../../service/api_service.dart';
import '../../widgets/umpan_balik.dart';
import 'alamat_form_page.dart';

class AlamatDetailPage extends StatefulWidget {
  final int id;

  const AlamatDetailPage({
    super.key,
    required this.id,
  });

  @override
  State<AlamatDetailPage> createState() => _AlamatDetailPageState();
}

class _AlamatDetailPageState extends State<AlamatDetailPage> {
  Alamat? _alamat;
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
      final hasil = await AlamatService.ambilDetail(widget.id);

      if (!mounted) return;

      setState(() {
        _alamat = hasil;
        _memuat = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() => _memuat = false);
      await tanganiError(context, e);
    }
  }

  Future<void> _ubah() async {
    if (_alamat == null) return;

    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AlamatFormPage(alamat: _alamat),
      ),
    );

    if (hasil == true) {
      _ambilDetail();
    }
  }

  Future<void> _hapus() async {
    final setuju = await konfirmasi(
      context,
      judul: 'Hapus Alamat',
      isi: 'Apakah kamu yakin ingin menghapus alamat ini?',
      tombolYa: 'Hapus',
    );

    if (!setuju || !mounted) return;

    setState(() => _menghapus = true);

    try {
      final pesan = await AlamatService.hapus(widget.id);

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
      padding: const EdgeInsets.symmetric(vertical: 10),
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
          const SizedBox(height: 5),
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
        appBar: AppBar(
          title: const Text('Detail Alamat'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_alamat == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detail Alamat'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Alamat tidak ditemukan.'),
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

    final alamat = _alamat!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Alamat'),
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
                  alamat.label,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Divider(height: 24),
                _baris('Nama Penerima', alamat.namaPenerima),
                _baris('Nomor Telepon', alamat.noTelepon),
                _baris('Alamat Lengkap', alamat.alamat),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _ubah,
                    icon: const Icon(Icons.edit),
                    label: const Text('Ubah Alamat'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _menghapus ? null : _hapus,
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    label: const Text(
                      'Hapus Alamat',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
