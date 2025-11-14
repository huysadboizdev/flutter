import 'package:flutter/material.dart';
import '../models/observation.dart';

class AddEditObservationModal extends StatefulWidget {
  final int hikeId;
  final Observation? observation; // Null if adding new
  final Function(String observation, String? comments) onSave;

  const AddEditObservationModal({
    super.key,
    required this.hikeId,
    this.observation,
    required this.onSave,
  });

  @override
  State<AddEditObservationModal> createState() => _AddEditObservationModalState();
}

class _AddEditObservationModalState extends State<AddEditObservationModal> {
  final _formKey = GlobalKey<FormState>();
  late String _observationText;
  late String? _commentsText;
  late TextEditingController _observationController;
  late TextEditingController _commentsController;

  @override
  void initState() {
    super.initState();
    _observationText = widget.observation?.observation ?? '';
    _commentsText = widget.observation?.comments;
    _observationController = TextEditingController(text: _observationText);
    _commentsController = TextEditingController(text: _commentsText);
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();


      widget.onSave(_observationText, _commentsText);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.observation != null;
    return Padding(
      padding: EdgeInsets.only(
        top: 24,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Edit Observation' : 'Add New Observation',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const Divider(),

              // Observation (Required Field)
              TextFormField(
                controller: _observationController,
                decoration: const InputDecoration(
                  labelText: 'Observation (Required)',
                  hintText: 'e.g., Spotted an eagle; Trail was slippery',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Observation cannot be empty.';
                  }
                  return null;
                },
                onSaved: (value) => _observationText = value!,
              ),

              const SizedBox(height: 16),


              TextFormField(
                controller: _commentsController,
                decoration: const InputDecoration(
                  labelText: 'Additional Comments (Optional)',
                  hintText: 'Detailed information about the sighting...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onSaved: (value) => _commentsText = value?.trim().isEmpty == true ? null : value,
              ),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                child: Text(isEditing ? 'SAVE UPDATE' : 'ADD OBSERVATION'),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}