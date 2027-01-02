import 'package:flutter/material.dart';

import '../../config/tema.dart';
import '../../data/pesanan.dart';
import '../../service/api_service.dart';
import '../../service/pesanan_service.dart';
import '../../widgets/umpan_balik.dart';
import 'pesanan_detail_page.dart';
import 'pesanan_form_page.dart';

/// Daftar pesanan milik pelanggan.
class PesananListPage extends StatefulWidget {
  const PesananListPage({super.key});

  @override
  State<PesananListPage> createState() => _PesananListPageState();
}

class _PesananListPageState extends State<PesananListPage> {
  List<Pesanan>? _semua;
  String? _error;
  String _cari = '';

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await PesananService.ambilSemua();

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
        title: const Text('Pesanan Saya'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _buka(const PesananFormPage()),
        icon: const Icon(Icons.add),
        label: const Text('Buat pesanan'),
      ),
      body: _isi(),
    );
  }

  Widget _isi() {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                setState(() => _error = null);
                _muat();
              },
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    final semua = _semua;

    if (semua == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final tampil = semua.where((pesanan) {
      final kata = _cari.toLowerCase();

      return pesanan.layanan.toLowerCase().contains(kata) ||
          pesanan.alamat.toLowerCase().contains(kata) ||
          pesanan.status.toLowerCase().contains(kata) ||
          pesanan.id.toString().contains(kata);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Cari pesanan...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) {
              setState(() => _cari = value.trim());
            },
          ),
        ),
        Expanded(
          child: tampil.isEmpty
              ? const Center(
                  child: Text('Belum ada pesanan.'),
                )
              : RefreshIndicator(
                  onRefresh: _muat,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: tampil.length,
                    itemBuilder: (context, index) {
                      final pesanan = tampil[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          leading: CircleAvatar(
                            backgroundColor: Warna.lembut,
                            child: Icon(
                              Icons.local_laundry_service,
                              color: Warna.utama,
                            ),
                          ),
                          title: Text(
                            'Pesanan #${pesanan.id}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(pesanan.layanan),
                                const SizedBox(height: 4),
                                Text(
                                  pesanan.status.isEmpty
                                      ? 'Status belum tersedia'
                                      : pesanan.status,
                                ),
                              ],
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _buka(
                            PesananDetailPage(id: pesanan.id),
                          ),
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
