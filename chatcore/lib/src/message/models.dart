// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/foundation.dart';

/// The direction of a chat message.
enum ChatMessageDirection { incoming, outgoing }

/// The local delivery status of a chat message.
enum ChatMessageStatus { sending, sent, delivered, read, failed }

/// The attachment transfer status.
enum ChatAttachmentStatus {
  none,
  uploading,
  uploaded,
  downloading,
  downloaded,
  failed
}

/// The kind of a chat message.
enum ChatMessageType {
  text,
  image,
  audio,
  video,
  file,
  notification,
  tip,
  call,
  custom,
  mergedForward,
  sticker,
  unknown,
}

/// The kind of team notification carried by a notification message.
///
/// NIM notification messages carry their content in the attachment instead of
/// `text`. These kinds mirror the domestic client's `NotifyHelper` branches so
/// the UI can render the same localized sentence.
enum ChatNotificationKind {
  teamInvite,
  teamKick,
  teamLeave,
  teamDismiss,
  teamUpdateName,
  teamUpdateIntro,
  teamUpdateAnnouncement,
  teamJoinModeApply,
  teamJoinModeFree,
  teamJoinModeInviteOnly,
  teamUpdateExtension,
  teamUpdateAvatar,
  teamUpdateInviteScope,
  teamUpdateInfoScope,
  teamUpdateAgreeModeAuth,
  teamUpdateAgreeModeNoAuth,
  teamUpdateExtensionMode,
  teamUpdateChatBanned,
  teamUpdateChatUnbanned,
  teamApplyPass,
  teamOwnerTransfer,
  teamAddManager,
  teamRemoveManager,
  teamInviteAccept,
  teamMemberBanned,
  teamMemberUnbanned,
  teamAitAllPrivilegeAll,
  teamAitAllPrivilegeManagers,
  unknown,
}

/// A team notification payload extracted from a NIM notification attachment.
class ChatNotification {
  const ChatNotification({
    required this.kind,
    this.targetIds = const <String>[],
    this.teamName,
    this.announcement,
    this.serverExtension,
    this.all = false,
  });

  /// What happened in the team.
  final ChatNotificationKind kind;

  /// Accounts the notification refers to (invited, removed, muted members).
  final List<String> targetIds;

  /// The new group name carried by a team-info update.
  final String? teamName;

  /// The new announcement carried by a team-info update.
  final String? announcement;

  /// Raw server extension carried by a team-info update.
  final String? serverExtension;

  /// Whether a scope/mode update grants the permission to everyone.
  final bool all;

  @override
  bool operator ==(Object other) {
    return other is ChatNotification &&
        other.kind == kind &&
        listEquals(other.targetIds, targetIds) &&
        other.teamName == teamName &&
        other.announcement == announcement &&
        other.serverExtension == serverExtension &&
        other.all == all;
  }

  @override
  int get hashCode => Object.hash(
        kind,
        Object.hashAll(targetIds),
        teamName,
        announcement,
        serverExtension,
        all,
      );
}

/// A message attachment rendered by the chat page.
class ChatAttachment {
  const ChatAttachment({
    this.url,
    this.localPath,
    this.fileName,
    this.size,
    this.duration,
    this.width,
    this.height,
    this.progress = 0,
    this.status = ChatAttachmentStatus.none,
    this.raw,
    this.callType,
  });

  final String? url;
  final String? localPath;
  final String? fileName;
  final int? size;
  final int? duration;
  final int? width;
  final int? height;
  final double progress;
  final ChatAttachmentStatus status;
  final String? raw;

  /// Call record kind: 1 is a voice call and 2 is a video call.
  final int? callType;

  ChatAttachment copyWith({
    String? url,
    String? localPath,
    String? fileName,
    int? size,
    int? duration,
    int? width,
    int? height,
    double? progress,
    ChatAttachmentStatus? status,
    int? callType,
  }) {
    return ChatAttachment(
      url: url ?? this.url,
      localPath: localPath ?? this.localPath,
      fileName: fileName ?? this.fileName,
      size: size ?? this.size,
      duration: duration ?? this.duration,
      width: width ?? this.width,
      height: height ?? this.height,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      raw: raw,
      callType: callType ?? this.callType,
    );
  }
}

/// A reply reference attached to a message.
///
/// The reference only carries identifiers; the chat UI loads the quoted message
/// and resolves the sender display name when it renders the quote. [senderName]
/// and [summary] are optional hints filled when the quote is created locally.
class ChatReplyInfo {
  const ChatReplyInfo({
    required this.messageId,
    this.senderId = '',
    this.senderName = '',
    this.summary = '',
  });

  /// Client message id of the quoted message, or its server id when no client
  /// id is available.
  final String messageId;

  /// Account id of the quoted message's sender.
  final String senderId;

  /// Display name resolved while creating the quote; empty for messages loaded
  /// from the server, which are resolved when rendered.
  final String senderName;

  /// Brief captured while creating the quote; empty for messages loaded from
  /// the server, which derive the brief from the quoted message type.
  final String summary;
}

/// The account id NIM uses for an "@all" mention.
const String mentionAllAccountId = 'ait_all';

/// One @-mention inside a text message.
///
/// NIM stores mentions in the `yxAitMsg` server extension as per-account
/// segments. [start] and [end] are UTF-16 offsets into the message text and
/// [end] is exclusive, so `text.substring(start, end)` is the mention token.
class ChatMessageMention {
  const ChatMessageMention({
    required this.accountId,
    required this.text,
    required this.start,
    required this.end,
    this.isAll = false,
  });

  /// The mentioned account id, or [mentionAllAccountId] for @all.
  final String accountId;

  /// The rendered mention token, without a trailing separator space.
  final String text;

  /// Start offset in the message text.
  final int start;

  /// Exclusive end offset in the message text.
  final int end;

  /// Whether this mention targets every group member.
  final bool isAll;

  /// Whether [offset] falls inside the mention token.
  bool contains(int offset) => offset >= start && offset < end;

  /// The same mention moved by [delta] characters.
  ChatMessageMention shifted(int delta) {
    return ChatMessageMention(
      accountId: accountId,
      text: text,
      start: start + delta,
      end: end + delta,
      isAll: isAll,
    );
  }

  /// Drops a mention whose token no longer fits in a [length]-character text.
  ChatMessageMention? clamped(int length) {
    if (start < 0 || end <= start || end > length) {
      return null;
    }
    return this;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'accountId': accountId,
      'text': text,
      'start': start,
      'end': end,
      'isAll': isAll,
    };
  }

  static ChatMessageMention? fromJson(Map<String, dynamic> json) {
    final start = json['start'];
    final end = json['end'];
    final accountId = json['accountId'];
    if (accountId is! String || start is! int || end is! int) {
      return null;
    }
    return ChatMessageMention(
      accountId: accountId,
      text: json['text'] as String? ?? '',
      start: start,
      end: end,
      isAll: json['isAll'] as bool? ?? accountId == mentionAllAccountId,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChatMessageMention &&
        other.accountId == accountId &&
        other.text == text &&
        other.start == start &&
        other.end == end &&
        other.isAll == isAll;
  }

  @override
  int get hashCode => Object.hash(accountId, text, start, end, isAll);
}

/// One emoji reaction on a message.
class ChatReaction {
  const ChatReaction({
    required this.emoji,
    required this.count,
    this.reactedByMe = false,
  });

  final String emoji;
  final int count;
  final bool reactedByMe;
}

/// A chat message exposed by the UI Kit.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.type,
    required this.direction,
    required this.status,
    required this.senderId,
    required this.timestamp,
    this.senderName,
    this.senderAvatar,
    this.text,
    this.attachment,
    this.revoked = false,
    this.pinned = false,
    this.pinnedBy,
    this.mentioned = false,
    this.mentions = const <ChatMessageMention>[],
    this.reactions = const <ChatReaction>[],
    this.translatedText,
    this.transcription,
    this.receipt,
    this.readReceiptEnabled = true,
    this.reply,
    this.notification,
  });

  final String id;
  final String conversationId;
  final ChatMessageType type;
  final ChatMessageDirection direction;
  final ChatMessageStatus status;
  final String senderId;
  final String? senderName;
  final String? senderAvatar;
  final String? text;
  final ChatAttachment? attachment;
  final DateTime timestamp;
  final bool revoked;
  final bool pinned;

  /// Account id of the user who pinned this message. Only set when [pinned]
  /// is true; the UI resolves it to a display name for the "Pinned" label.
  final String? pinnedBy;

  /// Whether the message carries any @-mention payload.
  final bool mentioned;

  /// The @-mention tokens inside [text], ordered by position.
  final List<ChatMessageMention> mentions;

  final List<ChatReaction> reactions;
  final String? translatedText;
  final String? transcription;
  final ChatReadReceipt? receipt;

  /// Whether this message was sent with read receipts enabled.
  ///
  /// The domestic client only renders the read-status mark for messages whose
  /// `messageConfig.readReceiptEnabled` is true. Older/local messages default
  /// to true so the mark stays visible when the flag is not reported.
  final bool readReceiptEnabled;

  final ChatReplyInfo? reply;

  /// The team notification payload for [ChatMessageType.notification] rows.
  ///
  /// The content of NIM notification messages lives in the attachment, not in
  /// [text], so the UI resolves the localized sentence from this payload.
  final ChatNotification? notification;

  bool get isOutgoing => direction == ChatMessageDirection.outgoing;

  /// Whether this message mentions [accountId] (or everyone).
  bool mentionsAccount(String? accountId) {
    if (accountId == null || accountId.isEmpty) {
      return false;
    }
    return mentions
        .any((mention) => mention.isAll || mention.accountId == accountId);
  }

  ChatMessage copyWith({
    ChatMessageStatus? status,
    String? text,
    ChatAttachment? attachment,
    bool? revoked,
    bool? pinned,
    String? pinnedBy,
    bool clearPinnedBy = false,
    bool? mentioned,
    List<ChatMessageMention>? mentions,
    List<ChatReaction>? reactions,
    String? translatedText,
    String? transcription,
    ChatReadReceipt? receipt,
    bool? readReceiptEnabled,
    ChatReplyInfo? reply,
    ChatNotification? notification,
    bool clearTranslatedText = false,
    bool clearTranscription = false,
    String? senderName,
    String? senderAvatar,
  }) {
    return ChatMessage(
      id: id,
      conversationId: conversationId,
      type: type,
      direction: direction,
      status: status ?? this.status,
      senderId: senderId,
      senderName: senderName ?? this.senderName,
      senderAvatar: senderAvatar ?? this.senderAvatar,
      text: text ?? this.text,
      attachment: attachment ?? this.attachment,
      timestamp: timestamp,
      revoked: revoked ?? this.revoked,
      pinned: pinned ?? this.pinned,
      pinnedBy: clearPinnedBy ? null : (pinnedBy ?? this.pinnedBy),
      mentioned: mentioned ?? this.mentioned,
      mentions: mentions ?? this.mentions,
      reactions: reactions ?? this.reactions,
      translatedText:
          clearTranslatedText ? null : (translatedText ?? this.translatedText),
      transcription:
          clearTranscription ? null : (transcription ?? this.transcription),
      receipt: receipt ?? this.receipt,
      readReceiptEnabled: readReceiptEnabled ?? this.readReceiptEnabled,
      reply: reply ?? this.reply,
      notification: notification ?? this.notification,
    );
  }
}

/// The anchor used to load message pages.
class ChatMessageAnchor {
  const ChatMessageAnchor({this.messageId, this.timestamp});

  final String? messageId;
  final int? timestamp;
}

/// One page of chat messages.
class ChatMessagePage {
  const ChatMessagePage({
    required this.messages,
    required this.hasMore,
    this.nextAnchor,
  });

  final List<ChatMessage> messages;
  final bool hasMore;
  final ChatMessageAnchor? nextAnchor;
}

/// A host-resolved notification policy for one outgoing message.
class ChatPushConfig {
  const ChatPushConfig({
    this.pushContent,
    this.forcePush = false,
    this.forcePushContent,
    this.forcePushAccountIds = const <String>[],
  });

  final String? pushContent;
  final bool forcePush;
  final String? forcePushContent;
  final List<String> forcePushAccountIds;
}

/// A message send request.
class ChatSendRequest {
  const ChatSendRequest({
    required this.conversationId,
    required this.type,
    this.text,
    this.attachment,
    this.reply,
    this.mentions = const <ChatMessageMention>[],
    this.pushConfig,
  });

  final String conversationId;
  final ChatMessageType type;
  final String? text;
  final ChatAttachment? attachment;
  final ChatReplyInfo? reply;

  /// The @-mention tokens to persist in the `yxAitMsg` server extension.
  final List<ChatMessageMention> mentions;

  /// Optional host-resolved notification policy for this message.
  final ChatPushConfig? pushConfig;

  ChatSendRequest copyWith({
    String? conversationId,
    ChatMessageType? type,
    String? text,
    ChatAttachment? attachment,
    ChatReplyInfo? reply,
    List<ChatMessageMention>? mentions,
    ChatPushConfig? pushConfig,
  }) {
    return ChatSendRequest(
      conversationId: conversationId ?? this.conversationId,
      type: type ?? this.type,
      text: text ?? this.text,
      attachment: attachment ?? this.attachment,
      reply: reply ?? this.reply,
      mentions: mentions ?? this.mentions,
      pushConfig: pushConfig ?? this.pushConfig,
    );
  }
}

/// A message event emitted by the repository.
sealed class ChatMessageEvent {
  const ChatMessageEvent(this.conversationId);

  final String conversationId;
}

class ChatMessageReceived extends ChatMessageEvent {
  const ChatMessageReceived(super.conversationId, this.message);

  final ChatMessage message;
}

class ChatMessageUpdated extends ChatMessageEvent {
  const ChatMessageUpdated(super.conversationId, this.message);

  final ChatMessage message;
}

class ChatMessageDeleted extends ChatMessageEvent {
  const ChatMessageDeleted(super.conversationId, this.messageId);

  final String messageId;
}

class ChatMessageRevoked extends ChatMessageEvent {
  const ChatMessageRevoked(super.conversationId, this.messageId);

  final String messageId;
}

/// A user added or removed a reaction on a message.
///
/// NIM pushes quick-comment operations independently from message updates, so
/// the controller listens to this event to keep the reaction chips in sync in
/// real time.
class ChatMessageReactionChanged extends ChatMessageEvent {
  const ChatMessageReactionChanged(
    super.conversationId, {
    required this.messageId,
    this.serverMessageId,
    required this.emoji,
    required this.operatorId,
    required this.added,
  });

  /// Client message id of the affected message, when the notification has one.
  final String? messageId;

  /// Server message id of the affected message, when the notification has one.
  final String? serverMessageId;

  /// The reaction emoji that was added or removed.
  final String emoji;

  /// Account id of the user who added or removed the reaction.
  final String operatorId;

  /// Whether the reaction was added (`true`) or removed (`false`).
  final bool added;
}

/// Upload/download progress for an attachment.
class ChatMessageProgress {
  const ChatMessageProgress({
    required this.messageId,
    required this.progress,
    required this.status,
  });

  final String messageId;
  final double progress;
  final ChatAttachmentStatus status;
}

/// A read receipt summary.
class ChatReadReceipt {
  const ChatReadReceipt({
    required this.messageId,
    required this.readCount,
    required this.totalCount,
  });

  final String messageId;
  final int readCount;
  final int totalCount;

  bool get isRead => readCount > 0;
}

/// The detailed read/unread member lists of one group message.
class ChatTeamMessageReceiptDetail {
  const ChatTeamMessageReceiptDetail({
    required this.messageId,
    required this.readAccountIds,
    required this.unreadAccountIds,
    required this.readCount,
    required this.unreadCount,
  });

  final String messageId;
  final List<String> readAccountIds;
  final List<String> unreadAccountIds;
  final int readCount;
  final int unreadCount;
}

/// The peer's latest read position in a direct chat.
///
/// NIM reports one timestamp per conversation: every message older than
/// [timestamp] has been read. Direct-chat bubbles use this to turn their
/// receipt check green, including for messages sent after the page opened.
class ChatP2PReadReceipt {
  const ChatP2PReadReceipt({
    required this.conversationId,
    required this.timestamp,
  });

  final String conversationId;

  /// Milliseconds since epoch.
  final int timestamp;
}

/// A favorite message row.
class FavoriteMessage {
  const FavoriteMessage({
    required this.id,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final ChatMessage message;
  final DateTime createdAt;
}

/// A message search result.
class MessageSearchResult {
  const MessageSearchResult({
    required this.messageId,
    required this.conversationId,
    required this.senderName,
    required this.summary,
    required this.timestamp,
  });

  final String messageId;
  final String conversationId;
  final String senderName;
  final String summary;
  final DateTime timestamp;
}

/// A typing indicator event.
class ChatTypingState {
  const ChatTypingState({required this.conversationId, required this.typing});

  final String conversationId;
  final bool typing;
}

/// An error raised by the chat data layer.
class ChatException implements Exception {
  const ChatException(this.code, this.message);

  final int code;
  final String message;

  @override
  String toString() => 'ChatException($code, $message)';
}
