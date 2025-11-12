import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/app_db.dart';
import '../models/hike.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _q = TextEditingController();
  final _loc = TextEditingController();
  final _min = TextEditingController();
  final _max = TextEditingController();
  DateTime? _from, _to;
  List<Hike> _results = [];

  Future<void> _simple() async {
    _results = await AppDb.I.searchByName(_q.text.trim());
    setState(() {});
  }

  Future<void> _pick(bool from) async {
    final now = DateTime.now();
    final p = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: from ? (_from ?? now) : (_to ?? now),
    );
    if (p != null) setState(() { from ? _from = p : _to = p; });
  }

  Future<void> _advanced() async {
    _results = await AppDb.I.searchAdvanced(
      name: _q.text.trim().isEmpty ? null : _q.text.trim(),
      location: _loc.text.trim().isEmpty ? null : _loc.text.trim(),
      minLen: _min.text.trim().isEmpty ? null : double.tryParse(_min.text.trim()),
      maxLen: _max.text.trim().isEmpty ? null : double.tryParse(_max.text.trim()),
      from: _from,
      to: _to,
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Hike')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _q, decoration: const InputDecoration(labelText: 'Name (prefix/contains)')),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: ElevatedButton(onPressed: _simple, child: const Text('Quick search'))),
          ]),
          const Divider(height: 32),
          TextField(controller: _loc, decoration: const InputDecoration(labelText: 'Location')),
          Row(
            children: [
              Expanded(child: TextField(controller: _min, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Min length (km)'))),
              const SizedBox(width: 12),
              Expanded(child: TextField(controller: _max, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Max length (km)'))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: OutlinedButton(onPressed: () => _pick(true), child: Text('From: ${_from == null ? '-' : DateFormat('dd/MM/yyyy').format(_from!)}'))),
              const SizedBox(width: 12),
              Expanded(child: OutlinedButton(onPressed: () => _pick(false), child: Text('To: ${_to == null ? '-' : DateFormat('dd/MM/yyyy').format(_to!)}'))),
            ],
          ),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: _advanced, child: const Text('Advanced search')),
          const SizedBox(height: 16),
          const Text('Results:'),
          const SizedBox(height: 8),
          ..._results.map((h) => ListTile(
            title: Text(h.name),
            subtitle: Text('${h.location} • ${DateFormat('dd/MM/yyyy').format(h.date)} • ${h.lengthKm} km'),
          )),
        ],
      ),
    );
  }
}
