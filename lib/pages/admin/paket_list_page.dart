import 'package:flutter/material.dart';

import '../../config/tema.dart';
import '../../data/paket.dart';
import '../../service/api_service.dart';
import '../../service/paket_service.dart';
import '../../widgets/umpan_balik.dart';
import '../../widgets/widget_umum.dart';
import 'paket_detail_page.dart';
import 'paket_form_page.dart';

/// Daftar paket laundry dengan GridView.builder.
class PaketListPage extends StatefulWidget {
  const PaketListPage({super.key});

  @override
  State<PaketListPage> createState() => _PaketListPageState();
}

class _PaketListPageState extends State<PaketListPage> {
  List<Paket>? _semua;
  String? _error;
  String _cari = '';
  String _status = 'Semua';

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await PaketService.ambilSemua();
      if (!mounted) return;
      setState(() {
        _semua = data;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.sesiHabis || _semua != null) {
        // Data lama tetap ditampilkan jika hanya gagal memuat ulang.
        await tanganiError(context, e);
      } else {
        setState(() => _error = e.pesan);
      }
    }
  }

  /// Membuka halaman lain, lalu memuat ulang daftar dari API saat kembali.
  Future<void> _buka(Widget halaman) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => halaman));
    if (mounted) await _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paket Laundry')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _buka(const PaketFormPage()),
        icon: const Icon(Icons.add),
        label: const Text('Tambah paket'),
      ),
      body: _isi(),
    );
  }

  Widget _isi() {
    if (_error != null) {
      return TampilanGagal(
        pesan: _error!,
        onCobaLagi: () {
          setState(() => _error = null);
          _muat();
        },
      );
    }
    final semua = _semua;
    if (semua == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final tampil = semua.where((p) {
      final cocokNama = p.namaPaket.toLowerCase().contains(_cari);
      return cocokNama && (_status == 'Semua' || p.status == _status);
    }).toList();

    return Column(
      children: [
        BarisFilter(
          petunjuk: 'Cari nama paket',
          pilihan: const ['Semua', 'Aktif', 'Tidak Aktif'],
          terpilih: _status,
          onCari: (v) => setState(() => _cari = v.trim().toLowerCase()),
          onPilih: (v) => setState(() => _status = v),
        ),
        Expanded(
          child: tampil.isEmpty
              ? const Center(child: Text('Tidak ada paket yang cocok.'))
              : RefreshIndicator(onRefresh: _muat, child: _grid(tampil)),
        ),
      ],
    );
  }

  Widget _grid(List<Paket> data) {
    // Tinggi kartu ikut membesar jika pengguna memperbesar ukuran huruf HP.
    final skala = MediaQuery.textScalerOf(context).scale(14) / 14;
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisExtent: 124 + 88 * skala,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: data.length,
      itemBuilder: (context, index) => KartuPaket(
        paket: data[index],
        onTap: () => _buka(PaketDetailPage(id: data[index].id)),
      ),
    );
  }
}

class KartuPaket extends StatelessWidget {
  final Paket paket;
  final VoidCallback onTap;

  const KartuPaket({super.key, required this.paket, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GambarPaket(paket: paket, tinggi: 88),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      paket.namaPaket,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatRupiah(paket.harga)}/${paket.satuan}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Warna.utama,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    LabelStatus(teks: paket.status, aktif: paket.aktif),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
