import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/hike.dart';
import '../viewmodels/add_edit_hike_viewmodel.dart';


class AddEditHikePage extends StatelessWidget {
  final Hike? hike;
  const AddEditHikePage({super.key, this.hike});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AddHikeViewModel(initialHike: hike),
      child: Consumer<AddHikeViewModel>(
        builder: (context, vm, child) {
          final isEditing = vm.initialHike != null;
          return Scaffold(
            appBar: AppBar(
              title: Text(isEditing ? 'Edit Hike Details' : 'Add New Hike'),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [

                  _buildTextField(
                    context,
                    label: 'Hike Name (Required)',
                    initialValue: vm.name,
                    onChanged: vm.updateName,
                    errorText: vm.validate()['name'],
                  ),
                  _buildTextField(
                    context,
                    label: 'Location (Required)',
                    initialValue: vm.location,
                    onChanged: vm.updateLocation,
                    errorText: vm.validate()['location'],
                  ),

                  // Date Picker (Required)
                  ListTile(
                    title: Text('Date: ${vm.date != null ? DateFormat('dd/MM/yyyy').format(vm.date!) : 'Select Date (Required)'}'),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: vm.date ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (pickedDate != null) {
                        vm.updateDate(pickedDate);
                      }
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (vm.validate()['date'] != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 15.0),
                      child: Text(vm.validate()['date']!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                    ),


                  _buildParkingOptions(vm),


                  _buildTextField(
                    context,
                    label: 'Length (km) (Required)',
                    initialValue: vm.lengthKm > 0 ? vm.lengthKm.toString() : '',
                    keyboardType: TextInputType.number,
                    onChanged: vm.updateLength,
                    errorText: vm.validate()['lengthKm'],
                  ),


                  _buildDifficultyDropdown(context, vm),

                  const Divider(height: 30),
                  const Text('Optional Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),




                  _buildTextField(
                    context,
                    label: 'Description',
                    initialValue: vm.description,
                    onChanged: vm.updateDescription,
                    maxLines: 3,
                  ),


                  _buildTextField(
                    context,
                    label: 'Personal Notes (Optional)',
                    initialValue: vm.notes,
                    onChanged: vm.updateNotes,
                  ),


                  _buildTerrainDropdown(context, vm),


                  _buildTextField(
                    context,
                    label: 'Weather',
                    initialValue: vm.weather,
                    onChanged: (val) => vm.weather = val,
                  ),

                  // Group Size (Optional)
                  _buildTextField(
                    context,
                    label: 'Group Size',
                    initialValue: vm.groupSize?.toString(),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => vm.groupSize = int.tryParse(val),
                  ),

                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    onPressed: () => _confirmAndSave(context, vm, isEditing),
                    icon: Icon(isEditing ? Icons.save : Icons.check),
                    label: Text(isEditing ? 'UPDATE HIKE' : 'CREATE HIKE'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(
      BuildContext context, {
        required String label,
        String? initialValue,
        required ValueChanged<String> onChanged,
        TextInputType keyboardType = TextInputType.text,
        int maxLines = 1,
        String? errorText,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: TextEditingController(text: initialValue)
          ..selection = TextSelection.collapsed(offset: initialValue?.length ?? 0),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          errorText: errorText,
        ),
        keyboardType: keyboardType,
        maxLines: maxLines,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildParkingOptions(AddHikeViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Parking Available (Required):', style: TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: [
            Expanded(
              child: RadioListTile<bool>(
                title: const Text('Yes'),
                value: true,
                groupValue: vm.parking,
                onChanged: (val) => vm.updateParking(val!),
              ),
            ),
            Expanded(
              child: RadioListTile<bool>(
                title: const Text('No'),
                value: false,
                groupValue: vm.parking,
                onChanged: (val) => vm.updateParking(val!),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDifficultyDropdown(BuildContext context, AddHikeViewModel vm) {
    return DropdownButtonFormField<String>(
      value: vm.difficulty,
      decoration: const InputDecoration(
        labelText: 'Difficulty Level (Required)',
        border: OutlineInputBorder(),
      ),
      items: vm.difficultyOptions
          .map((level) => DropdownMenuItem(value: level, child: Text(level)))
          .toList(),
      onChanged: (val) => vm.updateDifficulty(val!),
    );
  }

  Widget _buildTerrainDropdown(BuildContext context, AddHikeViewModel vm) {
    return DropdownButtonFormField<String>(
      value: vm.terrain.isNotEmpty ? vm.terrain : null,
      decoration: const InputDecoration(
        labelText: 'Terrain Type (Optional)',
        border: OutlineInputBorder(),
      ),
      items: vm.terrainOptions
          .map((terrain) => DropdownMenuItem(value: terrain, child: Text(terrain)))
          .toList(),
      onChanged: (val) => vm.updateTerrain(val ?? ''),
      hint: const Text('Select terrain type'),
    );
  }


  void _confirmAndSave(BuildContext context, AddHikeViewModel vm, bool isEditing) {
    final errors = vm.validate();
    if (errors.isNotEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields.')),
      );

      vm.notifyListeners();
      return;
    }


    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEditing ? 'Confirm Update' : 'Confirm New Hike'),
        content: _buildConfirmationContent(vm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Edit')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await vm.saveHike();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(isEditing ? 'Hike successfully updated!' : 'Hike successfully added!')),
              );

              Navigator.pop(context);
            },
            child: Text(isEditing ? 'Update' : 'Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationContent(AddHikeViewModel vm) {
    return SingleChildScrollView(
      child: ListBody(
        children: <Widget>[
          _buildDetailRow('Name:', vm.name),
          _buildDetailRow('Location:', vm.location),
          _buildDetailRow('Date:', DateFormat('dd/MM/yyyy').format(vm.date!)),
          _buildDetailRow('Parking:', vm.parking ? 'Yes' : 'No'),
          _buildDetailRow('Length:', '${vm.lengthKm} km'),
          _buildDetailRow('Difficulty:', vm.difficulty),
          _buildDetailRow('Description:', vm.description.isEmpty ? 'None' : vm.description, boldValue: false),
          _buildDetailRow('Notes:', vm.notes.isEmpty ? 'None' : vm.notes, boldValue: false),
          _buildDetailRow('Terrain:', vm.terrain.isEmpty ? 'Not Specified' : vm.terrain),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool boldValue = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              style: TextStyle(fontWeight: boldValue ? FontWeight.normal : FontWeight.normal),
            ),
          ),
        ],
      ),
    );
  }
}