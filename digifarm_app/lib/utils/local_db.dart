import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/price_feed_model.dart';
import '../models/weather_model.dart';

class LocalDb {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'digifarm_cache.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE cached_prices (
            id TEXT PRIMARY KEY,
            crop_type TEXT,
            price REAL,
            source TEXT,
            county TEXT,
            recorded_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE cached_weather (
            county TEXT PRIMARY KEY,
            temp_c REAL,
            condition TEXT,
            forecast_json TEXT,
            recorded_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE sync_queue (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            action_json TEXT,
            created_at TEXT
          )
        ''');
      },
    );
  }

  /// Cache crop prices locally
  static Future<void> cachePrices(List<PriceFeedModel> prices) async {
    final db = await database;
    final batch = db.batch();
    batch.delete('cached_prices');
    for (final price in prices) {
      batch.insert('cached_prices', {
        'id': price.id,
        'crop_type': price.cropType,
        'price': price.price,
        'source': price.source,
        'county': price.county,
        'recorded_at': price.recordedAt.toIso8601String(),
      });
    }
    await batch.commit(noResult: true);
  }

  /// Get cached prices
  static Future<List<PriceFeedModel>> getCachedPrices() async {
    final db = await database;
    final rows = await db.query('cached_prices');
    return rows.map((row) => PriceFeedModel.fromJson({
      ...row,
      'id': row['id'] as String,
    })).toList();
  }

  /// Cache weather data
  static Future<void> cacheWeather(WeatherModel weather) async {
    final db = await database;
    await db.insert(
      'cached_weather',
      {
        'county': weather.county,
        'temp_c': weather.tempC,
        'condition': weather.condition,
        'forecast_json': weather.forecastJson != null
            ? jsonEncode(weather.forecastJson)
            : null,
        'recorded_at': weather.recordedAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get cached weather for a county
  static Future<WeatherModel?> getCachedWeather(String county) async {
    final db = await database;
    final rows = await db.query(
      'cached_weather',
      where: 'county = ?',
      whereArgs: [county],
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    return WeatherModel(
      id: '',
      county: row['county'] as String,
      tempC: row['temp_c'] as double,
      condition: row['condition'] as String,
      forecastJson: row['forecast_json'] != null
          ? jsonDecode(row['forecast_json'] as String)
          : null,
      recordedAt: DateTime.parse(row['recorded_at'] as String),
    );
  }

  /// Add action to offline sync queue
  static Future<void> addToSyncQueue(String actionJson) async {
    final db = await database;
    await db.insert('sync_queue', {
      'action_json': actionJson,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  /// Get all queued actions
  static Future<List<String>> getSyncQueue() async {
    final db = await database;
    final rows = await db.query('sync_queue', orderBy: 'id ASC');
    return rows.map((r) => r['action_json'] as String).toList();
  }

  /// Remove a synced action from queue
  static Future<void> removeFromSyncQueue(String actionJson) async {
    final db = await database;
    await db.delete(
      'sync_queue',
      where: 'action_json = ?',
      whereArgs: [actionJson],
    );
  }
}
