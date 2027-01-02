import 'package:flutter/material.dart';

import '../config/tema.dart';
import '../service/api_service.dart';
import '../service/auth_service.dart';
import '../widgets/umpan_balik.dart';
import '../widgets/widget_umum.dart';
import 'pembuka_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _sembunyikan = true;
  bool _proses = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_proses || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _proses = true);
    try {
      final pengguna = await AuthService.login(
        _email.text.trim(),
        _password.text,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => halamanUtama(pengguna)),
      );
      tampilkanPesan(context, 'Selamat datang, ${pengguna.namaLengkap}.');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _proses = false);
      tampilkanPesan(context, e.pesan, gagal: true);
    }
  }

  /// Membuka halaman daftar. Jika berhasil, email baru langsung terisi di sini.
  Future<void> _bukaDaftar() async {
    final email = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const RegisterPage()),
    );
    if (email == null || !mounted) return;
    _email.text = email;
    _password.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: const ColoredBox(
                        color: Colors.white,
                        child: LogoChicuci(tinggi: 170),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Masuk ke Chicuci',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Gunakan akun yang sama dengan versi web.',
                      style: TextStyle(color: Warna.redup),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Email wajib diisi.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _password,
                      obscureText: _sembunyikan,
                      onFieldSubmitted: (_) => _login(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _sembunyikan
                              ? 'Tampilkan password'
                              : 'Sembunyikan password',
                          onPressed: () =>
                              setState(() => _sembunyikan = !_sembunyikan),
                          icon: Icon(
                            _sembunyikan
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (v) => v == null || v.isEmpty
                          ? 'Password wajib diisi.'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    TombolProses(
                      teks: 'Masuk',
                      sedangProses: _proses,
                      onPressed: _login,
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: _proses ? null : _bukaDaftar,
                        child: const Text('Belum punya akun? Daftar'),
                      ),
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
