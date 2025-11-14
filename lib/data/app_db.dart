import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/hike.dart';
import '../models/observation.dart';

class AppDb {
  AppDb._();
  static final AppDb I = AppDb._();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();
    final path = join(dbDir, 'hike.db');

    _db = await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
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
      group_size INTEGER,
      notes TEXT,      
      terrain TEXT     
    );
    ''');


    await d.execute('''
    CREATE TABLE observations(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      hikeId INTEGER NOT NULL,
      observation TEXT NOT NULL,
      time TEXT NOT NULL,
      comments TEXT,
      FOREIGN KEY (hikeId) REFERENCES hikes (id) ON DELETE CASCADE
    );
    ''');
  }


  Future<void> _onUpgrade(Database d, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {

      try {
        await d.execute('ALTER TABLE hikes ADD COLUMN notes TEXT;');
        await d.execute('ALTER TABLE hikes ADD COLUMN terrain TEXT;');
      } catch (e) {

      }


      await d.execute('''
      CREATE TABLE IF NOT EXISTS observations(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hikeId INTEGER NOT NULL,
        observation TEXT NOT NULL,
        time TEXT NOT NULL,
        comments TEXT,
        FOREIGN KEY (hikeId) REFERENCES hikes (id) ON DELETE CASCADE
      );
      ''');
    }
  }




  Future<int> insertHike(Hike h) async => (await db).insert('hikes', h.toMap());

  Future<List<Hike>> getAllHikes() async {
    final rows = await (await db).query('hikes', orderBy: 'date DESC');
    return rows.map(Hike.fromMap).toList();
  }

  Future<Hike?> getHikeById(int hikeId) async {
    final rows = await (await db).query('hikes', where: 'id = ?', whereArgs: [hikeId]);
    if (rows.isNotEmpty) {
      return Hike.fromMap(rows.first);
    }
    return null;
  }

  Future<int> updateHike(Hike h) async =>
      (await db).update('hikes', h.toMap(), where: 'id=?', whereArgs: [h.id]);

  Future<int> deleteHike(int id) async =>
      (await db).delete('hikes', where: 'id=?', whereArgs: [id]);


  Future<void> deleteAllHikes() async {

    await (await db).delete('hikes');
  }


  Future<List<Hike>> searchHikes(String q) async {
    final rows = await (await db).query(
        'hikes',
        where: 'name LIKE ? OR location LIKE ?',
        whereArgs: ['%$q%', '%$q%'],
        orderBy: 'name ASC');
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
    // Xử lý Date (lưu dưới dạng TEXT ISO 8601 String)
    if (from != null) { cond.add('date >= ?'); args.add(from.toIso8601String().split('T').first); }
    if (to != null) { cond.add('date <= ?'); args.add(to.toIso8601String().split('T').first); }

    final rows = await (await db).query(
      'hikes',
      where: cond.isEmpty ? null : cond.join(' AND '),
      whereArgs: cond.isEmpty ? null : args,
      orderBy: 'date DESC',
    );
    return rows.map(Hike.fromMap).toList();
  }



  Future<int> insertObservation(Observation o) async =>
      (await db).insert('observations', o.toMap());

  Future<int> updateObservation(Observation o) async =>
      (await db).update('observations', o.toMap(), where: 'id=?', whereArgs: [o.id]);

  Future<int> deleteObservation(int obsId) async =>
      (await db).delete('observations', where: 'id=?', whereArgs: [obsId]);

  Future<List<Observation>> getObservationsForHike(int hikeId) async {
    final rows = await (await db).query(
      'observations',
      where: 'hikeId = ?',
      whereArgs: [hikeId],
      orderBy: 'time DESC',
    );
    return rows.map(Observation.fromMap).toList();
  }
}