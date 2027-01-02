import 'package:flutter/material.dart';

import '../../config/tema.dart';
import '../../data/promo.dart';
import '../../service/api_service.dart';
import '../../service/promo_service.dart';
import '../../widgets/umpan_balik.dart';
import '../../widgets/widget_umum.dart';
import 'promo_form_page.dart';

/// Detail promo. [id] dikirim dari halaman daftar.
class PromoDetailPage extends StatefulWidget {
  final int id;

  const PromoDetailPage({super.key, required this.id});

  @override
  State<PromoDetailPage> createState() => _PromoDetailPageState();
}

class _PromoDetailPageState extends State<PromoDetailPage> {
  Promo? _promo;
  String? _error;
  bool _menghapus = false;
  bool _mengubahStatus = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await PromoService.ambilDetail(widget.id);

      if (!mounted) return;

      setState(() {
        _promo = data;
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

  Future<void> _ubah(Promo promo) async {
    final tersimpan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PromoFormPage(promo: promo),
      ),
    );

    if (tersimpan == true && mounted) {
      await _muat();
    }
  }

  Future<void> _ubahStatus(Promo promo) async {
    final statusBaru = promo.aktif ? 'Tidak Aktif' : 'Aktif';

    final setuju = await konfirmasi(
      context,
      judul: 'Ubah status promo?',
      isi: 'Status promo "${promo.kodePromo}" akan diubah menjadi $statusBaru.',
      tombolYa: 'Ubah Status',
    );

    if (!setuju || !mounted) return;

    setState(() => _mengubahStatus = true);

    try {
      final pesan = await PromoService.ubahStatus(promo.id);

      if (!mounted) return;

      await _muat();

      if (!mounted) return;

      setState(() => _mengubahStatus = false);
      tampilkanPesan(context, pesan);
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() => _mengubahStatus = false);
      await tanganiError(context, e);
    }
  }

  Future<void> _hapus(Promo promo) async {
    final setuju = await konfirmasi(
      context,
      judul: 'Hapus promo?',
      isi: 'Promo "${promo.kodePromo}" akan dihapus permanen.',
      tombolYa: 'Hapus',
    );

    if (!setuju || !mounted) return;

    setState(() => _menghapus = true);

    try {
      final pesan = await PromoService.hapus(promo.id);

      if (!mounted) return;

      Navigator.pop(context);
      tampilkanPesan(context, pesan);
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() => _menghapus = false);
      await tanganiError(context, e);
    }
  }

  String _formatNilai(Promo promo) {
    if (promo.tipe == 'Persentase') {
      return '${promo.nilai}%';
    }

    return formatRupiah(promo.nilai);
  }

  @override
  Widget build(BuildContext context) {
    final promo = _promo;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Promo'),
      ),
      body: _error != null
          ? TampilanGagal(
              pesan: _error!,
              onCobaLagi: () {
                setState(() => _error = null);
                _muat();
              },
            )
          : promo == null
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : _isi(promo),
      bottomNavigationBar: promo == null || _error != null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TombolUbahHapus(
                  onUbah: _menghapus || _mengubahStatus
                      ? null
                      : () => _ubah(promo),
                  onHapus: _menghapus || _mengubahStatus
                      ? null
                      : () => _hapus(promo),
                ),
              ),
            ),
    );
  }

  Widget _isi(Promo promo) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Icon(
                    Icons.local_offer_outlined,
                    size: 64,
                    color: Warna.utama,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    promo.kodePromo,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Warna.utama,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: LabelStatus(
                    teks: promo.status,
                    aktif: promo.aktif,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    promo.namaPromo,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              BarisInfo(
                ikon: Icons.discount_outlined,
                label: 'Nilai Diskon',
                isi: _formatNilai(promo),
              ),
              BarisInfo(
                ikon: Icons.category_outlined,
                label: 'Tipe Promo',
                isi: promo.tipe,
              ),
              BarisInfo(
                ikon: Icons.calendar_today_outlined,
                label: 'Tanggal Mulai',
                isi: promo.tanggalMulai,
              ),
              BarisInfo(
                ikon: Icons.event_outlined,
                label: 'Tanggal Berakhir',
                isi: promo.tanggalBerakhir,
              ),
              BarisInfo(
                ikon: Icons.shopping_bag_outlined,
                label: 'Digunakan pada',
                isi: '${promo.jumlahPesanan} pesanan',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _menghapus || _mengubahStatus
              ? null
              : () => _ubahStatus(promo),
          icon: _mengubahStatus
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : Icon(
                  promo.aktif
                      ? Icons.toggle_off_outlined
                      : Icons.toggle_on_outlined,
                ),
          label: Text(
            promo.aktif
                ? 'Nonaktifkan Promo'
                : 'Aktifkan Promo',
          ),
        ),
      ],
    );
  }
}
