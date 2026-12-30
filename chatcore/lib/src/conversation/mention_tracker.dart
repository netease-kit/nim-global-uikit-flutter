// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';
import 'dart:convert';

import 'package:nim_core_v2/nim_core.dart';

import 'mention_store.dart';

/// Tracks group messages that mention the current account.
class MentionTracker {
  /// Creates a tracker for [accountId].
  MentionTracker({required this.accountId, required this.store});

  /// The current account ID.
  final String accountId;

  /// The persistence used to keep mention state across pages.
  final MentionStore store;

  final _subscriptions = <StreamSubscription<dynamic>>[];
  String? _activeConversationId;
  bool _started = false;

  /// Starts listening to incoming and recalled group messages.
  void start() {
    if (_started) {
      return;
    }
    _started = true;
    _subscriptions.add(
      NimCore.instance.messageService.onReceiveMessages.listen(_onMessages),
    );
    _subscriptions.add(
      NimCore.instance.messageService.onMessageRevokeNotifications.listen(
        _onRevokeNotifications,
      ),
    );
  }

  /// Sets the conversation currently open in the chat page.
  void setActiveConversation(String? conversationId) {
    _activeConversationId = conversationId;
  }

  /// Clears all mentions for [conversationId].
  Future<void> clearConversation(String conversationId) {
    return store.clearConversation(
      accountId: accountId,
      conversationId: conversationId,
    );
  }

  /// Stops listening and clears the active conversation.
  Future<void> stop() async {
    _started = false;
    _activeConversationId = null;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }

  void _onMessages(List<NIMMessage> messages) {
    for (final message in messages) {
      _handleMessage(message);
    }
  }

  void _handleMessage(NIMMessage message) {
    if (!_isGroup(message.conversationType)) {
      return;
    }
    final conversationId = message.conversationId;
    final messageId = message.messageClientId;
    if (conversationId == null ||
        messageId == null ||
        conversationId == _activeConversationId) {
      return;
    }
    if (!_containsMention(message.serverExtension)) {
      return;
    }
    store.markMentioned(
      accountId: accountId,
      conversationId: conversationId,
      messageId: messageId,
    );
  }

  void _onRevokeNotifications(
    List<NIMMessageRevokeNotification> notifications,
  ) {
    for (final notification in notifications) {
      final refer = notification.messageRefer;
      final conversationId = refer?.conversationId;
      final messageId = refer?.messageClientId;
      if (conversationId == null || messageId == null) {
        continue;
      }
      if (!_containsMention(notification.serverExtension)) {
        continue;
      }
      store.clearMessage(
        accountId: accountId,
        conversationId: conversationId,
        messageId: messageId,
      );
    }
  }

  bool _containsMention(String? serverExtension) {
    return serverExtensionMentionsAccount(serverExtension, accountId);
  }

  bool _isGroup(NIMConversationType? type) {
    return type == NIMConversationType.team ||
        type == NIMConversationType.superTeam;
  }

  /// Stops listening and releases resources.
  Future<void> dispose() async {
    await stop();
  }
}

/// Whether [serverExtension] contains a mention for [accountId].
///
/// The NIM group mention payload is stored under `yxAitMsg`; `ait_all`
/// represents an @-all message.
bool serverExtensionMentionsAccount(
  String? serverExtension,
  String accountId,
) {
  if (serverExtension == null || serverExtension.isEmpty) {
    return false;
  }
  try {
    final decoded = jsonDecode(serverExtension);
    if (decoded is! Map) {
      return false;
    }
    final aitMessage = decoded['yxAitMsg'];
    if (aitMessage is! Map) {
      return false;
    }
    return aitMessage.containsKey('ait_all') ||
        aitMessage.containsKey(accountId);
  } catch (_) {
    return false;
  }
}
