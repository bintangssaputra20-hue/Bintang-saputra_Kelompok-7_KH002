import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/nim_config.dart';
import '../models/admin.dart';

/// Service khusus data Admin (GET semua, GET satu, DELETE).
/// Data disimpan permanen di penyimpanan lokal (SharedPreferences, format JSON).
class AdminService {
  static const String storageKey = 'admins_json';

  /// GET: mengambil seluruh data Admin.
  static Future<List<Admin>> getAdmins() async {
    await Future.delayed(const Duration(milliseconds: 200));
    final raw = await _readRaw();
    return raw.map((e) => Admin.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  /// GET: mengambil satu Admin berdasarkan ID.
  static Future<Admin> getAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final raw = await _readRaw();

    for (final item in raw) {
      final map = Map<String, dynamic>.from(item);
      if (map['id'] == id) {
        return Admin.fromJson(map);
      }
    }
    throw Exception('Data admin dengan ID $id tidak ditemukan');
  }

  /// DELETE: menghapus Admin berdasarkan ID. true jika berhasil.
  static Future<bool> deleteAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final raw = await _readRaw();

    final index = raw.indexWhere((e) => e['id'] == id);
    if (index == -1) return false;

    raw.removeAt(index);
    await _writeRaw(raw);
    return true;
  }

  /// Mengembalikan data Admin ke data awal.
  static Future<void> resetToDefault() async {
    await _writeRaw(_defaultAdmins());
  }

  // ---------------- penyimpanan ----------------

  static Future<List<dynamic>> _readRaw() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(storageKey);

    if (cached != null && cached.isNotEmpty) {
      try {
        return List<dynamic>.from(jsonDecode(cached) as List);
      } catch (_) {}
    }

    final initial = _defaultAdmins();
    await _writeRaw(initial);
    return initial;
  }

  static Future<void> _writeRaw(List<dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      const JsonEncoder.withIndent('  ').convert(data),
    );
  }

  static List<dynamic> _defaultAdmins() => [
        {
          'id': NimConfig.adminId, // 792 + N = 1005
          'name': NimConfig.nama,
          'email': NimConfig.email,
          'department': NimConfig.departemen,
        },
        {
          'id': 1,
          'name': 'Budi Santoso',
          'email': 'budi.santoso@kampus.ac.id',
          'department': 'IT Support',
        },
        {
          'id': 2,
          'name': 'Siti Rahmawati',
          'email': 'siti.rahmawati@kampus.ac.id',
          'department': 'Akademik',
        },
        {
          'id': 3,
          'name': 'Andi Wijaya',
          'email': 'andi.wijaya@kampus.ac.id',
          'department': 'Keuangan',
        },
      ];
}
