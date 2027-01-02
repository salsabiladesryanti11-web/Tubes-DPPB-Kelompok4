import 'package:flutter/material.dart';

import '../../data/pengguna.dart';
import '../../service/api_service.dart';
import '../../service/auth_service.dart';
import '../../service/pengguna_service.dart';
import '../../widgets/umpan_balik.dart';
import '../../widgets/widget_umum.dart';

/// Form tambah (pengguna == null) dan ubah (pengguna diisi dari detail).
class PenggunaFormPage extends StatefulWidget {
  final Pengguna? pengguna;

  const PenggunaFormPage({super.key, this.pengguna});

  @override
  State<PenggunaFormPage> createState() => _PenggunaFormPageState();
}

class _PenggunaFormPageState extends State<PenggunaFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.pengguna?.namaLengkap);
  late final _email = TextEditingController(text: widget.pengguna?.email);
  late final _telepon = TextEditingController(text: widget.pengguna?.noTelepon);
  late final _alamat = TextEditingController(text: widget.pengguna?.alamat);
  final _password = TextEditingController();
  late String _role = widget.pengguna?.role ?? 'Pelanggan';
  late String _status = widget.pengguna?.statusAkun ?? 'Aktif';
  Map<String, String> _errorServer = const {};
  bool _proses = false;

  bool get _modeUbah => widget.pengguna != null;

  /// Role dan status akun sendiri dikunci supaya admin tidak kehilangan akses.
  bool get _akunSendiri =>
      _modeUbah && widget.pengguna!.id == AuthService.pengguna?.id;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _telepon.dispose();
    _alamat.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    setState(() => _errorServer = const {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _proses = true);
    final data = {
      'nama_lengkap': _nama.text.trim(),
      'email': _email.text.trim(),
      'no_telepon': _telepon.text.trim(),
      'alamat': _alamat.text.trim(),
      'role': _role,
      'status_akun': _status,
      // Saat mengubah, password kosong berarti password lama tetap dipakai.
      if (_password.text.trim().isNotEmpty) 'password': _password.text.trim(),
    };
    try {
      final pesan = _modeUbah
          ? await PenggunaService.ubah(widget.pengguna!.id, data)
          : await PenggunaService.tambah(data);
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

  String? _cekPassword(String? v) {
    final teks = (v ?? '').trim();
    if (teks.isEmpty) return _modeUbah ? null : 'Password wajib diisi.';
    return teks.length < 8 ? 'Password minimal 8 karakter.' : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Pengguna' : 'Tambah Pengguna'),
      ),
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
                        labelText: 'Nama lengkap',
                        errorText: _errorServer['nama_lengkap'],
                      ),
                      validator: (v) => _wajib(v, 'Nama lengkap wajib diisi.'),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        errorText: _errorServer['email'],
                      ),
                      validator: (v) => _wajib(v, 'Email wajib diisi.'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _telepon,
                      keyboardType: TextInputType.phone,
                      maxLength: 20,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Nomor HP',
                        errorText: _errorServer['no_telepon'],
                      ),
                      validator: (v) => _wajib(v, 'Nomor HP wajib diisi.'),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _alamat,
                      maxLength: 500,
                      minLines: 2,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: 'Alamat',
                        alignLabelWithHint: true,
                        errorText: _errorServer['alamat'],
                      ),
                      validator: (v) => _wajib(v, 'Alamat wajib diisi.'),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _role,
                      decoration: InputDecoration(
                        labelText: 'Role',
                        helperText: _akunSendiri
                            ? 'Role akun sendiri tidak bisa diubah.'
                            : null,
                      ),
                      items: [
                        for (final r in [
                          'Pelanggan',
                          'Kurir',
                          'Owner',
                          'Admin',
                        ])
                          DropdownMenuItem(value: r, child: Text(r)),
                      ],
                      onChanged: _akunSendiri ? null : (v) => _role = v!,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _status,
                      decoration: const InputDecoration(
                        labelText: 'Status akun',
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Aktif', child: Text('Aktif')),
                        DropdownMenuItem(
                          value: 'Nonaktif',
                          child: Text('Nonaktif'),
                        ),
                      ],
                      onChanged: _akunSendiri ? null : (v) => _status = v!,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: _modeUbah ? 'Password baru' : 'Password',
                        helperText: _modeUbah
                            ? 'Kosongkan jika tidak ingin mengganti password.'
                            : 'Minimal 8 karakter.',
                        helperMaxLines: 2,
                        errorText: _errorServer['password'],
                      ),
                      validator: _cekPassword,
                    ),
                    const SizedBox(height: 24),
                    TombolProses(
                      teks: _modeUbah ? 'Simpan perubahan' : 'Simpan pengguna',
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
