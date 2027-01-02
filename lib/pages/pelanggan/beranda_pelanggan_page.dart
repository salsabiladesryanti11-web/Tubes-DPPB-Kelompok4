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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Warna.utama,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.local_laundry_service,
                  color: Colors.white,
                  size: 35,
                ),
                SizedBox(height: 12),
                Text(
                  'Laundry jadi lebih mudah!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Pesan laundry dan nikmati layanan antar jemput.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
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
