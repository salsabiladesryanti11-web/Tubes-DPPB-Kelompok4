import 'package:flutter/material.dart';

/// Warna mengikuti aplikasi web CHICUCI (public/css/chicuci.css).
class Warna {
  static const utama = Color(0xFF167E88);
  static const aksen = Color(0xFF40D0E0);
  static const lembut = Color(0xFFE3F7F9);
  static const latar = Color(0xFFF7FAFB);
  static const teks = Color(0xFF263238);
  static const redup = Color(0xFF5B6B7F);
  static const garis = Color(0xFFE2E8F0);
  static const sukses = Color(0xFF15803D);
  static const bahaya = Color(0xFFDC2626);
}

ThemeData buatTema() {
  final skema = ColorScheme.fromSeed(
    seedColor: Warna.utama,
    primary: Warna.utama,
    error: Warna.bahaya,
    surface: Colors.white,
  );
  final sudut = BorderRadius.circular(12);

  return ThemeData(
    colorScheme: skema,
    scaffoldBackgroundColor: Warna.latar,
    appBarTheme: const AppBarTheme(
      backgroundColor: Warna.utama,
      foregroundColor: Colors.white,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: sudut,
        side: const BorderSide(color: Warna.garis),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      errorMaxLines: 3,
      border: OutlineInputBorder(borderRadius: sudut),
      enabledBorder: OutlineInputBorder(
        borderRadius: sudut,
        borderSide: const BorderSide(color: Warna.garis),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: sudut),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: sudut),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

/// 7000 menjadi "Rp7.000".
String formatRupiah(int angka) {
  final teks = angka.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'Rp$teks';
}
