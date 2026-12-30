// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:nim_core_v2/nim_core.dart';

import 'message_mapper.dart';
import 'models.dart';

/// Describes a PIN mutation received from NIM.
///
/// Older callers can keep using [PinRepository.changes], while pages that
/// need to refresh one conversation can use [PinRepository.detailedChanges].
class PinChange {
  const PinChange({this.conversationId});

  /// The affected conversation, when the SDK includes it in the notification.
  final String? conversationId;
}

abstract interface class PinRepository {
  Future<List<ChatMessage>> loadPinnedMessages(String conversationId);

  Future<void> pin(String messageId);

  Future<void> unpin(String messageId);

  /// Backwards-compatible change stream for clients that only need a refresh.
  Stream<void> get changes;

  /// Change stream with the affected conversation when available.
  Stream<PinChange> get detailedChanges =>
      changes.map<PinChange>((_) => const PinChange());
}

/// NIM-backed [PinRepository].
class NimPinRepository implements PinRepository {
  NimPinRepository({MessageService? messageService})
      : _service = messageService ?? NimCore.instance.messageService {
    _subscriptions.add(
      _service.onMessagePinNotification.listen((notification) {
        if (_disposed) return;
        _changes.add(
          PinChange(
            conversationId: notification.pin?.messageRefer?.conversationId,
          ),
        );
      }),
    );
  }

  final MessageService _service;
  final _changes = StreamController<PinChange>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];
  bool _disposed = false;

  @override
  Future<List<ChatMessage>> loadPinnedMessages(String conversationId) async {
    final result = await _service.getPinnedMessageList(
      conversationId: conversationId,
    );
    final pins = _unwrap(result);
    final operators = <String, String?>{};
    for (final pin in pins) {
      final refer = pin.messageRefer;
      if (refer == null) continue;
      for (final identity in _identities(refer)) {
        operators[identity] = pin.operatorId;
      }
    }
    final refs = pins
        .map((pin) => pin.messageRefer)
        .whereType<NIMMessageRefer>()
        .where((refer) =>
            refer.messageClientId?.isNotEmpty == true ||
            (refer.messageServerId?.isNotEmpty == true &&
                refer.messageServerId != '-1'))
        .toList(growable: false);
    if (refs.isEmpty) {
      return const [];
    }
    final messagesResult = await _service.getMessageListByRefers(
      messageRefers: refs,
    );
    final messages = _unwrap(messagesResult);
    final byIdentity = <String, NIMMessage>{};
    for (final message in messages) {
      for (final identity in _identities(message)) {
        byIdentity[identity] = message;
      }
    }
    final mapped = <ChatMessage>[];
    final seen = <String>{};
    for (final refer in refs) {
      NIMMessage? message;
      for (final identity in _identities(refer)) {
        message = byIdentity[identity];
        if (message != null) break;
      }
      if (message == null ||
          message.conversationId != conversationId ||
          !seen.add(_messageIdentity(message))) {
        continue;
      }
      String? operatorId;
      for (final identity in _identities(message)) {
        if (operators.containsKey(identity)) {
          operatorId = operators[identity];
          break;
        }
      }
      mapped.add(
        ChatMessageMapper.fromNim(
          message,
          pinned: true,
          pinnedBy: operatorId,
        ),
      );
    }
    mapped.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return mapped;
  }

  @override
  Future<void> pin(String messageId) async {
    final message = await _messageById(messageId);
    final result = await _service.pinMessage(message: message);
    _check(result);
    _changes.add(PinChange(conversationId: message.conversationId));
  }

  @override
  Future<void> unpin(String messageId) async {
    final message = await _messageById(messageId);
    final result = await _service.unpinMessage(messageRefer: message);
    _check(result);
    _changes.add(PinChange(conversationId: message.conversationId));
  }

  @override
  Stream<void> get changes => _changes.stream.map<void>((_) {});

  @override
  Stream<PinChange> get detailedChanges => _changes.stream;

  /// Releases the NIM listener and closes the change stream.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    unawaited(_changes.close());
  }

  Future<NIMMessage> _messageById(String id) async {
    final local = await _service.getMessageListByIds(
      messageClientIds: [id],
    );
    if (local.isSuccess && local.data?.isNotEmpty == true) {
      return local.data!.first;
    }

    // PIN references can contain a server ID when the message is not in the
    // local client-id index (for example after a restore or on a new device).
    final remote = await _service.getMessageListByRefers(
      messageRefers: [NIMMessageRefer(messageServerId: id)],
    );
    final messages = _unwrap(remote);
    if (messages.isEmpty) {
      throw ChatException(-1, 'Message $id not found');
    }
    return messages.first;
  }

  static Iterable<String> _identities(NIMMessageRefer? refer) sync* {
    if (refer == null) return;
    final serverId = refer.messageServerId;
    if (serverId != null && serverId.isNotEmpty && serverId != '-1') {
      yield 'server:$serverId';
    }
    final clientId = refer.messageClientId;
    if (clientId != null && clientId.isNotEmpty) {
      yield 'client:$clientId';
    }
  }

  static String _messageIdentity(NIMMessage message) {
    for (final identity in _identities(message)) {
      return identity;
    }
    return 'fallback:${message.senderId}:${message.createTime}';
  }

  T _unwrap<T>(NIMResult<T> result) {
    if (!result.isSuccess || result.data == null) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
    return result.data as T;
  }

  void _check(NIMResult<void> result) {
    if (!result.isSuccess) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
  }
}
