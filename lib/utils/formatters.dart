// DIUBAH: Penulisan 'package:' yang benar untuk mengimpor library.
import 'package:intl/intl.dart';

/// Fungsi untuk mengubah angka (double) menjadi format mata uang Rupiah.
///
/// Contoh: 25000.0 akan menjadi "Rp 25.000".
/// Menggunakan package 'intl' untuk menangani lokalisasi.
String formatPrice(double price) {
  // Membuat instance NumberFormat untuk mata uang Indonesia (id_ID).
  // 'symbol: 'Rp '' -> Menetapkan simbol mata uang.
  // 'decimalDigits: 0' -> Menghilangkan angka desimal (koma).
  final formatCurrency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // Mengembalikan harga yang sudah diformat sebagai String.
  return formatCurrency.format(price);
}