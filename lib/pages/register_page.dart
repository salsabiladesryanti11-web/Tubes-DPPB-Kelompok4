import 'package:flutter/material.dart';

import '../service/api_service.dart';
import '../service/auth_service.dart';
import '../widgets/umpan_balik.dart';
import '../widgets/widget_umum.dart';

/// Daftar akun untuk Pelanggan dan Kurir.
/// Akun Owner dan Admin dibuat oleh admin.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _telepon = TextEditingController();
  final _alamat = TextEditingController();
  final _password = TextEditingController();
  final _ulangi = TextEditingController();
  String _role = 'Pelanggan';
  bool _proses = false;
  Map<String, String> _errorServer = const {};

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _telepon.dispose();
    _alamat.dispose();
    _password.dispose();
    _ulangi.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    setState(() => _errorServer = const {});
    if (_proses || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _proses = true);
    final email = _email.text.trim();
    try {
      final pesan = await AuthService.daftar({
        'nama_lengkap': _nama.text.trim(),
        'email': email,
        'no_telepon': _telepon.text.trim(),
        'alamat': _alamat.text.trim(),
        'role': _role,
        'password': _password.text,
        'password_confirmation': _ulangi.text,
      });
      if (!mounted) return;
      Navigator.pop(context, email);
      tampilkanPesan(context, pesan);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _proses = false;
        _errorServer = e.errorKolom;
      });
      tampilkanPesan(context, e.pesan, gagal: true);
    }
  }

  String? _wajib(String? v, String nama) =>
      v == null || v.trim().isEmpty ? '$nama wajib diisi.' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SafeArea(
        child: SingleChildScrollView(
          // Ruang bawah supaya tombol tidak tertutup SnackBar.
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _role,
                      decoration: const InputDecoration(
                        labelText: 'Jenis akun',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Pelanggan',
                          child: Text('Pelanggan'),
                        ),
                        DropdownMenuItem(value: 'Kurir', child: Text('Kurir')),
                      ],
                      onChanged: (v) => _role = v!,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nama,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Nama lengkap',
                        errorText: _errorServer['nama_lengkap'],
                      ),
                      validator: (v) => _wajib(v, 'Nama lengkap'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        errorText: _errorServer['email'],
                      ),
                      validator: (v) => _wajib(v, 'Email'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _telepon,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Nomor HP',
                        errorText: _errorServer['no_telepon'],
                      ),
                      validator: (v) => _wajib(v, 'Nomor HP'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _alamat,
                      minLines: 2,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: 'Alamat',
                        alignLabelWithHint: true,
                        errorText: _errorServer['alamat'],
                      ),
                      validator: (v) => _wajib(v, 'Alamat'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        helperText: 'Minimal 8 karakter.',
                        errorText: _errorServer['password'],
                      ),
                      validator: (v) => v == null || v.length < 8
                          ? 'Password minimal 8 karakter.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _ulangi,
                      obscureText: true,
                      onFieldSubmitted: (_) => _daftar(),
                      decoration: const InputDecoration(
                        labelText: 'Ulangi password',
                      ),
                      validator: (v) =>
                          v != _password.text ? 'Password tidak sama.' : null,
                    ),
                    const SizedBox(height: 24),
                    TombolProses(
                      teks: 'Daftar',
                      sedangProses: _proses,
                      onPressed: _daftar,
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
