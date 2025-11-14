import 'package:flutter/material.dart';
import '../data/app_db.dart';
import '../models/hike.dart';

class HikeListViewModel extends ChangeNotifier {
  final AppDb _db = AppDb.I;
  List<Hike> _hikes = [];
  List<Hike> get hikes => _hikes;

  bool _isLoading = false;
  bool get isLoading => _isLoading;


  String _searchTerm = '';
  String get searchTerm => _searchTerm;
  bool _isAdvancedSearch = false;
  bool get isAdvancedSearch => _isAdvancedSearch;


  String? searchName;
  String? searchLocation;
  double? searchMinLen;
  double? searchMaxLen;
  DateTime? searchFromDate;
  DateTime? searchToDate;

  HikeListViewModel() {
    loadHikes();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }


  Future<void> loadHikes() async {
    _setLoading(true);
    _isAdvancedSearch = false;
    _searchTerm = '';
    _hikes = await _db.getAllHikes();
    _setLoading(false);
  }

  Future<void> deleteHike(int id) async {
    await _db.deleteHike(id);

    if (_isAdvancedSearch || _searchTerm.isNotEmpty) {
      await performSearch();
    } else {
      await loadHikes();
    }
  }


  Future<void> resetDatabase() async {
    await _db.deleteAllHikes();
    await loadHikes();
  }


  Future<void> searchHikes(String query) async {
    _setLoading(true);
    _searchTerm = query;
    _isAdvancedSearch = false;
    if (query.isEmpty) {
      _hikes = await _db.getAllHikes();
    } else {
      _hikes = await _db.searchHikes(query);
    }
    _setLoading(false);
  }


  Future<void> performAdvancedSearch() async {
    _setLoading(true);
    _isAdvancedSearch = true;
    _searchTerm = '';
    _hikes = await _db.searchAdvanced(
      name: searchName,
      location: searchLocation,
      minLen: searchMinLen,
      maxLen: searchMaxLen,
      from: searchFromDate,
      to: searchToDate,
    );
    _setLoading(false);
  }


  Future<void> performSearch() async {
    if (_isAdvancedSearch) {
      await performAdvancedSearch();
    } else if (_searchTerm.isNotEmpty) {
      await searchHikes(_searchTerm);
    } else {
      await loadHikes();
    }
  }


  void clearAdvancedSearchCriteria() {
    searchName = null;
    searchLocation = null;
    searchMinLen = null;
    searchMaxLen = null;
    searchFromDate = null;
    searchToDate = null;
    _isAdvancedSearch = false;
    notifyListeners();
  }
}