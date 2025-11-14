import 'package:flutter/material.dart';
import '../data/app_db.dart';
import '../models/hike.dart';
import '../models/observation.dart';

class HikeDetailViewModel extends ChangeNotifier {
  final AppDb _db = AppDb.I;
  final int hikeId;

  Hike? _hike;
  Hike? get hike => _hike;

  List<Observation> _observations = [];
  List<Observation> get observations => _observations;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  HikeDetailViewModel({required this.hikeId}) {
    loadData();
  }

  Future<void> loadData() async {
    _setLoading(true);

    _hike = await _db.getHikeById(hikeId);
    _observations = await _db.getObservationsForHike(hikeId);
    _setLoading(false);
  }


  Future<void> addObservation(String observation, String? comments) async {
    final newObs = Observation(
      hikeId: hikeId,
      observation: observation,
      time: DateTime.now(),
      comments: comments,
    );
    await _db.insertObservation(newObs);
    await loadData();
  }


  Future<void> updateObservation(Observation observation) async {
    await _db.updateObservation(observation);
    await loadData(); // Tải lại danh sách
  }

  // (c) Xóa Observation
  Future<void> deleteObservation(int obsId) async {
    await _db.deleteObservation(obsId);
    await loadData(); // Tải lại danh sách
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}