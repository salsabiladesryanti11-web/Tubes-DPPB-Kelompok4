import 'package:flutter/material.dart';

import '../../data/alamat.dart';
import '../../data/paket.dart';
import '../../data/pesanan.dart';
import '../../service/alamat_service.dart';
import '../../service/api_service.dart';
import '../../service/pesanan_service.dart';
import '../../widgets/umpan_balik.dart';
import 'alamat_list_page.dart';

class PesananFormPage extends StatefulWidget {
  final Pesanan? pesanan;

  const PesananFormPage({super.key, this.pesanan});

  @override
  State<PesananFormPage> createState() => _PesananFormPageState();
}

class _PesananFormPageState extends State<PesananFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _jumlah = TextEditingController();
  final _catatan = TextEditingController();

  static const _pilihanLayanan = [
    'Penjemputan & Pengantaran',
    'Penjemputan Saja',
    'Pengantaran Saja',
  ];

  List<Paket> _paket = [];
  List<Alamat> _alamatTersimpan = [];

  Paket? _paketTerpilih;
  int? _alamatTerpilihId;
  String? _layanan;
  String? _error;
  String? _errorAlamat;

  bool _memuat = true;
  bool _memuatAlamat = true;
  bool _proses = false;

  bool get _modeUbah => widget.pesanan != null;

  Alamat? get _alamatTerpilih {
    for (final item in _alamatTersimpan) {
      if (item.id == _alamatTerpilihId) {
        return item;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _isiAwal();
    _muatPaket();
    _muatAlamat();
  }

  void _isiAwal() {
    final pesanan = widget.pesanan;
    if (pesanan == null) return;

    _jumlah.text = pesanan.estimasiQty?.toString() ?? '';
    _catatan.text = pesanan.catatan;
    _layanan = pesanan.layanan;
  }

  Future<void> _muatPaket() async {
    try {
      final hasil = await ApiService.get('/pelanggan/packages');
      final data = hasil['data']['packages'] as List;

      final daftar = data
          .map((item) => Paket.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList();

      if (!mounted) return;

      setState(() {
        _paket = daftar;

        final idAwal = widget.pesanan?.paketLaundryId;

        if (idAwal != null) {
          for (final paket in daftar) {
            if (paket.id == idAwal) {
              _paketTerpilih = paket;
              break;
            }
          }
        }

        _memuat = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.pesan;
        _memuat = false;
      });
    }
  }

  Future<void> _muatAlamat() async {
    if (mounted) {
      setState(() {
        _memuatAlamat = true;
        _errorAlamat = null;
      });
    }

    try {
      final daftar = await AlamatService.ambilSemua();

      if (!mounted) return;

      int? idTerpilih = _alamatTerpilihId;

      final alamatLama = widget.pesanan?.alamat;

      if (idTerpilih == null && alamatLama != null) {
        for (final item in daftar) {
          if (item.alamat == alamatLama) {
            idTerpilih = item.id;
            break;
          }
        }
      }

      if (idTerpilih != null &&
          !daftar.any((item) => item.id == idTerpilih)) {
        idTerpilih = null;
      }

      setState(() {
        _alamatTersimpan = daftar;
        _alamatTerpilihId = idTerpilih;
        _memuatAlamat = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _errorAlamat = e.pesan;
        _memuatAlamat = false;
      });
    }
  }

  void _pilihAlamat(int? id) {
    setState(() {
      _alamatTerpilihId = id;
    });
  }

  Future<void> _bukaHalamanAlamat() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AlamatListPage(),
      ),
    );

    if (!mounted) return;

    await _muatAlamat();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_paketTerpilih == null || _layanan == null) return;

    final alamat = _alamatTerpilih;

    if (alamat == null) {
      tampilkanPesan(
        context,
        'Silakan pilih atau tambahkan alamat terlebih dahulu.',
        gagal: true,
      );
      return;
    }

    setState(() => _proses = true);

    final data = <String, dynamic>{
      'paket_laundry_id': _paketTerpilih!.id,
      'layanan': _layanan,
      'alamat': alamat.alamat,
      'catatan': _catatan.text.trim(),
    };

    if (_jumlah.text.trim().isNotEmpty) {
      data['estimasi_qty'] = num.parse(_jumlah.text.trim());
    }

    try {
      final pesan = _modeUbah
          ? await PesananService.ubah(widget.pesanan!.id, data)
          : await PesananService.tambah(data);

      if (!mounted) return;

      tampilkanPesan(context, pesan);
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() => _proses = false);
      await tanganiError(context, e);
    }
  }

  @override
  void dispose() {
    _jumlah.dispose();
    _catatan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Pesanan' : 'Buat Pesanan'),
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_error!),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () {
                          setState(() {
                            _error = null;
                            _memuat = true;
                          });
                          _muatPaket();
                        },
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                )
              : _isiForm(),
    );
  }

  Widget _isiForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<Paket>(
            initialValue: _paketTerpilih,
            decoration: const InputDecoration(
              labelText: 'Paket Laundry',
              prefixIcon: Icon(Icons.local_laundry_service),
            ),
            items: _paket.map((paket) {
              return DropdownMenuItem(
                value: paket,
                child: Text(
                  paket.namaPaket,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _paketTerpilih = value);
            },
            validator: (value) =>
                value == null ? 'Pilih paket laundry' : null,
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            initialValue: _layanan,
            decoration: const InputDecoration(
              labelText: 'Jenis Layanan',
              prefixIcon: Icon(Icons.delivery_dining),
            ),
            items: _pilihanLayanan.map((layanan) {
              return DropdownMenuItem(
                value: layanan,
                child: Text(layanan),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _layanan = value);
            },
            validator: (value) =>
                value == null ? 'Pilih jenis layanan' : null,
          ),
          const SizedBox(height: 20),

          const Text(
            'Alamat Penjemputan/Pengantaran',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),

          if (_memuatAlamat)
            const LinearProgressIndicator()
          else if (_errorAlamat != null) ...[
            Text(
              'Gagal memuat alamat: $_errorAlamat',
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _muatAlamat,
              icon: const Icon(Icons.refresh),
              label: const Text('Muat Ulang Alamat'),
            ),
          ] else if (_alamatTersimpan.isEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: const Text(
                'Kamu belum memiliki alamat tersimpan. '
                'Tambahkan alamat terlebih dahulu sebelum membuat pesanan.',
              ),
            )
          else
            DropdownButtonFormField<int>(
              initialValue: _alamatTerpilihId,
              isExpanded: true,
              decoration: const InputDecoration(
                hintText: 'Pilih alamat tersimpan',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              items: _alamatTersimpan.map((item) {
                return DropdownMenuItem<int>(
                  value: item.id,
                  child: Text(
                    '${item.label} - ${item.namaPenerima}',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: _pilihAlamat,
              validator: (value) =>
                  value == null ? 'Pilih alamat terlebih dahulu' : null,
            ),

          if (_alamatTerpilih != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _alamatTerpilih!.namaPenerima,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(_alamatTerpilih!.noTelepon),
                  const SizedBox(height: 5),
                  Text(_alamatTerpilih!.alamat),
                ],
              ),
            ),
          ],

          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _bukaHalamanAlamat,
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Tambah / Kelola Alamat'),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _jumlah,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Estimasi jumlah (opsional)',
              hintText: 'Contoh: 3',
              prefixIcon: Icon(Icons.scale_outlined),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return null;

              final angka = num.tryParse(value.trim());
              if (angka == null || angka <= 0) {
                return 'Masukkan angka lebih dari 0';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _catatan,
            decoration: const InputDecoration(
              labelText: 'Catatan (opsional)',
              hintText: 'Tambahkan catatan untuk pesanan',
              prefixIcon: Icon(Icons.notes),
              alignLabelWithHint: true,
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 24),

          FilledButton(
            onPressed: _proses ? null : _simpan,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: _proses
                  ? const CircularProgressIndicator()
                  : Text(
                      _modeUbah ? 'Simpan Perubahan' : 'Buat Pesanan',
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
