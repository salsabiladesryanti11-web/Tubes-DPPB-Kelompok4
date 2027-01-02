import 'package:flutter/material.dart';

import '../../config/tema.dart';
import '../../data/alamat.dart';
import '../../service/alamat_service.dart';
import '../../service/api_service.dart';
import '../../widgets/umpan_balik.dart';
import 'alamat_detail_page.dart';
import 'alamat_form_page.dart';

class AlamatListPage extends StatefulWidget {
  const AlamatListPage({super.key});

  @override
  State<AlamatListPage> createState() => _AlamatListPageState();
}

class _AlamatListPageState extends State<AlamatListPage> {
  List<Alamat> _daftarAlamat = [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _ambilAlamat();
  }

  Future<void> _ambilAlamat() async {
    setState(() => _memuat = true);

    try {
      final hasil = await AlamatService.ambilSemua();

      if (!mounted) return;

      setState(() {
        _daftarAlamat = hasil;
        _memuat = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() => _memuat = false);
      await tanganiError(context, e);
    }
  }

  Future<void> _tambahAlamat() async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AlamatFormPage(),
      ),
    );

    if (hasil == true) {
      _ambilAlamat();
    }
  }

  Future<void> _bukaDetail(Alamat alamat) async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AlamatDetailPage(id: alamat.id),
      ),
    );

    if (hasil == true) {
      _ambilAlamat();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alamat Tersimpan'),
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _daftarAlamat.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 64,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      const Text('Belum ada alamat tersimpan.'),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _tambahAlamat,
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah Alamat'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _ambilAlamat,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _daftarAlamat.length,
                    itemBuilder: (context, index) {
                      final alamat = _daftarAlamat[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: CircleAvatar(
                            backgroundColor:
                                Warna.utama.withValues(alpha: 0.1),
                            child: const Icon(
                              Icons.location_on_outlined,
                              color: Warna.utama,
                            ),
                          ),
                          title: Text(
                            alamat.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${alamat.namaPenerima}\n'
                              '${alamat.noTelepon}\n'
                              '${alamat.alamat}',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _bukaDetail(alamat),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: _daftarAlamat.isNotEmpty
          ? FloatingActionButton(
              onPressed: _tambahAlamat,
              backgroundColor: Warna.utama,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
