// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';
import 'dart:convert';

import 'package:nim_core_v2/nim_core.dart';

import 'models.dart';

/// Reads and mutates cloud favorites.
abstract interface class FavoriteRepository {
  Future<List<FavoriteMessage>> loadFavorites();

  Future<void> add(ChatMessage message);

  Future<void> remove(FavoriteMessage favorite);

  Stream<void> get changes;
}

/// NIM collection-backed [FavoriteRepository].
class NimFavoriteRepository implements FavoriteRepository {
  NimFavoriteRepository({MessageService? messageService})
      : _service = messageService ?? NimCore.instance.messageService;

  final MessageService _service;
  final _changes = StreamController<void>.broadcast();
  final _cache = <String, NIMCollection>{};

  @override
  Future<List<FavoriteMessage>> loadFavorites() async {
    final result = await _service.getCollectionListByOption(
      option: NIMCollectionOption(limit: 50, collectionType: 0),
    );
    final collections = _unwrap(result);
    final favorites = <FavoriteMessage>[];
    for (final collection in collections) {
      final id = collection.collectionId;
      if (id == null) {
        continue;
      }
      _cache[id] = collection;
      final message = _decode(collection.collectionData);
      if (message == null) {
        continue;
      }
      favorites.add(
        FavoriteMessage(
          id: id,
          message: message,
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            collection.createTime ?? 0,
          ),
        ),
      );
    }
    return favorites;
  }

  @override
  Future<void> add(ChatMessage message) async {
    final data = jsonEncode(<String, dynamic>{
      'id': message.id,
      'conversationId': message.conversationId,
      'type': message.type.name,
      'text': message.text,
      'senderId': message.senderId,
      'senderName': message.senderName,
      'timestamp': message.timestamp.millisecondsSinceEpoch,
      'attachment': message.attachment == null
          ? null
          : <String, dynamic>{
              'url': message.attachment!.url,
              'localPath': message.attachment!.localPath,
              'fileName': message.attachment!.fileName,
              'size': message.attachment!.size,
              'duration': message.attachment!.duration,
              'raw': message.attachment!.raw,
            },
    });
    final result = await _service.addCollection(
      params: NIMAddCollectionParams(
        collectionType: message.type.index + 1,
        collectionData: data,
        uniqueId: message.id,
      ),
    );
    _check(result);
    _changes.add(null);
  }

  @override
  Future<void> remove(FavoriteMessage favorite) async {
    final collection =
        _cache[favorite.id] ?? NIMCollection(collectionId: favorite.id);
    final result = await _service.removeCollections(
      collections: [collection],
    );
    if (!result.isSuccess) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
    _cache.remove(favorite.id);
    _changes.add(null);
  }

  @override
  Stream<void> get changes => _changes.stream;

  ChatMessage? _decode(String? data) {
    if (data == null || data.isEmpty) {
      return null;
    }
    try {
      final json = jsonDecode(data);
      if (json is! Map<String, dynamic>) {
        return null;
      }
      final attachment = json['attachment'];
      return ChatMessage(
        id: json['id'] as String? ?? '',
        conversationId: json['conversationId'] as String? ?? '',
        type: ChatMessageType.values.firstWhere(
          (value) => value.name == json['type'],
          orElse: () => ChatMessageType.unknown,
        ),
        direction: ChatMessageDirection.incoming,
        status: ChatMessageStatus.sent,
        senderId: json['senderId'] as String? ?? '',
        senderName: json['senderName'] as String?,
        text: json['text'] as String?,
        attachment: attachment is Map<String, dynamic>
            ? ChatAttachment(
                url: attachment['url'] as String?,
                localPath: attachment['localPath'] as String?,
                fileName: attachment['fileName'] as String?,
                size: attachment['size'] as int?,
                duration: attachment['duration'] as int?,
                raw: attachment['raw'] as String?,
              )
            : null,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          json['timestamp'] as int? ?? 0,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  T _unwrap<T>(NIMResult<T> result) {
    if (!result.isSuccess || result.data == null) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
    return result.data as T;
  }

  void _check(NIMResult<dynamic> result) {
    if (!result.isSuccess) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
  }
}
