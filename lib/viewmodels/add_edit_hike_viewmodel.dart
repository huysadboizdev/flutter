import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/app_db.dart';
import '../models/hike.dart';

class AddHikeViewModel extends ChangeNotifier {
  final AppDb _db = AppDb.I;
  final Hike? initialHike;

  // State for the form
  String name = '';
  String location = '';
  DateTime? date;
  bool parking = false;
  double lengthKm = 0.0;
  String difficulty = 'Easy'; // Default value
  String description = '';
  String notes = '';
  String terrain = '';

  // Existing fields from AppDb
  String? weather;
  int? groupSize;

  AddHikeViewModel({this.initialHike}) {
    if (initialHike != null) {
      // Load initial data for edit mode
      name = initialHike!.name;
      location = initialHike!.location;
      try {
        date = DateFormat('yyyy-MM-dd').parse(initialHike!.date);
      } catch (e) {
        // Handle parse error if date format is incorrect
        date = null;
      }
      parking = initialHike!.parking == 1;
      lengthKm = initialHike!.lengthKm;
      difficulty = initialHike!.difficulty;
      description = initialHike!.description ?? '';
      notes = initialHike!.notes ?? '';
      terrain = initialHike!.terrain ?? '';
      weather = initialHike!.weather;
      groupSize = initialHike!.groupSize;
    }
  }

  // List of options
  final List<String> difficultyOptions = ['Easy', 'Moderate', 'Hard', 'Expert'];
  final List<String> terrainOptions = ['Mountain', 'Forest', 'Coastal', 'Desert', 'Urban'];

  // Update state and notify View
  void updateName(String val) {
    name = val;
    notifyListeners();
  }

  void updateLocation(String val) {
    location = val;
    notifyListeners();
  }

  void updateDate(DateTime newDate) {
    date = newDate;
    notifyListeners();
  }

  void updateParking(bool val) {
    parking = val;
    notifyListeners();
  }

  void updateLength(String val) {
    lengthKm = double.tryParse(val) ?? 0.0;
    notifyListeners();
  }

  void updateDifficulty(String val) {
    difficulty = val;
    notifyListeners();
  }

  void updateDescription(String val) {
    description = val;
    notifyListeners();
  }

  void updateNotes(String val) {
    notes = val;
    notifyListeners();
  }

  void updateTerrain(String val) {
    terrain = val;
    notifyListeners();
  }

  // (a) Validate required fields
  Map<String, String?> validate() {
    final errors = <String, String?>{};
    if (name.trim().isEmpty) errors['name'] = 'Hike name is required.';
    if (location.trim().isEmpty) errors['location'] = 'Location is required.';
    if (date == null) errors['date'] = 'Date is required.';
    if (lengthKm <= 0) errors['lengthKm'] = 'Length must be greater than 0.';
    if (difficulty.isEmpty) errors['difficulty'] = 'Difficulty is required.';
    // Parking is always valid as it's a boolean/radio field
    return errors;
  }

  // Save or Update Hike
  Future<int?> saveHike() async {
    if (validate().isNotEmpty) {
      return null; // Do not save if validation fails
    }

    final newHike = Hike(
      id: initialHike?.id, // Keep ID if editing
      name: name.trim(),
      location: location.trim(),
      date: DateFormat('yyyy-MM-dd').format(date!), // Format date
      parking: parking ? 1 : 0,
      lengthKm: lengthKm,
      difficulty: difficulty,
      description: description.trim(),
      notes: notes.trim(),
      terrain: terrain.trim(),
      weather: weather,
      groupSize: groupSize,
    );

    if (newHike.id == null) {
      // Insert new
      return await _db.insertHike(newHike);
    } else {
      // Update existing
      await _db.updateHike(newHike);
      return newHike.id;
    }
  }
}