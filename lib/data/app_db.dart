import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/hike.dart';

class AppDb {
  AppDb._();
  static final AppDb I = AppDb._();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();      // ✅ từ sqflite
    final path = join(dbDir, 'hike.db');         // ✅ từ package:path
    _db = await openDatabase(path, version: 1, onCreate: _onCreate);
    return _db!;
  }

  Future<void> _onCreate(Database d, int v) async {
    await d.execute('''
    CREATE TABLE hikes(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      location TEXT NOT NULL,
      date TEXT NOT NULL,
      parking INTEGER NOT NULL,
      length_km REAL NOT NULL,
      difficulty TEXT NOT NULL,
      description TEXT,
      weather TEXT,
      group_size INTEGER
    );
    ''');
  }

  Future<int> insertHike(Hike h) async => (await db).insert('hikes', h.toMap());
  Future<List<Hike>> getAllHikes() async {
    final rows = await (await db).query('hikes', orderBy: 'date DESC');
    return rows.map(Hike.fromMap).toList();
  }
  Future<int> updateHike(Hike h) async =>
      (await db).update('hikes', h.toMap(), where: 'id=?', whereArgs: [h.id]);
  Future<int> deleteHike(int id) async =>
      (await db).delete('hikes', where: 'id=?', whereArgs: [id]);
  Future<void> reset() async => (await db).delete('hikes');

  Future<List<Hike>> searchByName(String q) async {
    final rows = await (await db).query(
        'hikes', where: 'name LIKE ?', whereArgs: ['%$q%'], orderBy: 'name ASC');
    return rows.map(Hike.fromMap).toList();
  }

  Future<List<Hike>> searchAdvanced({
    String? name, String? location, double? minLen, double? maxLen,
    DateTime? from, DateTime? to,
  }) async {
    final cond = <String>[];
    final args = <Object?>[];
    if (name?.isNotEmpty == true) { cond.add('name LIKE ?'); args.add('%$name%'); }
    if (location?.isNotEmpty == true) { cond.add('location LIKE ?'); args.add('%$location%'); }
    if (minLen != null) { cond.add('length_km >= ?'); args.add(minLen); }
    if (maxLen != null) { cond.add('length_km <= ?'); args.add(maxLen); }
    if (from != null) { cond.add('date >= ?'); args.add(from.toIso8601String()); }
    if (to != null) { cond.add('date <= ?'); args.add(to.toIso8601String()); }
    final rows = await (await db).query(
      'hikes',
      where: cond.isEmpty ? null : cond.join(' AND '),
      whereArgs: cond.isEmpty ? null : args,
      orderBy: 'date DESC',
    );
    return rows.map(Hike.fromMap).toList();
  }
}
