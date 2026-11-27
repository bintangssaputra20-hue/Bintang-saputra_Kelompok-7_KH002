import 'package:flutter/material.dart';

import '../config/nim_config.dart';
import '../l10n/app_localizations.dart';
import '../models/user_models.dart';
import '../services/api_service.dart';
import '../widgets/id_lookup_card.dart';

// ==========================================
// DAFTAR USER (GET semua)
// ==========================================
class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => UserListPageState();
}

class UserListPageState extends State<UserListPage> {
  late Future<List<User>> futureUsers;

  @override
  void initState() {
    super.initState();
    futureUsers = _load();
  }

  Future<List<User>> _load() async {
    final raw = await ApiService.getUsers();
    return raw
        .map((e) => User.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  void refresh() {
    setState(() {
      futureUsers = _load();
    });
  }

  Future<void> openDetail(int id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UserDetailScreen(id: id)),
    );
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return FutureBuilder<List<User>>(
      future: futureUsers,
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

        final users = snapshot.data ?? [];

        return RefreshIndicator(
          onRefresh: () async => refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              IdLookupCard(
                label: 'Detail User berdasarkan ID',
                nimId: NimConfig.userId,
                onSubmit: openDetail,
              ),
              if (users.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Center(child: Text(language.noData)),
                ),
              for (final user in users)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: Text(
                        user.name.isNotEmpty ? user.name[0] : '?',
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      user.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('ID ${user.id} • ${user.email}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => openDetail(user.id),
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
// DETAIL USER (GET satu berdasarkan ID)
// ==========================================
class UserDetailScreen extends StatelessWidget {
  final int id;

  const UserDetailScreen({super.key, required this.id});

  Future<User> _load() async {
    final json = await ApiService.getUser(id);
    return User.fromJson(json);
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text('${language.detailTitle} #$id'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<User>(
        future: _load(),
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

          final user = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _row(Icons.numbers, 'ID', user.id.toString()),
              _row(Icons.person, 'Nama', user.name),
              _row(Icons.email, language.email, user.email),
              _row(Icons.location_city, language.city, user.city),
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
