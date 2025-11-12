import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/app_db.dart';
import '../models/hike.dart';
import 'add_hike_page.dart';

class ListHikesPage extends StatefulWidget {
  const ListHikesPage({super.key});
  @override
  State<ListHikesPage> createState() => _ListHikesPageState();
}

class _ListHikesPageState extends State<ListHikesPage> {
  late Future<List<Hike>> _f;

  @override
  void initState() {
    super.initState();
    _f = AppDb.I.getAllHikes();
  }

  Future<void> _reload() async => setState(() => _f = AppDb.I.getAllHikes());

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset database'),
        content: const Text('Delete ALL hikes?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes')),
        ],
      ),
    );
    if (ok == true) {
      await AppDb.I.reset();
      await _reload();
    }
  }

  Future<void> _deleteOne(Hike h) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete hike'),
        content: Text('Delete "${h.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await AppDb.I.deleteHike(h.id!);
      await _reload();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deleted "${h.name}"')));
      }
    }
  }

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Hikes'),
        actions: [IconButton(onPressed: _reset, icon: const Icon(Icons.delete_forever))],
      ),
      body: FutureBuilder<List<Hike>>(
        future: _f,
        builder: (c, s) {
          if (s.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) {
            return Center(child: Text('Error: ${s.error}'));
          }
          final items = s.data ?? [];
          if (items.isEmpty) {
            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView(children: const [
                SizedBox(height: 200),
                Center(child: Text('No hikes')),
              ]),
            );
          }
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 0),
              itemBuilder: (_, i) {
                final h = items[i];
                final subtitle =
                    '${h.location} • ${DateFormat('dd/MM/yyyy').format(h.date)} • ${h.lengthKm} km • ${h.difficulty} • Parking: ${h.parking ? 'Yes' : 'No'}';
                return ListTile(
                  title: Text(h.name),
                  subtitle: Text(subtitle),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton.icon(
                        onPressed: () async {
                          final ok = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(builder: (_) => AddHikePage(editing: h)),
                          );
                          if (ok == true) await _reload();
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () => _deleteOne(h),
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: const Text('Delete', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                  onTap: () async {
                    final ok = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(builder: (_) => AddHikePage(editing: h)),
                    );
                    if (ok == true) await _reload();
                  },
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ok = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const AddHikePage()),
          );
          if (ok == true) await _reload();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
