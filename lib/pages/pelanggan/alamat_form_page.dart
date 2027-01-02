import 'package:flutter/material.dart';

import '../../data/alamat.dart';
import '../../service/alamat_service.dart';
import '../../service/api_service.dart';
import '../../widgets/umpan_balik.dart';

class AlamatFormPage extends StatefulWidget {
  final Alamat? alamat;

  const AlamatFormPage({
    super.key,
    this.alamat,
  });

  @override
  State<AlamatFormPage> createState() => _AlamatFormPageState();
}

class _AlamatFormPageState extends State<AlamatFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _labelController = TextEditingController();
  final _namaController = TextEditingController();
  final _teleponController = TextEditingController();
  final _alamatController = TextEditingController();

  bool _menyimpan = false;

  bool get _modeEdit => widget.alamat != null;

  @override
  void initState() {
    super.initState();

    if (_modeEdit) {
      _labelController.text = widget.alamat!.label;
      _namaController.text = widget.alamat!.namaPenerima;
      _teleponController.text = widget.alamat!.noTelepon;
      _alamatController.text = widget.alamat!.alamat;
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    _namaController.dispose();
    _teleponController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  String? _validasi(String? nilai, String nama) {
    if (nilai == null || nilai.trim().isEmpty) {
      return '$nama wajib diisi';
    }

    return null;
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _menyimpan = true);

    final data = {
      'label': _labelController.text.trim(),
      'nama_penerima': _namaController.text.trim(),
      'no_telepon': _teleponController.text.trim(),
      'alamat': _alamatController.text.trim(),
    };

    try {
      String pesan;

      if (_modeEdit) {
        pesan = await AlamatService.ubah(
          widget.alamat!.id,
          data,
        );
      } else {
        pesan = await AlamatService.tambah(data);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
      tampilkanPesan(context, pesan);
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() => _menyimpan = false);
      await tanganiError(context, e);
    }
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required String nama,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          alignLabelWithHint: maxLines > 1,
        ),
        validator: (nilai) => _validasi(nilai, nama),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _modeEdit ? 'Ubah Alamat' : 'Tambah Alamat',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(
                label: 'Label Alamat (Rumah/Kost/Kantor)',
                controller: _labelController,
                nama: 'Label alamat',
              ),
              _field(
                label: 'Nama Penerima',
                controller: _namaController,
                nama: 'Nama penerima',
              ),
              _field(
                label: 'Nomor Telepon',
                controller: _teleponController,
                nama: 'Nomor telepon',
                keyboardType: TextInputType.phone,
              ),
              _field(
                label: 'Alamat Lengkap',
                controller: _alamatController,
                nama: 'Alamat lengkap',
                maxLines: 4,
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _menyimpan ? null : _simpan,
                child: _menyimpan
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _modeEdit ? 'Simpan Perubahan' : 'Tambah Alamat',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
