import 'package:flutter/material.dart';

import '../../config/tema.dart';
import '../../service/auth_service.dart';
import '../../widgets/umpan_balik.dart';
import '../../widgets/widget_umum.dart';
import 'promo_list_page.dart';

/// Kerangka menu Owner dengan BottomNavigationBar.
class OwnerHomePage extends StatefulWidget {
  const OwnerHomePage({super.key});

  @override
  State<OwnerHomePage> createState() => _OwnerHomePageState();
}

class _OwnerHomePageState extends State<OwnerHomePage> {
  int _index = 0;

  void _pindah(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final halaman = [
      _BerandaOwnerPage(onPindah: _pindah),
      const PromoListPage(),
    ];

    return Scaffold(
      body: halaman[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: _pindah,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_offer_outlined),
            activeIcon: Icon(Icons.local_offer),
            label: 'Promo',
          ),
        ],
      ),
    );
  }
}

class _BerandaOwnerPage extends StatelessWidget {
  final ValueChanged<int> onPindah;

  const _BerandaOwnerPage({
    required this.onPindah,
  });

  @override
  Widget build(BuildContext context) {
    final owner = AuthService.pengguna;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Owner'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: () => prosesLogout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Text(
                      'Halo, ${owner?.namaLengkap ?? 'Owner'}',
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
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const Icon(
                Icons.local_offer_outlined,
                color: Warna.utama,
              ),
              title: const Text('Kelola Promo'),
              subtitle: const Text(
                'Tambah, lihat, ubah, dan hapus promo laundry.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onPindah(1),
            ),
          ),
        ],
      ),
    );
  }
}
