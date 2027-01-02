import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/promo.dart';
import '../../service/api_service.dart';
import '../../service/promo_service.dart';
import '../../widgets/umpan_balik.dart';
import '../../widgets/widget_umum.dart';

/// Form tambah dan ubah promo.
class PromoFormPage extends StatefulWidget {
  final Promo? promo;

  const PromoFormPage({super.key, this.promo});

  @override
  State<PromoFormPage> createState() => _PromoFormPageState();
}

class _PromoFormPageState extends State<PromoFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final _kode = TextEditingController(
    text: widget.promo?.kodePromo,
  );

  late final _nama = TextEditingController(
    text: widget.promo?.namaPromo,
  );

  late final _nilai = TextEditingController(
    text: widget.promo?.nilai.toString(),
  );

  late final _tanggalMulai = TextEditingController(
    text: widget.promo?.tanggalMulai,
  );

  late final _tanggalBerakhir = TextEditingController(
    text: widget.promo?.tanggalBerakhir,
  );

  late String _tipe = widget.promo?.tipe ?? 'Persentase';
  late String _status = widget.promo?.status ?? 'Aktif';

  Map<String, String> _errorServer = const {};
  bool _proses = false;

  bool get _modeUbah => widget.promo != null;

  @override
  void dispose() {
    _kode.dispose();
    _nama.dispose();
    _nilai.dispose();
    _tanggalMulai.dispose();
    _tanggalBerakhir.dispose();
    super.dispose();
  }

  String _formatTanggal(DateTime tanggal) {
    final bulan = tanggal.month.toString().padLeft(2, '0');
    final hari = tanggal.day.toString().padLeft(2, '0');

    return '${tanggal.year}-$bulan-$hari';
  }

  Future<void> _pilihTanggal(TextEditingController controller) async {
    final sekarang = DateTime.now();

    DateTime awal;
    try {
      awal = controller.text.isNotEmpty
          ? DateTime.parse(controller.text)
          : sekarang;
    } catch (_) {
      awal = sekarang;
    }

    final tanggal = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (tanggal != null) {
      setState(() {
        controller.text = _formatTanggal(tanggal);
        _errorServer = const {};
      });
    }
  }

  Future<void> _simpan() async {
    setState(() => _errorServer = const {});

    if (!_formKey.currentState!.validate()) return;

    setState(() => _proses = true);

    final data = {
      'kode_promo': _kode.text.trim().toUpperCase(),
      'nama_promo': _nama.text.trim(),
      'tipe': _tipe,
      'nilai': int.parse(_nilai.text),
      'tanggal_mulai': _tanggalMulai.text.trim(),
      'tanggal_berakhir': _tanggalBerakhir.text.trim(),
      'status': _status,
    };

    try {
      final pesan = _modeUbah
          ? await PromoService.ubah(widget.promo!.id, data)
          : await PromoService.tambah(data);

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

  String? _wajib(String? v, String pesan) {
    return v == null || v.trim().isEmpty ? pesan : null;
  }

  String? _validasiNilai(String? v) {
    final angka = int.tryParse(v ?? '');

    if (angka == null || angka < 1) {
      return 'Nilai diskon minimal 1.';
    }

    if (_tipe == 'Persentase' && angka > 100) {
      return 'Persentase maksimal 100%.';
    }

    if (_tipe == 'Nominal' && angka > 100000000) {
      return 'Nominal maksimal Rp100.000.000.';
    }

    return null;
  }

  String? _validasiTanggalBerakhir(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Tanggal berakhir wajib diisi.';
    }

    try {
      final mulai = DateTime.parse(_tanggalMulai.text);
      final berakhir = DateTime.parse(v);

      if (berakhir.isBefore(mulai)) {
        return 'Tanggal berakhir tidak boleh sebelum tanggal mulai.';
      }
    } catch (_) {
      return 'Format tanggal tidak valid.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Promo' : 'Tambah Promo'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _kode,
                      maxLength: 30,
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Kode promo',
                        hintText: 'Contoh: HEMAT20',
                        errorText: _errorServer['kode_promo'],
                      ),
                      validator: (v) =>
                          _wajib(v, 'Kode promo wajib diisi.'),
                    ),
                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _nama,
                      maxLength: 100,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Nama promo',
                        errorText: _errorServer['nama_promo'],
                      ),
                      validator: (v) =>
                          _wajib(v, 'Nama promo wajib diisi.'),
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _tipe,
                      decoration: InputDecoration(
                        labelText: 'Jenis diskon',
                        errorText: _errorServer['tipe'],
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Persentase',
                          child: Text('Persentase (%)'),
                        ),
                        DropdownMenuItem(
                          value: 'Nominal',
                          child: Text('Nominal (Rupiah)'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setState(() {
                            _tipe = v;
                            _errorServer = const {};
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _nilai,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        labelText: 'Nilai diskon',
                        suffixText:
                            _tipe == 'Persentase' ? '%' : null,
                        prefixText:
                            _tipe == 'Nominal' ? 'Rp ' : null,
                        errorText: _errorServer['nilai'],
                      ),
                      validator: _validasiNilai,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _tanggalMulai,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'Tanggal mulai',
                        hintText: 'Pilih tanggal mulai',
                        suffixIcon: const Icon(Icons.calendar_month),
                        errorText: _errorServer['tanggal_mulai'],
                      ),
                      onTap: () => _pilihTanggal(_tanggalMulai),
                      validator: (v) =>
                          _wajib(v, 'Tanggal mulai wajib diisi.'),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _tanggalBerakhir,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'Tanggal berakhir',
                        hintText: 'Pilih tanggal berakhir',
                        suffixIcon: const Icon(Icons.calendar_month),
                        errorText: _errorServer['tanggal_berakhir'],
                      ),
                      onTap: () => _pilihTanggal(_tanggalBerakhir),
                      validator: _validasiTanggalBerakhir,
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _status,
                      decoration: InputDecoration(
                        labelText: 'Status promo',
                        errorText: _errorServer['status'],
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Aktif',
                          child: Text('Aktif'),
                        ),
                        DropdownMenuItem(
                          value: 'Tidak Aktif',
                          child: Text('Tidak Aktif'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _status = v);
                        }
                      },
                    ),
                    const SizedBox(height: 24),

                    TombolProses(
                      teks: _modeUbah
                          ? 'Simpan perubahan'
                          : 'Simpan promo',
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
