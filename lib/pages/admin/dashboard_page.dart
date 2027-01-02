import 'dart:async';

import 'package:flutter/material.dart';

import '../../config/tema.dart';
import '../../data/paket.dart';
import '../../data/pengguna.dart';
import '../../service/api_service.dart';
import '../../service/auth_service.dart';
import '../../service/paket_service.dart';
import '../../service/pengguna_service.dart';
import '../../widgets/umpan_balik.dart';
import '../../widgets/widget_umum.dart';

class DashboardPage extends StatefulWidget {
  /// Dipanggil saat kartu ringkasan diketuk untuk membuka tab lain.
  final ValueChanged<int> onPindah;

  const DashboardPage({super.key, required this.onPindah});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Paket>? _paket;
  List<Pengguna>? _pengguna;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final (paket, pengguna) = await (
        PaketService.ambilSemua(),
        PenggunaService.ambilSemua(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _paket = paket;
        _pengguna = pengguna;
        _error = null;
      });
    } on ParallelWaitError catch (e) {
      if (!mounted) return;
      final (a, b) = e.errors as (AsyncError?, AsyncError?);
      final error = (a ?? b)!.error;
      if (error is! ApiException) rethrow;
      if (error.sesiHabis) {
        await tanganiError(context, error);
      } else {
        setState(() => _error = error.pesan);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Admin'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: () => prosesLogout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _isi(),
    );
  }

  Widget _isi() {
    if (_error != null) {
      return TampilanGagal(
        pesan: _error!,
        onCobaLagi: () {
          setState(() => _error = null);
          _muat();
        },
      );
    }
    final paket = _paket;
    final pengguna = _pengguna;
    if (paket == null || pengguna == null) {
      return const Center(child: CircularProgressIndicator());
    }

    int jumlahRole(String role) => pengguna.where((p) => p.role == role).length;

    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _spanduk(),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const Icon(
                Icons.inventory_2_outlined,
                color: Warna.utama,
              ),
              title: Text('${paket.length} paket laundry'),
              subtitle: Text(
                '${paket.where((p) => p.aktif).length} aktif, '
                '${paket.where((p) => !p.aktif).length} tidak aktif',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => widget.onPindah(1),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const Icon(Icons.people_outline, color: Warna.utama),
              title: Text('${pengguna.length} pengguna'),
              subtitle: Text(
                '${jumlahRole('Pelanggan')} pelanggan, '
                '${jumlahRole('Kurir')} kurir, '
                '${jumlahRole('Owner')} owner, '
                '${jumlahRole('Admin')} admin',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => widget.onPindah(2),
            ),
          ),
        ],
      ),
    );
  }

  /// Foto logo dengan nama admin di atasnya (Stack).
  Widget _spanduk() {
    final admin = AuthService.pengguna;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(bottom: 40),
            child: const LogoChicuci(tinggi: 150),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: Warna.utama.withAlpha(235),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                'Halo, ${admin?.namaLengkap ?? 'Admin'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
