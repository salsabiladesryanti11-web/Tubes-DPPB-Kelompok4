import 'package:flutter/material.dart';

import 'dashboard_page.dart';
import 'paket_list_page.dart';
import 'pengguna_list_page.dart';

/// Kerangka menu admin dengan BottomNavigationBar.
class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _index = 0;

  void _pindah(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final halaman = [
      DashboardPage(onPindah: _pindah),
      const PaketListPage(),
      const PenggunaListPage(),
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
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Paket',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'Pengguna',
          ),
        ],
      ),
    );
  }
}
