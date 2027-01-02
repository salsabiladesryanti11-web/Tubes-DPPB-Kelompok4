import 'package:flutter/material.dart';

import '../../config/tema.dart';
import '../../widgets/umpan_balik.dart';
import 'pesanan_list_page.dart';
import 'alamat_list_page.dart';

class BerandaPelangganPage extends StatefulWidget {
  const BerandaPelangganPage({super.key});

  @override
  State<BerandaPelangganPage> createState() =>
      _BerandaPelangganPageState();
}

class _BerandaPelangganPageState extends State<BerandaPelangganPage> {
  int halamanAktif = 0;

  final List<Map<String, dynamic>> menu = [
    {
      'nama': 'Pesanan Saya',
      'ikon': Icons.receipt_long_outlined,
      'deskripsi': 'Lihat dan kelola pesanan laundry',
      'halaman': 1,
    },
    {
      'nama': 'Alamat Tersimpan',
      'ikon': Icons.location_on_outlined,
      'deskripsi': 'Kelola alamat penjemputan',
      'halaman': 2,
    },
    {
      'nama': 'Layanan Laundry',
      'ikon': Icons.local_laundry_service_outlined,
      'deskripsi': 'Informasi layanan laundry',
      'halaman': 0,
    },
    {
      'nama': 'Bantuan',
      'ikon': Icons.help_outline,
      'deskripsi': 'Butuh bantuan?',
      'halaman': 0,
    },
  ];

  Widget _halamanAktif() {
    if (halamanAktif == 1) {
      return const PesananListPage();
    }

    if (halamanAktif == 2) {
      return const AlamatListPage();
    }

    return _beranda();
  }

  void _bukaMenu(int halaman) {
    if (halaman == 1 || halaman == 2) {
      setState(() {
        halamanAktif = halaman;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFB),
      appBar: AppBar(
        backgroundColor: Warna.utama,
        foregroundColor: Colors.white,
        title: const Text(
          'Chicuci',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => prosesLogout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
          ),
        ],
      ),
      body: _halamanAktif(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: halamanAktif,
        onTap: (index) {
          setState(() {
            halamanAktif = index;
          });
        },
        selectedItemColor: Warna.utama,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on_outlined),
            label: 'Alamat',
          ),
        ],
      ),
    );
  }

  Widget _beranda() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Halo, Pelanggan! 👋',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Mau laundry apa hari ini?',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 20),

          // Banner gambar menggunakan Image.network
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Image.network(
                  'https://images.unsplash.com/photo-1545173168-9f1947eebb7f?w=900',
                  width: double.infinity,
                  height: 190,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                      height: 190,
                      color: Warna.utama,
                      child: const Icon(
                        Icons.local_laundry_service,
                        color: Colors.white,
                        size: 65,
                      ),
                    );
                  },
                ),
                Container(
                  width: double.infinity,
                  height: 190,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.65),
                        Colors.transparent,
                      ],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                  ),
                  alignment: Alignment.bottomLeft,
                  child: const Text(
                    'Laundry jadi lebih mudah!\nPesan laundry dan nikmati layanan antar jemput.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Text(
            'Menu Pelanggan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: menu.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
            ),
            itemBuilder: (context, index) {
              final item = menu[index];

              return Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _bukaMenu(item['halaman'] as int),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item['ikon'] as IconData,
                          color: Warna.utama,
                          size: 32,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          item['nama'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item['deskripsi'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
