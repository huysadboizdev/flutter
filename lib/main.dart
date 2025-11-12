import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';

import 'pages/add_hike_page.dart';
import 'pages/list_hikes_page.dart';
import 'pages/search_page.dart';
import 'data/app_db.dart';
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const HikeApp());
}

class HikeApp extends StatelessWidget {
  const HikeApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hike App',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF4F46E5)),
      home: const HomePage(),
      routes: {
        '/add': (_) => const AddHikePage(),
        '/list': (_) => const ListHikesPage(),
        '/search': (_) => const SearchPage(),
      },
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _reset(BuildContext c) async {
    final ok = await showDialog<bool>(
      context: c,
      builder: (_) => AlertDialog(
        title: const Text('Reset database'),
        content: const Text('Delete ALL hikes?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('No')),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Yes')),
        ],
      ),
    );
    if (ok == true) {
      await AppDb.I.reset();
      if (c.mounted) {
        ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('Delete')));
      }
    }
  }

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hike Management')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(onPressed: () => Navigator.pushNamed(c, '/add'), child: const Text('Add New Hike')),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: () => Navigator.pushNamed(c, '/list'), child: const Text('View All Hikes')),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: () => Navigator.pushNamed(c, '/search'), child: const Text('Search Hike')),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: () => _reset(c), child: const Text('Delete All')),
          ],
        ),
      ),
    );
  }
}
