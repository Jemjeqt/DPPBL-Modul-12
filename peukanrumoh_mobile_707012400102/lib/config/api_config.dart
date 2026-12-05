// ============================================================
// KONFIGURASI ALAMAT API
// ============================================================
// Jalankan Laravel dengan:
//   php artisan serve --host=0.0.0.0 --port=8002
//
// - Emulator Android : 10.0.2.2 (alamat laptop dari dalam emulator)
// - HP asli          : ganti dengan IPv4 laptop, contoh 192.168.1.15

class ApiConfig {
  static const String ip = '10.0.2.2';
  static const String port = '8002';

  static String get baseUrl => 'http://$ip:$port/api/peukanrumoh';
}
