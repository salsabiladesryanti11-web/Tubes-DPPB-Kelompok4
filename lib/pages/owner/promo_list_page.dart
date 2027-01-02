import 'package:flutter/material.dart';

import '../../config/tema.dart';
import '../../data/promo.dart';
import '../../service/api_service.dart';
import '../../service/promo_service.dart';
import '../../widgets/umpan_balik.dart';
import '../../widgets/widget_umum.dart';
import 'promo_detail_page.dart';
import 'promo_form_page.dart';

/// Daftar promo yang dikelola oleh Owner.
class PromoListPage extends StatefulWidget {
  const PromoListPage({super.key});

  @override
  State<PromoListPage> createState() => _PromoListPageState();
}

class _PromoListPageState extends State<PromoListPage> {
  List<Promo>? _semua;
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
      final data = await PromoService.ambilSemua();

      if (!mounted) return;

      setState(() {
        _semua = data;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      if (e.sesiHabis || _semua != null) {
        await tanganiError(context, e);
      } else {
        setState(() => _error = e.pesan);
      }
    }
  }

  Future<void> _buka(Widget halaman) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => halaman),
    );

    if (mounted) await _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Promo'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _buka(const PromoFormPage()),
        icon: const Icon(Icons.add),
        label: const Text('Tambah promo'),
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
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final tampil = semua.where((promo) {
      final cocokCari =
          promo.kodePromo.toLowerCase().contains(_cari) ||
          promo.namaPromo.toLowerCase().contains(_cari);

      return cocokCari &&
          (_status == 'Semua' || promo.status == _status);
    }).toList();

    return Column(
      children: [
        BarisFilter(
          petunjuk: 'Cari kode atau nama promo',
          pilihan: const ['Semua', 'Aktif', 'Tidak Aktif'],
          terpilih: _status,
          onCari: (v) {
            setState(() => _cari = v.trim().toLowerCase());
          },
          onPilih: (v) {
            setState(() => _status = v);
          },
        ),
        Expanded(
          child: tampil.isEmpty
              ? const Center(
                  child: Text('Tidak ada promo yang cocok.'),
                )
              : RefreshIndicator(
                  onRefresh: _muat,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: tampil.length,
                    itemBuilder: (context, index) {
                      final promo = tampil[index];

                      return KartuPromo(
                        promo: promo,
                        onTap: () => _buka(
                          PromoDetailPage(id: promo.id),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

/// Kartu informasi promo.
class KartuPromo extends StatelessWidget {
  final Promo promo;
  final VoidCallback onTap;

  const KartuPromo({
    super.key,
    required this.promo,
    required this.onTap,
  });

  String get nilaiDiskon {
    if (promo.tipe == 'Persentase') {
      return '${promo.nilai}%';
    }

    return formatRupiah(promo.nilai);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      promo.kodePromo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Warna.utama,
                      ),
                    ),
                  ),
                  LabelStatus(
                    teks: promo.status,
                    aktif: promo.aktif,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                promo.namaPromo,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),
              Text('Diskon: $nilaiDiskon (${promo.tipe})'),
              const SizedBox(height: 4),
              Text(
                'Berlaku: ${promo.tanggalMulai} - ${promo.tanggalBerakhir}',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${promo.jumlahPesanan} pesanan menggunakan promo',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
