import 'package:flutter/material.dart';

import '../../config/tema.dart';
import '../../data/pengguna.dart';
import '../../service/api_service.dart';
import '../../service/pengguna_service.dart';
import '../../widgets/umpan_balik.dart';
import '../../widgets/widget_umum.dart';
import 'pengguna_detail_page.dart';
import 'pengguna_form_page.dart';

/// Daftar pengguna dengan ListView.separated.
class PenggunaListPage extends StatefulWidget {
  const PenggunaListPage({super.key});

  @override
  State<PenggunaListPage> createState() => _PenggunaListPageState();
}

class _PenggunaListPageState extends State<PenggunaListPage> {
  List<Pengguna>? _semua;
  String? _error;
  String _cari = '';
  String _role = 'Semua';

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await PenggunaService.ambilSemua();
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
      appBar: AppBar(title: const Text('Pengguna')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _buka(const PenggunaFormPage()),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Tambah pengguna'),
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
      final cocok =
          p.namaLengkap.toLowerCase().contains(_cari) ||
          p.email.toLowerCase().contains(_cari);
      return cocok && (_role == 'Semua' || p.role == _role);
    }).toList();

    return Column(
      children: [
        BarisFilter(
          petunjuk: 'Cari nama atau email',
          pilihan: const ['Semua', 'Pelanggan', 'Kurir', 'Owner', 'Admin'],
          terpilih: _role,
          onCari: (v) => setState(() => _cari = v.trim().toLowerCase()),
          onPilih: (v) => setState(() => _role = v),
        ),
        Expanded(
          child: tampil.isEmpty
              ? const Center(child: Text('Tidak ada pengguna yang cocok.'))
              : RefreshIndicator(
                  onRefresh: _muat,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: tampil.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => _kartu(tampil[index]),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _kartu(Pengguna pengguna) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Warna.lembut,
          foregroundColor: Warna.utama,
          child: Text(pengguna.namaLengkap.characters.first.toUpperCase()),
        ),
        title: Text(
          pengguna.namaLengkap,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${pengguna.role}\n${pengguna.email}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: LabelStatus(teks: pengguna.statusAkun, aktif: pengguna.aktif),
        onTap: () => _buka(PenggunaDetailPage(id: pengguna.id)),
      ),
    );
  }
}
