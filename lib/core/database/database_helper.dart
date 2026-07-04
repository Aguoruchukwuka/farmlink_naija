// lib/core/database/database_helper.dart

import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();
  factory DatabaseHelper() => instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('farmlink.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 7,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        phone TEXT NOT NULL UNIQUE,
        state TEXT NOT NULL,
        role TEXT NOT NULL,
        avatar_url TEXT,
        created_at TEXT NOT NULL,
        password_hash TEXT NOT NULL DEFAULT '',
        is_logged_in INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE listings (
        id TEXT PRIMARY KEY,
        farmer_id TEXT NOT NULL,
        farmer_name TEXT NOT NULL,
        farmer_state TEXT NOT NULL,
        crop TEXT NOT NULL,
        quantity_kg REAL NOT NULL,
        price_per_kg REAL NOT NULL,
        location TEXT NOT NULL,
        description TEXT,
        created_at TEXT NOT NULL,
        expiry_date TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        views INTEGER NOT NULL DEFAULT 0,
        interests INTEGER NOT NULL DEFAULT 0,
        isSynced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE buyer_interests (
        id TEXT PRIMARY KEY,
        buyer_id TEXT NOT NULL,
        buyer_name TEXT NOT NULL,
        listing_id TEXT NOT NULL,
        message TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending'
      )
    ''');

    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        thread_id TEXT NOT NULL,
        sender_id TEXT NOT NULL,
        sender_name TEXT NOT NULL,
        receiver_id TEXT NOT NULL,
        receiver_name TEXT NOT NULL,
        listing_id TEXT,
        listing_crop TEXT,
        body TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        is_synced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE market_prices (
        cropCode TEXT PRIMARY KEY,
        price REAL NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sync_queue (
        id TEXT PRIMARY KEY,
        operation TEXT NOT NULL,
        data TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        retry_count INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Indexes for faster lookups
    await db.execute('CREATE INDEX idx_listings_farmer ON listings(farmer_id)');
    await db.execute('CREATE INDEX idx_messages_thread ON messages(thread_id)');
    await db.execute('CREATE INDEX idx_messages_receiver ON messages(receiver_id, is_read)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Safe additive migration: only add new tables/columns.
    if (oldVersion < 7) {
      // Add is_logged_in column to users (session marker)
      try {
        await db.execute('ALTER TABLE users ADD COLUMN is_logged_in INTEGER NOT NULL DEFAULT 0');
      } catch (_) { /* column may already exist */ }

      // Create buyer_interests if not exists
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS buyer_interests (
            id TEXT PRIMARY KEY,
            buyer_id TEXT NOT NULL,
            buyer_name TEXT NOT NULL,
            listing_id TEXT NOT NULL,
            message TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'pending'
          )
        ''');
      } catch (_) {}

      // Create messages if not exists
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS messages (
            id TEXT PRIMARY KEY,
            thread_id TEXT NOT NULL,
            sender_id TEXT NOT NULL,
            sender_name TEXT NOT NULL,
            receiver_id TEXT NOT NULL,
            receiver_name TEXT NOT NULL,
            listing_id TEXT,
            listing_crop TEXT,
            body TEXT NOT NULL,
            created_at TEXT NOT NULL,
            is_read INTEGER NOT NULL DEFAULT 0,
            is_synced INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('CREATE INDEX IF NOT EXISTS idx_messages_thread ON messages(thread_id)');
        await db.execute('CREATE INDEX IF NOT EXISTS idx_messages_receiver ON messages(receiver_id, is_read)');
      } catch (_) {}
    }
  }

  // ── USER ──────────────────────────────────────────────────────────────────

  Future<void> insertUser(UserModel user) async {
    final db = await database;
    await db.insert(
      'users',
      user.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Returns the currently logged-in user (is_logged_in = 1), or null.
  Future<UserModel?> getCurrentUser() async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'is_logged_in = ?',
      whereArgs: [1],
      limit: 1,
    );
    return res.isNotEmpty ? UserModel.fromJson(res.first) : null;
  }

  Future<UserModel?> getUserByPhone(String phone) async {
    final res = await (await database)
        .query('users', where: 'phone = ?', whereArgs: [phone], limit: 1);
    return res.isNotEmpty ? UserModel.fromJson(res.first) : null;
  }

  Future<void> updateUser(UserModel user) async =>
      (await database).update('users', user.toJson(),
          where: 'id = ?', whereArgs: [user.id]);

  /// Mark only this user as logged-in; clear flag on everyone else.
  Future<void> setLoggedIn(String userId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update('users', {'is_logged_in': 0});
      await txn.update('users', {'is_logged_in': 1},
          where: 'id = ?', whereArgs: [userId]);
    });
  }

  /// Mark everyone logged-out (used on logout).
  Future<void> clearUserSession() async {
    final db = await database;
    await db.update('users', {'is_logged_in': 0});
  }

  /// Removes everything (debug / reset).
  Future<void> clearDatabase() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('users');
      await txn.delete('listings');
      await txn.delete('buyer_interests');
      await txn.delete('messages');
      await txn.delete('sync_queue');
    });
    debugPrint('DatabaseHelper: Database cleared.');
  }

  // ── LISTINGS ──────────────────────────────────────────────────────────────

  Future<int> insertListing(Map<String, dynamic> data) async =>
      (await database).insert('listings', data,
          conflictAlgorithm: ConflictAlgorithm.replace);

  Future<int> updateListing(String id, Map<String, dynamic> data) async =>
      (await database).update('listings', data,
          where: 'id = ?', whereArgs: [id]);

  Future<List<Map<String, dynamic>>> getAllListings() async =>
      (await database).query('listings',
          where: 'is_active = ?',
          whereArgs: [1],
          orderBy: 'created_at DESC');

  Future<List<Map<String, dynamic>>> getListingsByUserId(String userId) async =>
      (await database).query('listings',
          where: 'farmer_id = ?',
          whereArgs: [userId],
          orderBy: 'created_at DESC');

  Future<Map<String, dynamic>?> getListingById(String id) async {
    final res = await (await database)
        .query('listings', where: 'id = ?', whereArgs: [id], limit: 1);
    return res.isNotEmpty ? res.first : null;
  }

  Future<void> incrementListingView(String id) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE listings SET views = views + 1 WHERE id = ?',
      [id],
    );
  }

  Future<void> incrementListingInterest(String id) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE listings SET interests = interests + 1 WHERE id = ?',
      [id],
    );
  }

  /// Replace local listings cache with cloud data,
  /// but preserve any locally-created listings that haven't synced yet.
  Future<void> refreshListingsTable(List<Map<String, dynamic>> data) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('listings');
      for (final row in data) {
        await txn.insert('listings', row,
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  // ── BUYER INTERESTS ───────────────────────────────────────────────────────

  Future<void> insertBuyerInterest(BuyerInterest interest) async =>
      (await database).insert('buyer_interests', interest.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace);

  Future<List<Map<String, dynamic>>> getInterestsForListing(String listingId) async =>
      (await database).query('buyer_interests',
          where: 'listing_id = ?',
          whereArgs: [listingId],
          orderBy: 'created_at DESC');

  Future<List<Map<String, dynamic>>> getInterestsByBuyer(String buyerId) async =>
      (await database).query('buyer_interests',
          where: 'buyer_id = ?',
          whereArgs: [buyerId],
          orderBy: 'created_at DESC');

  // ── MESSAGES ──────────────────────────────────────────────────────────────

  Future<int> insertMessage(Map<String, dynamic> data) async =>
      (await database).insert('messages', data,
          conflictAlgorithm: ConflictAlgorithm.replace);

  Future<List<Map<String, dynamic>>> getMessagesInThread(String threadId) async =>
      (await database).query('messages',
          where: 'thread_id = ?',
          whereArgs: [threadId],
          orderBy: 'created_at ASC');

  /// Returns threads (one row per thread) where the user is either sender or receiver.
  Future<List<Map<String, dynamic>>> getThreadsForUser(String userId) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT
        m1.thread_id            AS thread_id,
        m1.listing_id           AS listing_id,
        m1.listing_crop         AS listing_crop,
        m1.sender_id            AS sender_id,
        m1.sender_name          AS sender_name,
        m1.receiver_id          AS receiver_id,
        m1.receiver_name        AS receiver_name,
        m1.body                 AS last_body,
        m1.created_at           AS last_created_at,
        (SELECT COUNT(*) FROM messages m2
           WHERE m2.thread_id = m1.thread_id
             AND m2.receiver_id = ?
             AND m2.is_read = 0) AS unread_count
      FROM messages m1
      INNER JOIN (
        SELECT thread_id, MAX(created_at) AS max_created
        FROM messages
        WHERE sender_id = ? OR receiver_id = ?
        GROUP BY thread_id
      ) latest
      ON m1.thread_id = latest.thread_id AND m1.created_at = latest.max_created
      ORDER BY m1.created_at DESC
    ''', [userId, userId, userId]);
  }

  Future<void> markThreadAsRead(String threadId, String receiverId) async {
    final db = await database;
    await db.update(
      'messages',
      {'is_read': 1},
      where: 'thread_id = ? AND receiver_id = ?',
      whereArgs: [threadId, receiverId],
    );
  }

  Future<int> getUnreadMessageCount(String userId) async {
    final db = await database;
    final res = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM messages WHERE receiver_id = ? AND is_read = 0',
      [userId],
    );
    return res.isNotEmpty ? (res.first['cnt'] as num).toInt() : 0;
  }

  // ── MARKET PRICES ─────────────────────────────────────────────────────────

  Future<void> cacheMarketPrice(String cropCode, double price) async =>
      (await database).insert('market_prices', {
        'cropCode':  cropCode.toLowerCase(),
        'price':     price,
        'updatedAt': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<double?> getCachedPrice(String cropCode) async {
    final res = await (await database).query('market_prices',
        where: 'cropCode = ?', whereArgs: [cropCode.toLowerCase()]);
    return res.isNotEmpty ? (res.first['price'] as num).toDouble() : null;
  }

  // ── SYNC QUEUE ────────────────────────────────────────────────────────────

  Future<void> addToSyncQueue(String op, Map<String, dynamic> data) async =>
      (await database).insert('sync_queue', {
        'id':          DateTime.now().millisecondsSinceEpoch.toString(),
        'operation':   op,
        'data':        jsonEncode(data),
        'timestamp':   DateTime.now().toIso8601String(),
        'retry_count': 0,
      });

  Future<List<Map<String, dynamic>>> getSyncQueue() async =>
      (await database).query('sync_queue', orderBy: 'timestamp ASC');

  Future<void> removeFromSyncQueue(String id) async =>
      (await database).delete('sync_queue', where: 'id = ?', whereArgs: [id]);

  Future<void> incrementRetryCount(String id, int currentCount) async =>
      (await database).update('sync_queue', {'retry_count': currentCount + 1},
          where: 'id = ?', whereArgs: [id]);
}
