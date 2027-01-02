import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/paket.dart';
import '../../service/api_service.dart';
import '../../service/paket_service.dart';
import '../../widgets/umpan_balik.dart';
import '../../widgets/widget_umum.dart';

/// Form tambah (paket == null) dan ubah (paket diisi dari halaman detail).
class PaketFormPage extends StatefulWidget {
  final Paket? paket;

  const PaketFormPage({super.key, this.paket});

  @override
  State<PaketFormPage> createState() => _PaketFormPageState();
}

class _PaketFormPageState extends State<PaketFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.paket?.namaPaket);
  late final _deskripsi = TextEditingController(text: widget.paket?.deskripsi);
  late final _harga = TextEditingController(
    text: widget.paket?.harga.toString(),
  );
  late final _estimasi = TextEditingController(
    text: widget.paket?.estimasiHari.toString(),
  );
  late String _satuan = widget.paket?.satuan ?? 'kg';
  late String _status = widget.paket?.status ?? 'Aktif';
  Map<String, String> _errorServer = const {};
  bool _proses = false;

  bool get _modeUbah => widget.paket != null;

  @override
  void dispose() {
    _nama.dispose();
    _deskripsi.dispose();
    _harga.dispose();
    _estimasi.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    setState(() => _errorServer = const {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _proses = true);
    final data = {
      'nama_paket': _nama.text.trim(),
      'deskripsi': _deskripsi.text.trim(),
      'harga': int.parse(_harga.text),
      'satuan': _satuan,
      'estimasi_hari': int.parse(_estimasi.text),
      'status': _status,
    };
    try {
      final pesan = _modeUbah
          ? await PaketService.ubah(widget.paket!.id, data)
          : await PaketService.tambah(data);
      if (!mounted) return;
      Navigator.pop(context, true);
      tampilkanPesan(context, pesan);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _proses = false;
        _errorServer = e.errorKolom;
      });
      await tanganiError(context, e);
    }
  }

  String? _wajib(String? v, String pesan) =>
      v == null || v.trim().isEmpty ? pesan : null;

  String? _angka(String? v, String nama, int min, int maks) {
    final angka = int.tryParse(v ?? '');
    if (angka == null) return '$nama wajib diisi.';
    if (angka < min || angka > maks) return '$nama harus $min sampai $maks.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_modeUbah ? 'Ubah Paket' : 'Tambah Paket')),
      body: SafeArea(
        child: SingleChildScrollView(
          // Ruang bawah supaya tombol simpan tidak tertutup SnackBar.
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nama,
                      maxLength: 100,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Nama paket',
                        errorText: _errorServer['nama_paket'],
                      ),
                      validator: (v) => _wajib(v, 'Nama paket wajib diisi.'),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _deskripsi,
                      maxLength: 1000,
                      minLines: 3,
                      maxLines: 6,
                      decoration: InputDecoration(
                        labelText: 'Deskripsi',
                        alignLabelWithHint: true,
                        errorText: _errorServer['deskripsi'],
                      ),
                      validator: (v) => _wajib(v, 'Deskripsi wajib diisi.'),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _harga,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Harga',
                        prefixText: 'Rp ',
                        errorText: _errorServer['harga'],
                      ),
                      validator: (v) => _angka(v, 'Harga', 500, 100000000),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _satuan,
                            decoration: const InputDecoration(
                              labelText: 'Satuan',
                            ),
                            items: const [
                              DropdownMenuItem(value: 'kg', child: Text('kg')),
                              DropdownMenuItem(
                                value: 'pcs',
                                child: Text('pcs'),
                              ),
                            ],
                            onChanged: (v) => _satuan = v!,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _estimasi,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: InputDecoration(
                              labelText: 'Estimasi',
                              suffixText: 'hari',
                              errorText: _errorServer['estimasi_hari'],
                            ),
                            validator: (v) => _angka(v, 'Estimasi', 1, 30),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: const [
                        DropdownMenuItem(value: 'Aktif', child: Text('Aktif')),
                        DropdownMenuItem(
                          value: 'Tidak Aktif',
                          child: Text('Tidak Aktif'),
                        ),
                      ],
                      onChanged: (v) => _status = v!,
                    ),
                    const SizedBox(height: 24),
                    TombolProses(
                      teks: _modeUbah ? 'Simpan perubahan' : 'Simpan paket',
                      sedangProses: _proses,
                      onPressed: _simpan,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
