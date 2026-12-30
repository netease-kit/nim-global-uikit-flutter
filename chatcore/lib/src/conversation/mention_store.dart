// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Stores the conversation IDs where the current account was mentioned.
abstract interface class MentionStore {
  /// Loads the IDs of conversations that contain an unread mention.
  Future<Set<String>> loadMentionedConversationIds(String accountId);

  /// Records a mention for [conversationId].
  Future<void> markMentioned({
    required String accountId,
    required String conversationId,
    required String messageId,
  });

  /// Clears all mentions for [conversationId].
  Future<void> clearConversation({
    required String accountId,
    required String conversationId,
  });

  /// Clears one mention by [messageId].
  Future<void> clearMessage({
    required String accountId,
    required String conversationId,
    required String messageId,
  });

  /// Emits a conversation ID whenever its mention state changes.
  Stream<String> get mentionedConversationChanges;
}

/// A [MentionStore] backed by a local sqflite database.
class SqfliteMentionStore implements MentionStore {
  /// Creates a sqflite-backed mention store.
  SqfliteMentionStore({String databaseName = 'uikit_chatcore.db'})
      : _databaseName = databaseName;

  final String _databaseName;
  final _changes = StreamController<String>.broadcast();
  Database? _database;

  @override
  Stream<String> get mentionedConversationChanges => _changes.stream;

  Future<Database> _open() async {
    final existing = _database;
    if (existing != null) {
      return existing;
    }
    final path = p.join(await getDatabasesPath(), _databaseName);
    final database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE conversation_mention (
            account_id TEXT NOT NULL,
            conversation_id TEXT NOT NULL,
            message_id TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            PRIMARY KEY (account_id, conversation_id, message_id)
          )
        ''');
        await db.execute('''
          CREATE INDEX idx_mention_account_conversation
          ON conversation_mention(account_id, conversation_id)
        ''');
      },
    );
    _database = database;
    return database;
  }

  @override
  Future<Set<String>> loadMentionedConversationIds(String accountId) async {
    final db = await _open();
    final rows = await db.query(
      'conversation_mention',
      columns: ['conversation_id'],
      where: 'account_id = ?',
      whereArgs: [accountId],
      distinct: true,
    );
    return rows.map((row) => row['conversation_id'] as String).toSet();
  }

  @override
  Future<void> markMentioned({
    required String accountId,
    required String conversationId,
    required String messageId,
  }) async {
    final db = await _open();
    final affected = await db.insert(
      'conversation_mention',
      {
        'account_id': accountId,
        'conversation_id': conversationId,
        'message_id': messageId,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    if (affected > 0) {
      _changes.add(conversationId);
    }
  }

  @override
  Future<void> clearConversation({
    required String accountId,
    required String conversationId,
  }) async {
    final db = await _open();
    final affected = await db.delete(
      'conversation_mention',
      where: 'account_id = ? AND conversation_id = ?',
      whereArgs: [accountId, conversationId],
    );
    if (affected > 0) {
      _changes.add(conversationId);
    }
  }

  @override
  Future<void> clearMessage({
    required String accountId,
    required String conversationId,
    required String messageId,
  }) async {
    final db = await _open();
    final affected = await db.delete(
      'conversation_mention',
      where: 'account_id = ? AND conversation_id = ? AND message_id = ?',
      whereArgs: [accountId, conversationId, messageId],
    );
    if (affected > 0) {
      _changes.add(conversationId);
    }
  }

  /// Closes the database and the change stream.
  Future<void> dispose() async {
    await _database?.close();
    _database = null;
    await _changes.close();
  }
}

/// An in-memory [MentionStore] used by tests and unsupported platforms.
class InMemoryMentionStore implements MentionStore {
  final _mentions = <String, Map<String, Set<String>>>{};
  final _changes = StreamController<String>.broadcast();

  @override
  Stream<String> get mentionedConversationChanges => _changes.stream;

  @override
  Future<Set<String>> loadMentionedConversationIds(String accountId) async {
    return Set<String>.of(
      _mentions[accountId]?.keys.toSet() ?? const <String>{},
    );
  }

  @override
  Future<void> markMentioned({
    required String accountId,
    required String conversationId,
    required String messageId,
  }) async {
    final conversations =
        _mentions.putIfAbsent(accountId, () => <String, Set<String>>{});
    final messages = conversations.putIfAbsent(
      conversationId,
      () => <String>{},
    );
    if (messages.add(messageId)) {
      _changes.add(conversationId);
    }
  }

  @override
  Future<void> clearConversation({
    required String accountId,
    required String conversationId,
  }) async {
    final conversations = _mentions[accountId];
    if (conversations != null && conversations.remove(conversationId) != null) {
      _changes.add(conversationId);
    }
  }

  @override
  Future<void> clearMessage({
    required String accountId,
    required String conversationId,
    required String messageId,
  }) async {
    final conversations = _mentions[accountId];
    final messages = conversations?[conversationId];
    if (messages == null) {
      return;
    }
    if (messages.remove(messageId) && messages.isEmpty) {
      conversations!.remove(conversationId);
      _changes.add(conversationId);
    }
  }

  /// Releases the change stream.
  Future<void> dispose() async {
    await _changes.close();
  }
}
