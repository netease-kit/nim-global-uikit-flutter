// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:nim_core_v2/nim_core.dart';

import 'models.dart';

/// Converts NIM conversation objects into UI Kit models.
abstract final class ConversationMapper {
  /// Converts a NIM conversation into a [ConversationSummary].
  static ConversationSummary fromNim(NIMConversation conversation) {
    return ConversationSummary(
      conversationId: conversation.conversationId,
      kind: _kindOf(conversation.type),
      targetId: targetIdOf(conversation.conversationId),
      title: _titleOf(conversation),
      avatarUrl: _emptyToNull(conversation.avatar),
      preview: _previewOf(conversation.lastMessage),
      lastMessageAt: _lastMessageAtOf(conversation),
      unreadCount: conversation.unreadCount ?? 0,
      muted: conversation.mute,
      pinned: conversation.stickTop,
      mentioned: false,
      online: false,
    );
  }

  /// Resolves the peer account ID or team ID from a conversation ID.
  static String targetIdOf(String conversationId) {
    final parts = conversationId.split(RegExp(r'[|:]'));
    if (parts.length >= 3 && parts[2].isNotEmpty) return parts[2];
    if (parts.length == 2 && parts[1].isNotEmpty) return parts[1];
    return conversationId;
  }

  /// Resolves the conversation kind from a conversation ID.
  ///
  /// NIM's canonical identifier is `<account>|<type>|<target>` where `<type>`
  /// is `1` for p2p, `2` for team and `3` for super team. Legacy call sites
  /// also use `p2p:<target>` and `team|1|<teamId>`, so both forms are accepted.
  static ConversationKind kindOf(String conversationId) {
    final parts = conversationId.split(RegExp(r'[|:]'));
    switch (parts.first) {
      case 'p2p':
        return ConversationKind.p2p;
      case 'team':
        return ConversationKind.team;
      case 'superTeam':
        return ConversationKind.superTeam;
    }
    if (parts.length >= 3) {
      switch (parts[1]) {
        case '1':
          return ConversationKind.p2p;
        case '2':
          return ConversationKind.team;
        case '3':
          return ConversationKind.superTeam;
      }
    }
    return ConversationKind.p2p;
  }

  static ConversationKind _kindOf(NIMConversationType type) {
    switch (type) {
      case NIMConversationType.p2p:
        return ConversationKind.p2p;
      case NIMConversationType.team:
        return ConversationKind.team;
      case NIMConversationType.superTeam:
        return ConversationKind.superTeam;
      case NIMConversationType.unknown:
        return ConversationKind.team;
    }
  }

  static String _titleOf(NIMConversation conversation) {
    final name = conversation.name;
    if (name != null && name.trim().isNotEmpty) {
      return name;
    }
    return targetIdOf(conversation.conversationId);
  }

  static String? _emptyToNull(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  static DateTime _lastMessageAtOf(NIMConversation conversation) {
    final createTime = conversation.lastMessage?.messageRefer?.createTime;
    return DateTime.fromMillisecondsSinceEpoch(
      createTime ?? conversation.updateTime,
    );
  }

  static ConversationMessagePreview _previewOf(NIMLastMessage? lastMessage) {
    if (lastMessage == null) {
      return const ConversationMessagePreview(kind: MessagePreviewKind.empty);
    }
    if (lastMessage.lastMessageState == NIMLastMessageState.revoke) {
      return const ConversationMessagePreview(
        kind: MessagePreviewKind.revoked,
      );
    }

    final type = lastMessage.messageType;
    switch (type) {
      case NIMMessageType.text:
        return ConversationMessagePreview(
          kind: MessagePreviewKind.text,
          text: lastMessage.text,
        );
      case NIMMessageType.image:
        return const ConversationMessagePreview(
          kind: MessagePreviewKind.image,
        );
      case NIMMessageType.audio:
        return const ConversationMessagePreview(
          kind: MessagePreviewKind.audio,
        );
      case NIMMessageType.video:
        return const ConversationMessagePreview(
          kind: MessagePreviewKind.video,
        );
      case NIMMessageType.file:
        return const ConversationMessagePreview(kind: MessagePreviewKind.file);
      case NIMMessageType.notification:
        return const ConversationMessagePreview(
          kind: MessagePreviewKind.notification,
        );
      case NIMMessageType.tip:
        return const ConversationMessagePreview(kind: MessagePreviewKind.tip);
      case NIMMessageType.location:
        return const ConversationMessagePreview(
          kind: MessagePreviewKind.location,
        );
      case NIMMessageType.avChat:
      case NIMMessageType.call:
        return _callPreview(lastMessage.attachment);
      case NIMMessageType.custom:
      case NIMMessageType.robot:
        return ConversationMessagePreview(
          kind: MessagePreviewKind.custom,
          text: _emptyToNull(lastMessage.text),
        );
      case NIMMessageType.invalid:
      case NIMMessageType.chatroomNotification:
      case null:
        return const ConversationMessagePreview(kind: MessagePreviewKind.empty);
    }
  }

  static ConversationMessagePreview _callPreview(
      NIMMessageAttachment? attachment) {
    if (attachment is NIMMessageCallAttachment) {
      return ConversationMessagePreview(
        kind: MessagePreviewKind.call,
        callKind: attachment.type == 2
            ? CallPreviewKind.video
            : CallPreviewKind.voice,
      );
    }
    return const ConversationMessagePreview(kind: MessagePreviewKind.call);
  }
}
