// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

/// The kind of a conversation exposed by the UI Kit.
enum ConversationKind { p2p, team, superTeam }

/// The kind of the latest message shown in a conversation row.
enum MessagePreviewKind {
  text,
  image,
  audio,
  video,
  file,
  call,
  notification,
  tip,
  location,
  custom,
  revoked,
  empty,
}

/// The call kind of a call message preview.
enum CallPreviewKind { voice, video }

/// A language-neutral description of the latest message in a conversation.
class ConversationMessagePreview {
  /// Creates a message preview.
  const ConversationMessagePreview({
    required this.kind,
    this.text,
    this.callKind,
  });

  /// The message kind.
  final MessagePreviewKind kind;

  /// The original text for text or custom messages.
  final String? text;

  /// The call kind when [kind] is [MessagePreviewKind.call].
  final CallPreviewKind? callKind;
}

/// A conversation row displayed by the conversation list.
class ConversationSummary {
  /// Creates a conversation summary.
  const ConversationSummary({
    required this.conversationId,
    required this.kind,
    required this.targetId,
    required this.title,
    required this.avatarUrl,
    required this.preview,
    required this.lastMessageAt,
    required this.unreadCount,
    required this.muted,
    required this.pinned,
    required this.mentioned,
    required this.online,
  });

  /// The stable conversation identifier.
  final String conversationId;

  /// The conversation kind.
  final ConversationKind kind;

  /// The peer account ID for p2p conversations or the team ID for group chats.
  final String targetId;

  /// The display title, already resolved from the conversation name or fallback.
  final String title;

  /// The avatar URL, or null when the UI should render a text avatar.
  final String? avatarUrl;

  /// The latest message preview.
  final ConversationMessagePreview preview;

  /// The time of the latest message.
  final DateTime lastMessageAt;

  /// The unread count reported by the SDK.
  final int unreadCount;

  /// Whether the conversation is muted.
  final bool muted;

  /// Whether the conversation is pinned.
  final bool pinned;

  /// Whether the current account was mentioned in a group conversation.
  final bool mentioned;

  /// Whether a p2p peer is online.
  final bool online;

  /// Returns a copy with the provided fields replaced.
  ConversationSummary copyWith({
    String? title,
    String? avatarUrl,
    ConversationMessagePreview? preview,
    DateTime? lastMessageAt,
    int? unreadCount,
    bool? muted,
    bool? pinned,
    bool? mentioned,
    bool? online,
  }) {
    return ConversationSummary(
      conversationId: conversationId,
      kind: kind,
      targetId: targetId,
      title: title ?? this.title,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      preview: preview ?? this.preview,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      muted: muted ?? this.muted,
      pinned: pinned ?? this.pinned,
      mentioned: mentioned ?? this.mentioned,
      online: online ?? this.online,
    );
  }
}

/// One page of conversations returned by the repository.
class ConversationPageResult {
  /// Creates a conversation page.
  const ConversationPageResult({
    required this.items,
    required this.offset,
    required this.finished,
  });

  /// The conversations in SDK order.
  final List<ConversationSummary> items;

  /// The offset to pass to the next page request.
  final int offset;

  /// Whether all conversations have been loaded.
  final bool finished;
}

/// A change emitted for a conversation.
sealed class ConversationChange {
  /// Creates a change for [conversationId].
  const ConversationChange(this.conversationId);

  /// The affected conversation identifier.
  final String conversationId;
}

/// A conversation was created or inserted by the SDK.
class ConversationCreated extends ConversationChange {
  /// Creates a created change.
  ConversationCreated(this.conversation) : super(conversation.conversationId);

  /// The created conversation.
  final ConversationSummary conversation;
}

/// A conversation was updated by the SDK.
class ConversationUpdated extends ConversationChange {
  /// Creates an updated change.
  ConversationUpdated(this.conversation) : super(conversation.conversationId);

  /// The updated conversation.
  final ConversationSummary conversation;
}

/// A conversation was deleted by the SDK.
class ConversationDeleted extends ConversationChange {
  /// Creates a deleted change.
  const ConversationDeleted(super.conversationId);
}

/// An error raised by the conversation data layer.
class ConversationException implements Exception {
  /// Creates a conversation exception.
  const ConversationException(this.code, this.message);

  /// The NIM error code.
  final int code;

  /// The human-readable error message.
  final String message;

  @override
  String toString() => 'ConversationException($code, $message)';
}
