import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Kunci global agar SnackBar bisa ditampilkan dari mana saja.
final messengerKey = GlobalKey<ScaffoldMessengerState>();

/// Menampilkan pesan di bagian bawah layar.
/// Hijau tua untuk sukses, merah untuk error.
void showMessage(String text, {bool isError = false}) {
  messengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.merah : AppColors.rimba,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Text(text),
      ),
    );
}

/// Ekstensi gambar yang boleh diunggah (sama dengan validasi Laravel)
const allowedImageExtensions = ['jpg', 'jpeg', 'png'];

/// Batas ukuran gambar: 5 MB (sama dengan max:5120 di Laravel)
const maxImageSize = 5 * 1024 * 1024;

/// Mengambil ekstensi file, contoh: "Foto.PNG" -> "png"
String fileExtension(String fileName) {
  if (!fileName.contains('.')) return '';
  return fileName.split('.').last.toLowerCase();
}

/// Mengubah angka menjadi rupiah, contoh: 18000 -> "Rp 18.000"
String formatRupiah(double value) {
  final digits = value.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'Rp $buffer';
}

/// Mengubah DateTime menjadi teks, contoh: "14 Nov 2026"
String formatTanggal(DateTime? date) {
  if (date == null) return '-';
  const bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  return '${date.day} ${bulan[date.month - 1]} ${date.year}';
}
