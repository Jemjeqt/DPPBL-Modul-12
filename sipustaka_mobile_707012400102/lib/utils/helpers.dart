import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Kunci global agar SnackBar bisa ditampilkan dari mana saja.
final messengerKey = GlobalKey<ScaffoldMessengerState>();

/// Menampilkan pesan di bagian bawah layar.
/// Gelap untuk sukses, merah untuk error.
void showMessage(String text, {bool isError = false}) {
  messengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.danger : AppColors.textDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        content: Text(text),
      ),
    );
}

/// Ekstensi sampul yang boleh diunggah (sama dengan validasi Laravel)
const allowedCoverExtensions = ['jpg', 'jpeg', 'png'];

/// Batas ukuran sampul: 2 MB
const maxCoverSize = 2 * 1024 * 1024;

/// Mengambil ekstensi file, contoh: "Sampul.PNG" -> "png"
String fileExtension(String fileName) {
  if (!fileName.contains('.')) return '';
  return fileName.split('.').last.toLowerCase();
}

/// Mengubah DateTime menjadi teks, contoh: "14 Nov 2026"
String formatTanggal(DateTime? date) {
  if (date == null) return '-';

  const bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${date.day} ${bulan[date.month - 1]} ${date.year}';
}

/// Mengubah DateTime menjadi format API, contoh: "2026-11-14"
String formatTanggalApi(DateTime date) {
  final bulan = date.month.toString().padLeft(2, '0');
  final hari = date.day.toString().padLeft(2, '0');
  return '${date.year}-$bulan-$hari';
}
