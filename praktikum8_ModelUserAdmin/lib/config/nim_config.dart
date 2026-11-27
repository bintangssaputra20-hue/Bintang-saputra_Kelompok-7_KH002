/// Konfigurasi angka berdasarkan NIM.
///
/// NIM            : 20240801231
/// 3 digit akhir  : 231
/// Angka tengah (3) digeser ke belakang -> 2 1 3 -> N = 213
class NimConfig {
  static const String nim = '20240801231';
  static const String nama = 'Bintang Saputra';
  static const String email = 'bintang.saputra@example.com'; // ganti dengan email aslimu
  static const String kota = 'Bekasi'; // ganti jika kotamu berbeda
  static const String departemen = 'Teknik Informatika'; // ganti jika berbeda

  /// Nilai N (3 digit akhir NIM, angka tengah digeser ke belakang).
  /// Kalau dosen/asisten ternyata memakai 3 digit akhir asli (231),
  /// cukup ganti angka ini menjadi 231.
  static const int n = 213;

  /// ID User  = 1499 + N = 1712
  static const int userId = 1499 + n;

  /// ID Admin = 792 + N = 1005
  static const int adminId = 792 + n;
}
