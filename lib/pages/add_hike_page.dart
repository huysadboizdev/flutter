import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/app_db.dart';
import '../models/hike.dart';

class AddHikePage extends StatefulWidget {
  final Hike? editing;
  const AddHikePage({super.key, this.editing});

  @override
  State<AddHikePage> createState() => _AddHikePageState();
}

class _AddHikePageState extends State<AddHikePage> {
  final _f = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _loc = TextEditingController();
  final _dateTxt = TextEditingController();
  final _length = TextEditingController();
  final _desc = TextEditingController();
  final _weather = TextEditingController();
  final _group = TextEditingController();

  String _difficulty = 'Easy';
  bool _parking = true;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.editing != null) {
      final h = widget.editing!;
      _name.text = h.name;
      _loc.text = h.location;
      _date = h.date;
      _dateTxt.text = DateFormat('dd/MM/yyyy').format(_date);
      _parking = h.parking;
      _length.text = h.lengthKm.toString();
      _difficulty = h.difficulty;
      _desc.text = h.description ?? '';
      _weather.text = h.weather ?? '';
      _group.text = (h.groupSize ?? '').toString();
    } else {
      _dateTxt.text = DateFormat('dd/MM/yyyy').format(_date);
    }
  }

  Future<void> _pickDate() async {
    final p = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: _date,
    );
    if (p != null) {
      setState(() {
        _date = p;
        _dateTxt.text = DateFormat('dd/MM/yyyy').format(p);
      });
    }
  }

  Future<void> _save() async {
    if (!_f.currentState!.validate()) return;

    final h = Hike(
      id: widget.editing?.id,
      name: _name.text.trim(),
      location: _loc.text.trim(),
      date: _date,
      parking: _parking,
      lengthKm: double.parse(_length.text.trim()),
      difficulty: _difficulty,
      description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
      weather: _weather.text.trim().isEmpty ? null : _weather.text.trim(),
      groupSize: _group.text.trim().isEmpty ? null : int.parse(_group.text.trim()),
    );

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm details'),
        content: SingleChildScrollView(
          child: Text(
            'Name: ${h.name}\n'
                'Location: ${h.location}\n'
                'Date: ${DateFormat('dd/MM/yyyy').format(h.date)}\n'
                'Parking: ${h.parking ? 'Yes' : 'No'}\n'
                'Length: ${h.lengthKm} km\n'
                'Difficulty: ${h.difficulty}\n'
                'Description: ${h.description ?? ''}\n'
                'Weather: ${h.weather ?? ''}\n'
                'Group size: ${h.groupSize ?? ''}',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Edit')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('OK')),
        ],
      ),
    );

    if (confirm != true) return;

    if (widget.editing == null) {
      await AppDb.I.insertHike(h);
    } else {
      await AppDb.I.updateHike(h);
    }
    if (context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.editing == null ? 'Add Hike' : 'Edit Hike')),
      body: Form(
        key: _f,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name of hike *'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: _loc,
              decoration: const InputDecoration(labelText: 'Location *'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: _dateTxt,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Date of the hike *'),
              onTap: _pickDate,
            ),
            DropdownButtonFormField<bool>(
              value: _parking,
              decoration: const InputDecoration(labelText: 'Parking available *'),
              items: const [
                DropdownMenuItem(value: true, child: Text('Yes')),
                DropdownMenuItem(value: false, child: Text('No')),
              ],
              onChanged: (v) => setState(() => _parking = v ?? true),
            ),
            TextFormField(
              controller: _length,
              decoration: const InputDecoration(labelText: 'Length (km) *'),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Required';
                final x = double.tryParse(v);
                if (x == null || x <= 0) return 'Invalid';
                return null;
              },
            ),
            DropdownButtonFormField<String>(
              value: _difficulty,
              decoration: const InputDecoration(labelText: 'Level of difficulty *'),
              items: const [
                DropdownMenuItem(value: 'Easy', child: Text('Easy')),
                DropdownMenuItem(value: 'Moderate', child: Text('Moderate')),
                DropdownMenuItem(value: 'Hard', child: Text('Hard')),
              ],
              onChanged: (v) => setState(() => _difficulty = v ?? 'Easy'),
            ),
            TextFormField(
              controller: _desc,
              decoration: const InputDecoration(labelText: 'Description (optional)'),
              maxLines: 3,
            ),
            TextFormField(
              controller: _weather,
              decoration: const InputDecoration(labelText: 'Expected weather (optional)'),
            ),
            TextFormField(
              controller: _group,
              decoration: const InputDecoration(labelText: 'Group size (optional)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
