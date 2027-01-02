import 'package:flutter/material.dart';
import '../../config/tema.dart';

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
      'deskripsi': 'Lihat pesanan laundry',
    },
    {
      'nama': 'Alamat Tersimpan',
      'ikon': Icons.location_on_outlined,
      'deskripsi': 'Kelola alamat pengiriman',
    },
    {
      'nama': 'Layanan Laundry',
      'ikon': Icons.local_laundry_service_outlined,
      'deskripsi': 'Pilih layanan laundry',
    },
    {
      'nama': 'Bantuan',
      'ikon': Icons.help_outline,
      'deskripsi': 'Butuh bantuan?',
    },
  ];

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
            onPressed: () {},
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
          ),
        ],
      ),

      body: halamanAktif == 0
          ? _beranda()
          : Center(
              child: Text(
                halamanAktif == 1
                    ? 'Halaman Pesanan'
                    : 'Halaman Alamat',
                style: const TextStyle(fontSize: 18),
              ),
            ),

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
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item['ikon'],
                        color: Warna.utama,
                        size: 32,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item['nama'],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item['deskripsi'],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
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
