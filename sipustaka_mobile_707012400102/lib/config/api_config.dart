// ============================================================
// KONFIGURASI ALAMAT API
// ============================================================
// Jalankan Laravel dengan perintah:
//   php artisan serve --host=0.0.0.0 --port=8001
//
// Ganti [ip] dengan IP laptop kamu (cek lewat perintah `ipconfig`).
// HP / emulator dan laptop harus berada di jaringan yang sama.

class ApiConfig {
  static const String ip = '10.0.2.2';
  static const String port = '8001';

  // Hasil akhirnya: http://10.0.2.2:8001/api
  static const String baseUrl = 'http://$ip:$port/api';
}
