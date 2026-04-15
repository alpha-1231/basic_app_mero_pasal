import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/business.dart';

class DatabaseService {
  static const _dbName = 'main_db.db';
  static DatabaseService? _instance;
  static Database? _database;

  DatabaseService._();

  static DatabaseService get instance {
    _instance ??= DatabaseService._();
    return _instance!;
  }

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbPath = join(docsDir.path, _dbName);

    return openDatabase(
      dbPath,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS businesses (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            category TEXT,
            sub_category TEXT,
            province TEXT,
            district TEXT,
            municipality TEXT,
            ward INTEGER,
            tole TEXT,
            address TEXT,
            full_address TEXT,
            phone TEXT,
            alt_phone TEXT,
            email TEXT,
            website TEXT,
            description TEXT,
            tags TEXT,
            photo_path TEXT,
            password TEXT,
            created_at TEXT,
            updated_at TEXT,
            status INTEGER NOT NULL DEFAULT 1,
            membership_at TEXT,
            expiry_at TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Add password and photo_path columns
          await db.execute('ALTER TABLE businesses ADD COLUMN photo_path TEXT');
          await db.execute('ALTER TABLE businesses ADD COLUMN password TEXT');
        }
      },
    );
  }

  Future<void> replaceDatabase(File newDbFile) async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final dbPath = join(docsDir.path, _dbName);

    final oldDb = File(dbPath);
    if (await oldDb.exists()) await oldDb.delete();

    await newDbFile.copy(dbPath);

    // Reopen database
    _database = await _initDatabase();
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  Future<List<Business>> searchBusinesses({
    String? query,
    String? category,
    String? province,
    String? district,
    String? status,
    String? tags,
  }) async {
    final db = await database;

    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (query != null && query.isNotEmpty) {
      final q = '%$query%';
      whereClauses.add(
        '(name LIKE ? OR phone LIKE ? OR email LIKE ? OR tags LIKE ? OR description LIKE ?)',
      );
      whereArgs.addAll([q, q, q, q, q]);
    }

    if (category != null) {
      whereClauses.add('category = ?');
      whereArgs.add(category);
    }

    if (province != null) {
      whereClauses.add('province = ?');
      whereArgs.add(province);
    }

    if (district != null) {
      whereClauses.add('district = ?');
      whereArgs.add(district);
    }

    if (status == 'active') {
      whereClauses.add('status = 1');
    } else if (status == 'inactive') {
      whereClauses.add('status = 0');
    }

    final where = whereClauses.isEmpty ? null : whereClauses.join(' AND ');

    final rows = await db.query(
      'businesses',
      where: where,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'name ASC',
    );

    return rows.map(Business.fromMap).toList();
  }

  /// Get all businesses - FIXED to return all records
  Future<List<Business>> getAllBusinesses() async {
    final db = await database;
    final rows = await db.query('businesses', orderBy: 'name ASC');
    // print('DatabaseService: Loaded ${rows.length} businesses');
    return rows.map(Business.fromMap).toList();
  }

  Future<Business?> getBusinessById(String id) async {
    final db = await database;
    final rows = await db.query(
      'businesses',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Business.fromMap(rows.first);
  }

  Future<List<String>> getDistinctCategories() async {
    final db = await database;
    final rows = await db.query(
      'businesses',
      columns: ['category'],
      where: 'category IS NOT NULL AND category != ""',
      groupBy: 'category',
      orderBy: 'category ASC',
    );
    return rows.map((r) => r['category'] as String).toList();
  }

  Future<List<String>> getDistinctProvinces() async {
    final db = await database;
    final rows = await db.query(
      'businesses',
      columns: ['province'],
      where: 'province IS NOT NULL AND province != ""',
      groupBy: 'province',
      orderBy: 'province ASC',
    );
    return rows.map((r) => r['province'] as String).toList();
  }

  Future<List<String>> getDistrictsByProvince(String province) async {
    final db = await database;
    final rows = await db.query(
      'businesses',
      columns: ['district'],
      where: 'district IS NOT NULL AND district != "" AND province = ?',
      whereArgs: [province],
      groupBy: 'district',
      orderBy: 'district ASC',
    );
    return rows.map((r) => r['district'] as String).toList();
  }

  Future<int> getBusinessCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM businesses',
    );
    return result.first['count'] as int? ?? 0;
  }

  Future<int> getActiveBusinessCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM businesses WHERE status = 1',
    );
    return result.first['count'] as int? ?? 0;
  }
}
