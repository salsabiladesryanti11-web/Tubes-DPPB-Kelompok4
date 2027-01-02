import 'package:flutter/material.dart';

import '../../config/tema.dart';
import '../../data/paket.dart';
import '../../service/api_service.dart';
import '../../service/paket_service.dart';
import '../../widgets/umpan_balik.dart';
import '../../widgets/widget_umum.dart';
import 'paket_form_page.dart';

/// Detail paket. [id] dikirim dari halaman daftar.
class PaketDetailPage extends StatefulWidget {
  final int id;

  const PaketDetailPage({super.key, required this.id});

  @override
  State<PaketDetailPage> createState() => _PaketDetailPageState();
}

class _PaketDetailPageState extends State<PaketDetailPage> {
  Paket? _paket;
  String? _error;
  bool _menghapus = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await PaketService.ambilDetail(widget.id);
      if (!mounted) return;
      setState(() {
        _paket = data;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.sesiHabis) {
        await tanganiError(context, e);
      } else {
        setState(() => _error = e.pesan);
      }
    }
  }

  Future<void> _ubah(Paket paket) async {
    final tersimpan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PaketFormPage(paket: paket)),
    );
    if (tersimpan == true && mounted) await _muat();
  }

  Future<void> _hapus(Paket paket) async {
    final setuju = await konfirmasi(
      context,
      judul: 'Hapus paket?',
      isi: 'Paket "${paket.namaPaket}" akan dihapus permanen.',
      tombolYa: 'Hapus',
    );
    if (!setuju || !mounted) return;

    setState(() => _menghapus = true);
    try {
      final pesan = await PaketService.hapus(paket.id);
      if (!mounted) return;
      Navigator.pop(context);
      tampilkanPesan(context, pesan);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _menghapus = false);
      await tanganiError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final paket = _paket;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Paket')),
      body: _error != null
          ? TampilanGagal(
              pesan: _error!,
              onCobaLagi: () {
                setState(() => _error = null);
                _muat();
              },
            )
          : paket == null
          ? const Center(child: CircularProgressIndicator())
          : _isi(paket),
      bottomNavigationBar: paket == null || _error != null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TombolUbahHapus(
                  onUbah: _menghapus ? null : () => _ubah(paket),
                  onHapus: _menghapus ? null : () => _hapus(paket),
                ),
              ),
            ),
    );
  }

  Widget _isi(Paket paket) {
    return ListView(
      children: [
        GambarPaket(paket: paket, tinggi: 200, dariServer: true),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                paket.namaPaket,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              LabelStatus(teks: paket.status, aktif: paket.aktif),
              const SizedBox(height: 12),
              Text(paket.deskripsi, style: const TextStyle(height: 1.5)),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    BarisInfo(
                      ikon: Icons.payments_outlined,
                      label: 'Harga',
                      isi: '${formatRupiah(paket.harga)} per ${paket.satuan}',
                    ),
                    BarisInfo(
                      ikon: Icons.schedule,
                      label: 'Estimasi selesai',
                      isi: '${paket.estimasiHari} hari',
                    ),
                    BarisInfo(
                      ikon: Icons.receipt_long_outlined,
                      label: 'Dipakai pesanan',
                      isi: '${paket.jumlahPesanan} pesanan',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
