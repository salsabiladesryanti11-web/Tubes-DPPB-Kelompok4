/// SATU-SATUNYA tempat mengatur alamat server.
///
/// Chrome           : http://127.0.0.1:8000
/// Emulator Android : http://10.0.2.2:8000
/// Setelah hosting  : https://alamat-hosting-kalian
///
/// Jangan pakai garis miring di akhir alamat.
const String alamatServer = 'http://127.0.0.1:8000';

const String baseUrl = '$alamatServer/api';

/// Folder gambar paket di server, ditampilkan dengan Image.network.
const String urlGambarPaket = '$alamatServer/images/paket';
