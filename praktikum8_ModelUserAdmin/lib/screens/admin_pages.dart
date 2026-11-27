import 'package:flutter/material.dart';

import '../config/nim_config.dart';
import '../l10n/app_localizations.dart';
import '../models/admin.dart';
import '../services/admin_service.dart';
import '../widgets/id_lookup_card.dart';

Future<bool> _confirmDelete(BuildContext context, Admin admin) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus Admin?'),
      content: Text('Admin "${admin.name}" (ID ${admin.id}) akan dihapus.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return ok == true;
}

// ==========================================
// DAFTAR ADMIN (GET semua + DELETE)
// ==========================================
class AdminListPage extends StatefulWidget {
  const AdminListPage({super.key});

  @override
  State<AdminListPage> createState() => AdminListPageState();
}

class AdminListPageState extends State<AdminListPage> {
  late Future<List<Admin>> futureAdmins;

  @override
  void initState() {
    super.initState();
    futureAdmins = AdminService.getAdmins();
  }

  void refresh() {
    setState(() {
      futureAdmins = AdminService.getAdmins();
    });
  }

  Future<void> openDetail(int id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AdminDetailScreen(id: id)),
    );
    refresh();
  }

  Future<void> delete(Admin admin) async {
    if (!await _confirmDelete(context, admin)) return;

    final success = await AdminService.deleteAdmin(admin.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Admin ID ${admin.id} berhasil dihapus'
              : 'Gagal menghapus admin ID ${admin.id}',
        ),
      ),
    );
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return FutureBuilder<List<Admin>>(
      future: futureAdmins,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 50),
                const SizedBox(height: 12),
                Text(language.errorMessage),
                ElevatedButton(
                  onPressed: refresh,
                  child: Text(language.retry),
                ),
              ],
            ),
          );
        }

        final admins = snapshot.data ?? [];

        return RefreshIndicator(
          onRefresh: () async => refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              IdLookupCard(
                label: 'Detail Admin berdasarkan ID',
                nimId: NimConfig.adminId,
                onSubmit: openDetail,
              ),
              if (admins.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Center(child: Text(language.noData)),
                ),
              for (final admin in admins)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange.shade100,
                      child: const Icon(
                        Icons.admin_panel_settings,
                        color: Colors.orange,
                      ),
                    ),
                    title: Text(
                      admin.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'ID ${admin.id} • ${admin.department}\n${admin.email}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: 'Hapus admin',
                      onPressed: () => delete(admin),
                    ),
                    onTap: () => openDetail(admin.id),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ==========================================
// DETAIL ADMIN (GET satu berdasarkan ID + DELETE)
// ==========================================
class AdminDetailScreen extends StatefulWidget {
  final int id;

  const AdminDetailScreen({super.key, required this.id});

  @override
  State<AdminDetailScreen> createState() => _AdminDetailScreenState();
}

class _AdminDetailScreenState extends State<AdminDetailScreen> {
  late Future<Admin> futureAdmin;
  bool deleting = false;

  @override
  void initState() {
    super.initState();
    futureAdmin = AdminService.getAdmin(widget.id);
  }

  Future<void> delete(Admin admin) async {
    if (!await _confirmDelete(context, admin)) return;

    setState(() => deleting = true);
    final success = await AdminService.deleteAdmin(admin.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Admin ID ${admin.id} berhasil dihapus'
              : 'Gagal menghapus admin ID ${admin.id}',
        ),
      ),
    );

    if (success) {
      Navigator.pop(context);
    } else {
      setState(() => deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text('Detail Admin #${widget.id}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Admin>(
        future: futureAdmin,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  snapshot.error.toString().replaceFirst('Exception: ', ''),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          final admin = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _row(Icons.numbers, 'ID', admin.id.toString()),
              _row(Icons.person, 'Nama', admin.name),
              _row(Icons.email, language.email, admin.email),
              _row(Icons.apartment, 'Department', admin.department),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: deleting ? null : () => delete(admin),
                  icon: const Icon(Icons.delete),
                  label: Text(deleting ? 'Menghapus...' : 'Hapus Admin (DELETE)'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(label, style: const TextStyle(fontSize: 12)),
        subtitle: Text(
          value.isEmpty ? '-' : value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
