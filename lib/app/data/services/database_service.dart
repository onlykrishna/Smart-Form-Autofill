import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';
import '../models/address_model.dart';
import '../models/form_history_model.dart';

class DatabaseService extends GetxService {
  static DatabaseService get to => Get.find();

  Database? _db;
  static const String _dbName = 'smart_autofill.db';
  static const int _dbVersion = 1;

  // ─── Table names ────────────────────────────────────────────────────────────
  static const String tableUsers = 'users';
  static const String tableAddresses = 'addresses';
  static const String tableFormHistory = 'form_history';
  static const String tableSettings = 'settings';

  Future<DatabaseService> init() async {
    _db = await _openDatabase();
    if (kDebugMode) debugPrint('[DB] Initialized at ${_db!.path}');
    return this;
  }

  Database get db {
    assert(_db != null, 'DatabaseService not initialized. Call init() first.');
    return _db!;
  }

  // ─── Open / Create ───────────────────────────────────────────────────────
  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createTables,
      onUpgrade: _onUpgrade,
      onOpen: (db) => db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableUsers (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name  TEXT    NOT NULL,
        last_name   TEXT    NOT NULL,
        full_name   TEXT    NOT NULL,
        email       TEXT    NOT NULL,
        phone       TEXT    DEFAULT '',
        occupation  TEXT    DEFAULT '',
        organization TEXT   DEFAULT '',
        created_at  TEXT    NOT NULL,
        updated_at  TEXT    NOT NULL,
        usage_count INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableAddresses (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id       INTEGER,
        address_line1 TEXT NOT NULL,
        address_line2 TEXT DEFAULT '',
        city          TEXT NOT NULL,
        state         TEXT NOT NULL,
        postal_code   TEXT NOT NULL,
        country       TEXT NOT NULL,
        address_type  TEXT DEFAULT 'home',
        created_at    TEXT NOT NULL,
        updated_at    TEXT NOT NULL,
        usage_count   INTEGER DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES $tableUsers(id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableFormHistory (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        field_name  TEXT    NOT NULL,
        field_value TEXT    NOT NULL,
        field_type  TEXT    DEFAULT 'text',
        usage_count INTEGER DEFAULT 1,
        last_used   TEXT    NOT NULL,
        UNIQUE(field_name, field_value)
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableSettings (
        id    INTEGER PRIMARY KEY AUTOINCREMENT,
        key   TEXT UNIQUE NOT NULL,
        value TEXT NOT NULL
      )
    ''');

    // Create indexes for fast lookups
    await db.execute(
        'CREATE INDEX idx_history_field ON $tableFormHistory(field_name)');
    await db.execute(
        'CREATE INDEX idx_history_usage ON $tableFormHistory(usage_count DESC)');
    await db.execute(
        'CREATE INDEX idx_users_email ON $tableUsers(email)');

    // Seed default settings
    await _seedSettings(db);
    // Seed sample data
    await _seedSampleData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future migration logic goes here
    if (kDebugMode) debugPrint('[DB] Upgrading from v$oldVersion to v$newVersion');
  }

  Future<void> _seedSettings(Database db) async {
    final defaults = {
      'autofill_enabled': 'true',
      'auto_save': 'true',
      'encrypt_sensitive': 'false',
      'suggestion_limit': '5',
      'rank_by_frequency': 'true',
      'rank_by_recency': 'true',
    };
    for (final entry in defaults.entries) {
      await db.insert(tableSettings, {'key': entry.key, 'value': entry.value},
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  Future<void> _seedSampleData(Database db) async {
    final now = DateTime.now().toIso8601String();

    // Sample users
    final users = [
      {
        'first_name': 'Akshay', 'last_name': 'Sharma', 'full_name': 'Akshay Sharma',
        'email': 'akshay@gmail.com', 'phone': '+91 98765 43210',
        'occupation': 'Software Engineer', 'organization': 'TechCorp',
        'created_at': now, 'updated_at': now, 'usage_count': 12,
      },
      {
        'first_name': 'Priya', 'last_name': 'Verma', 'full_name': 'Priya Verma',
        'email': 'priya.verma@outlook.com', 'phone': '+91 87654 32109',
        'occupation': 'Product Manager', 'organization': 'StartupXYZ',
        'created_at': now, 'updated_at': now, 'usage_count': 8,
      },
      {
        'first_name': 'Rahul', 'last_name': 'Singh', 'full_name': 'Rahul Singh',
        'email': 'rahul.s@company.in', 'phone': '+91 76543 21098',
        'occupation': 'UI Designer', 'organization': 'CreativeStudio',
        'created_at': now, 'updated_at': now, 'usage_count': 4,
      },
    ];
    for (final u in users) {
      await db.insert(tableUsers, u,
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    // Sample addresses
    await db.insert(tableAddresses, {
      'user_id': 1, 'address_line1': '42, MG Road',
      'address_line2': 'Near Bus Stand', 'city': 'Amritsar',
      'state': 'Punjab', 'postal_code': '143001', 'country': 'India',
      'address_type': 'home', 'created_at': now, 'updated_at': now, 'usage_count': 5,
    });

    // Sample form history
    final historyEntries = [
      ('first_name', 'Akshay', 12), ('first_name', 'Priya', 8),
      ('first_name', 'Rahul', 4), ('first_name', 'Arjun', 2),
      ('last_name', 'Sharma', 10), ('last_name', 'Verma', 7),
      ('last_name', 'Singh', 5), ('last_name', 'Kumar', 3),
      ('email', 'akshay@gmail.com', 12), ('email', 'priya.verma@outlook.com', 8),
      ('email', 'rahul.s@company.in', 4),
      ('phone', '+91 98765 43210', 12), ('phone', '+91 87654 32109', 8),
      ('city', 'Amritsar', 9), ('city', 'Delhi', 6),
      ('city', 'Chandigarh', 4), ('city', 'Ludhiana', 2),
      ('state', 'Punjab', 11), ('state', 'Delhi', 5),
      ('state', 'Haryana', 3),
      ('country', 'India', 15), ('country', 'United States', 3),
      ('occupation', 'Software Engineer', 8),
      ('occupation', 'Product Manager', 5),
      ('occupation', 'UI Designer', 3),
    ];
    for (final (field, value, count) in historyEntries) {
      await db.insert(tableFormHistory, {
        'field_name': field, 'field_value': value,
        'field_type': 'text', 'usage_count': count, 'last_used': now,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  // ─── USERS ───────────────────────────────────────────────────────────────
  Future<int> insertUser(UserModel user) async {
    return db.insert(tableUsers, user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<UserModel>> getAllUsers() async {
    final maps = await db.query(tableUsers,
        orderBy: 'usage_count DESC, updated_at DESC');
    return maps.map(UserModel.fromMap).toList();
  }

  Future<UserModel?> getUserById(int id) async {
    final maps =
        await db.query(tableUsers, where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<int> updateUser(UserModel user) async {
    return db.update(tableUsers, user.toMap(),
        where: 'id = ?', whereArgs: [user.id]);
  }

  Future<int> deleteUser(int id) async {
    return db.delete(tableUsers, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> incrementUserUsage(int id) async {
    await db.rawUpdate(
        'UPDATE $tableUsers SET usage_count = usage_count + 1, '
        'updated_at = ? WHERE id = ?',
        [DateTime.now().toIso8601String(), id]);
  }

  Future<List<UserModel>> searchUsers(String query) async {
    final q = '%${query.toLowerCase()}%';
    final maps = await db.query(
      tableUsers,
      where:
          'LOWER(full_name) LIKE ? OR LOWER(email) LIKE ? OR phone LIKE ?',
      whereArgs: [q, q, q],
      orderBy: 'usage_count DESC',
    );
    return maps.map(UserModel.fromMap).toList();
  }

  // ─── ADDRESSES ───────────────────────────────────────────────────────────
  Future<int> insertAddress(AddressModel address) async {
    return db.insert(tableAddresses, address.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<AddressModel>> getAllAddresses() async {
    final maps = await db.query(tableAddresses,
        orderBy: 'usage_count DESC, updated_at DESC');
    return maps.map(AddressModel.fromMap).toList();
  }

  Future<List<AddressModel>> getAddressesByUser(int userId) async {
    final maps = await db.query(tableAddresses,
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'usage_count DESC');
    return maps.map(AddressModel.fromMap).toList();
  }

  Future<int> updateAddress(AddressModel address) async {
    return db.update(tableAddresses, address.toMap(),
        where: 'id = ?', whereArgs: [address.id]);
  }

  Future<int> deleteAddress(int id) async {
    return db.delete(tableAddresses, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> incrementAddressUsage(int id) async {
    await db.rawUpdate(
        'UPDATE $tableAddresses SET usage_count = usage_count + 1 WHERE id = ?',
        [id]);
  }

  // ─── FORM HISTORY / SUGGESTIONS ─────────────────────────────────────────

  /// Upsert a field value — increments count if exists, inserts if new.
  Future<void> insertOrUpdateFormHistory(FormHistoryModel history) async {
    final existing = await db.query(
      tableFormHistory,
      where: 'field_name = ? AND field_value = ?',
      whereArgs: [history.fieldName, history.fieldValue],
    );

    if (existing.isNotEmpty) {
      await db.rawUpdate(
          'UPDATE $tableFormHistory SET usage_count = usage_count + 1, '
          'last_used = ? WHERE field_name = ? AND field_value = ?',
          [
            DateTime.now().toIso8601String(),
            history.fieldName,
            history.fieldValue,
          ]);
    } else {
      await db.insert(tableFormHistory, history.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  /// Get ranked suggestions for a field, filtered by query prefix.
  /// Ranked by: usage_count DESC, then last_used DESC (recency).
  Future<List<FormHistoryModel>> getFieldSuggestions(
    String fieldName,
    String query, {
    int limit = 5,
  }) async {
    final q = '%${query.toLowerCase()}%';
    final maps = await db.query(
      tableFormHistory,
      where: 'field_name = ? AND LOWER(field_value) LIKE ?',
      whereArgs: [fieldName, q],
      orderBy: 'usage_count DESC, last_used DESC',
      limit: limit,
    );
    return maps.map(FormHistoryModel.fromMap).toList();
  }

  /// Get top N recent suggestions for a field (no filter — used on focus).
  Future<List<FormHistoryModel>> getRecentSuggestions(
    String fieldName, {
    int limit = 4,
  }) async {
    final maps = await db.query(
      tableFormHistory,
      where: 'field_name = ?',
      whereArgs: [fieldName],
      orderBy: 'usage_count DESC, last_used DESC',
      limit: limit,
    );
    return maps.map(FormHistoryModel.fromMap).toList();
  }

  Future<int> deleteHistoryEntry(int id) async {
    return db.delete(tableFormHistory, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAllHistory() async {
    await db.delete(tableFormHistory);
  }

  Future<Map<String, int>> getFieldUsageStats() async {
    final maps = await db.rawQuery('''
      SELECT field_name, SUM(usage_count) as total
      FROM $tableFormHistory
      GROUP BY field_name
      ORDER BY total DESC
    ''');
    return {for (var m in maps) m['field_name'] as String: m['total'] as int};
  }

  // ─── SETTINGS ────────────────────────────────────────────────────────────
  Future<String?> getSetting(String key) async {
    final maps = await db.query(tableSettings,
        where: 'key = ?', whereArgs: [key]);
    if (maps.isEmpty) return null;
    return maps.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    await db.insert(
      tableSettings,
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, String>> getAllSettings() async {
    final maps = await db.query(tableSettings);
    return {for (var m in maps) m['key'] as String: m['value'] as String};
  }

  // ─── STATS ───────────────────────────────────────────────────────────────
  Future<Map<String, int>> getAppStats() async {
    final userCount =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM $tableUsers')) ?? 0;
    final addressCount =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM $tableAddresses')) ?? 0;
    final historyCount =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM $tableFormHistory')) ?? 0;
    final totalUsage =
        Sqflite.firstIntValue(await db.rawQuery('SELECT SUM(usage_count) FROM $tableFormHistory')) ?? 0;

    return {
      'users': userCount,
      'addresses': addressCount,
      'history_entries': historyCount,
      'total_autofills': totalUsage,
    };
  }

  // ─── CLEANUP ─────────────────────────────────────────────────────────────
  Future<void> clearAllUserData() async {
    await db.delete(tableUsers);
    await db.delete(tableAddresses);
    await db.delete(tableFormHistory);
  }

  @override
  void onClose() {
    _db?.close();
    super.onClose();
  }
}
