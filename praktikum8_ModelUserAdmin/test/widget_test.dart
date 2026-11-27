import 'package:flutter_test/flutter_test.dart';

import 'package:praktikum8/config/nim_config.dart';
import 'package:praktikum8/models/admin.dart';
import 'package:praktikum8/models/user_models.dart';

void main() {
  test('ID berdasarkan NIM', () {
    expect(NimConfig.n, 213);
    expect(NimConfig.userId, 1712);
    expect(NimConfig.adminId, 1005);
  });

  test('Admin.fromJson', () {
    final admin = Admin.fromJson({
      'id': 1005,
      'name': 'Bintang',
      'email': 'a@b.c',
      'department': 'IT',
    });
    expect(admin.id, 1005);
    expect(admin.department, 'IT');
  });

  test('User.fromJson membaca city dari address', () {
    final user = User.fromJson({
      'id': 1,
      'name': 'A',
      'email': 'a@b.c',
      'address': {'city': 'Bekasi'},
    });
    expect(user.city, 'Bekasi');
  });
}
