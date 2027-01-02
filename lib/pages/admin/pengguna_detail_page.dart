import 'package:flutter/material.dart';

import '../../config/tema.dart';
import '../../data/pengguna.dart';
import '../../service/api_service.dart';
import '../../service/auth_service.dart';
import '../../service/pengguna_service.dart';
import '../../widgets/umpan_balik.dart';
import '../../widgets/widget_umum.dart';
import 'pengguna_form_page.dart';

/// Detail pengguna. [id] dikirim dari halaman daftar.
class PenggunaDetailPage extends StatefulWidget {
  final int id;

  const PenggunaDetailPage({super.key, required this.id});

  @override
  State<PenggunaDetailPage> createState() => _PenggunaDetailPageState();
}

class _PenggunaDetailPageState extends State<PenggunaDetailPage> {
  Pengguna? _pengguna;
  String? _error;
  bool _menghapus = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await PenggunaService.ambilDetail(widget.id);
      if (!mounted) return;
      if (AuthService.pengguna?.id == data.id) AuthService.pengguna = data;
      setState(() {
        _pengguna = data;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.sesiHabis) {
        await tanganiError(context, e);
      } else {
        setState(() => _error = e.pesan);
      }
    }
  }

  Future<void> _ubah(Pengguna pengguna) async {
    final tersimpan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PenggunaFormPage(pengguna: pengguna)),
    );
    if (tersimpan == true && mounted) await _muat();
  }

  Future<void> _hapus(Pengguna pengguna) async {
    final setuju = await konfirmasi(
      context,
      judul: 'Hapus pengguna?',
      isi: 'Akun "${pengguna.namaLengkap}" akan dihapus permanen.',
      tombolYa: 'Hapus',
    );
    if (!setuju || !mounted) return;

    setState(() => _menghapus = true);
    try {
      final pesan = await PenggunaService.hapus(pengguna.id);
      if (!mounted) return;
      Navigator.pop(context);
      tampilkanPesan(context, pesan);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _menghapus = false);
      await tanganiError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pengguna = _pengguna;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pengguna')),
      body: _error != null
          ? TampilanGagal(
              pesan: _error!,
              onCobaLagi: () {
                setState(() => _error = null);
                _muat();
              },
            )
          : pengguna == null
          ? const Center(child: CircularProgressIndicator())
          : _isi(pengguna),
      bottomNavigationBar: pengguna == null || _error != null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TombolUbahHapus(
                  onUbah: _menghapus ? null : () => _ubah(pengguna),
                  onHapus: _menghapus ? null : () => _hapus(pengguna),
                ),
              ),
            ),
    );
  }

  Widget _isi(Pengguna pengguna) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: Warna.lembut,
              foregroundColor: Warna.utama,
              child: Text(
                pengguna.namaLengkap.characters.first.toUpperCase(),
                style: const TextStyle(fontSize: 26),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pengguna.namaLengkap,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  LabelStatus(teks: pengguna.statusAkun, aktif: pengguna.aktif),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              BarisInfo(
                ikon: Icons.badge_outlined,
                label: 'Role',
                isi: pengguna.role,
              ),
              BarisInfo(
                ikon: Icons.email_outlined,
                label: 'Email',
                isi: pengguna.email,
              ),
              BarisInfo(
                ikon: Icons.phone_outlined,
                label: 'Nomor HP',
                isi: pengguna.noTelepon.isEmpty ? '-' : pengguna.noTelepon,
              ),
              BarisInfo(
                ikon: Icons.place_outlined,
                label: 'Alamat',
                isi: pengguna.alamat.isEmpty ? '-' : pengguna.alamat,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
