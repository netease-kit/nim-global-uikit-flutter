// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';
import 'dart:convert';

import 'package:nim_core_v2/nim_core.dart';

import 'models.dart';

/// Sends and receives P2P typing indicators.
abstract interface class ChatTypingService {
  Stream<bool> typingFor(String conversationId);

  Future<void> sendTyping(String conversationId, bool typing);
}

/// Custom-notification-backed [ChatTypingService].
class NimChatTypingService implements ChatTypingService {
  NimChatTypingService({NotificationService? notificationService})
      : _service = notificationService ?? NimCore.instance.notificationService;

  final NotificationService _service;
  @override
  Stream<bool> typingFor(String conversationId) {
    return _service.onReceiveCustomNotifications
        .expand((notifications) => notifications)
        .where(
          (notification) =>
              notification.conversationType == NIMConversationType.p2p &&
              'p2p:${notification.senderId}' == conversationId,
        )
        .map((notification) {
      try {
        final data = jsonDecode(notification.content ?? '{}');
        return data is Map<String, dynamic> && data['typing'] == 1;
      } catch (_) {
        return false;
      }
    });
  }

  @override
  Future<void> sendTyping(String conversationId, bool typing) async {
    final result = await _service.sendCustomNotification(
      conversationId,
      jsonEncode(<String, int>{'typing': typing ? 1 : 0}),
      NIMSendCustomNotificationParams(
        notificationConfig: NIMNotificationConfig(
          unreadEnabled: false,
          offlineEnabled: false,
        ),
        pushConfig: NIMNotificationPushConfig(pushEnabled: false),
      ),
    );
    if (!result.isSuccess) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
  }
}
