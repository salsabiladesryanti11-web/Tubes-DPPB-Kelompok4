import 'package:flutter/material.dart';

import 'config/tema.dart';
import 'pages/pembuka_page.dart';

void main() => runApp(const ChicuciApp());

class ChicuciApp extends StatelessWidget {
  const ChicuciApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chicuci',
      debugShowCheckedModeBanner: false,
      theme: buatTema(),
      home: const PembukaPage(),
    );
  }
}
