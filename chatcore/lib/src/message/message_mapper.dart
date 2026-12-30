// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:convert';

import 'package:nim_core_v2/nim_core.dart';

import 'mention_codec.dart';
import 'models.dart';

/// Maps NIM messages into UI Kit chat models.
class ChatMessageMapper {
  const ChatMessageMapper._();

  static ChatMessage fromNim(
    NIMMessage message, {
    String? senderName,
    String? senderAvatar,
    bool pinned = false,
    String? pinnedBy,
  }) {
    final type = _type(message);
    final attachment = _attachment(message.attachment);
    final serverExtension = _json(message.serverExtension);
    final mentions = ChatMentionCodec.fromServerExtension(
      message.serverExtension,
      message.text,
    );
    final notification = _notification(message);
    final revoked = message.text == null &&
        message.attachment == null &&
        serverExtension?['revoke'] == true;
    return ChatMessage(
      id: _id(message),
      conversationId: message.conversationId ?? '',
      type: type,
      direction: message.isSelf == true
          ? ChatMessageDirection.outgoing
          : ChatMessageDirection.incoming,
      status: _status(message),
      senderId: message.senderId ?? '',
      senderName: senderName,
      senderAvatar: senderAvatar,
      text: _text(message, serverExtension),
      attachment: attachment,
      timestamp: DateTime.fromMillisecondsSinceEpoch(message.createTime ?? 0),
      revoked: revoked,
      pinned: pinned,
      pinnedBy: pinnedBy,
      mentioned: mentions.isNotEmpty,
      mentions: mentions,
      // Group read receipts are enabled by default in this project. Older
      // messages or SDK replies without a message config must still show the
      // receipt mark; an explicit `false` (the settings switch turned off)
      // hides it.
      readReceiptEnabled: message.messageConfig?.readReceiptEnabled ?? true,
      reply: _reply(message.threadReply),
      notification: notification,
    );
  }

  /// Extracts the team notification payload NIM stores in the attachment.
  ///
  /// Notification messages have no `text`; the domestic client builds the
  /// visible sentence from `NIMMessageNotificationAttachment`. Keeping the
  /// payload on the model lets the UI localize that sentence.
  static ChatNotification? _notification(NIMMessage message) {
    final attachment = message.attachment;
    if (attachment is! NIMMessageNotificationAttachment) {
      return null;
    }
    final targetIds = List<String>.unmodifiable(
      attachment.targetIds ?? const <String>[],
    );
    switch (attachment.type) {
      case NIMMessageNotificationType.teamInvite:
      case NIMMessageNotificationType.superTeamInvite:
        return ChatNotification(
          kind: ChatNotificationKind.teamInvite,
          targetIds: targetIds,
        );
      case NIMMessageNotificationType.teamKick:
      case NIMMessageNotificationType.superTeamKick:
        return ChatNotification(
          kind: ChatNotificationKind.teamKick,
          targetIds: targetIds,
        );
      case NIMMessageNotificationType.teamLeave:
      case NIMMessageNotificationType.superTeamLeave:
        return ChatNotification(
          kind: ChatNotificationKind.teamLeave,
          targetIds: targetIds,
        );
      case NIMMessageNotificationType.teamDismiss:
      case NIMMessageNotificationType.superTeamDismiss:
        return ChatNotification(
          kind: ChatNotificationKind.teamDismiss,
          targetIds: targetIds,
        );
      case NIMMessageNotificationType.teamUpdateTInfo:
      case NIMMessageNotificationType.superTeamUpdateTinfo:
        return _teamUpdateNotification(attachment);
      case NIMMessageNotificationType.teamApplyPass:
      case NIMMessageNotificationType.superTeamApplyPass:
        return ChatNotification(
          kind: ChatNotificationKind.teamApplyPass,
          targetIds: targetIds,
        );
      case NIMMessageNotificationType.teamOwnerTransfer:
      case NIMMessageNotificationType.superTeamOwnerTransfer:
        return ChatNotification(
          kind: ChatNotificationKind.teamOwnerTransfer,
          targetIds: targetIds,
        );
      case NIMMessageNotificationType.teamAddManager:
      case NIMMessageNotificationType.superTeamAddManager:
        return ChatNotification(
          kind: ChatNotificationKind.teamAddManager,
          targetIds: targetIds,
        );
      case NIMMessageNotificationType.teamRemoveManager:
      case NIMMessageNotificationType.superTeamRemoveManager:
        return ChatNotification(
          kind: ChatNotificationKind.teamRemoveManager,
          targetIds: targetIds,
        );
      case NIMMessageNotificationType.teamInviteAccept:
      case NIMMessageNotificationType.superTeamInviteAccept:
        return ChatNotification(
          kind: ChatNotificationKind.teamInviteAccept,
          targetIds: targetIds,
        );
      case NIMMessageNotificationType.teamBannedTeamMember:
      case NIMMessageNotificationType.superTeamBannedTeamMember:
        return ChatNotification(
          kind: attachment.chatBanned == true
              ? ChatNotificationKind.teamMemberBanned
              : ChatNotificationKind.teamMemberUnbanned,
          targetIds: targetIds,
        );
      default:
        return const ChatNotification(kind: ChatNotificationKind.unknown);
    }
  }

  /// Mirrors the domestic `buildUpdateTeamNotification` branch order: NIM
  /// sends only the changed fields, so the first non-null field is the event.
  static ChatNotification _teamUpdateNotification(
    NIMMessageNotificationAttachment attachment,
  ) {
    final info = attachment.updatedTeamInfo;
    if (info == null) {
      return const ChatNotification(kind: ChatNotificationKind.unknown);
    }
    if (info.name != null) {
      return ChatNotification(
        kind: ChatNotificationKind.teamUpdateName,
        teamName: info.name,
      );
    }
    if (info.intro != null) {
      return const ChatNotification(kind: ChatNotificationKind.teamUpdateIntro);
    }
    if (info.announcement != null) {
      return ChatNotification(
        kind: ChatNotificationKind.teamUpdateAnnouncement,
        announcement: info.announcement,
      );
    }
    final joinMode = info.joinMode;
    if (joinMode != null && joinMode != NIMTeamJoinMode.unknown) {
      switch (joinMode) {
        case NIMTeamJoinMode.joinModeApply:
          return const ChatNotification(
            kind: ChatNotificationKind.teamJoinModeApply,
          );
        case NIMTeamJoinMode.joinModeInvite:
          return const ChatNotification(
            kind: ChatNotificationKind.teamJoinModeInviteOnly,
          );
        case NIMTeamJoinMode.joinModeFree:
        case NIMTeamJoinMode.unknown:
          return const ChatNotification(
            kind: ChatNotificationKind.teamJoinModeFree,
          );
      }
    }
    final extension = info.serverExtension;
    if (extension != null && extension.isNotEmpty) {
      final decoded = _json(extension);
      if (decoded?['lastOpt'] == 'yxAllowAt') {
        return ChatNotification(
          kind: decoded?['yxAllowAt'] == 'all'
              ? ChatNotificationKind.teamAitAllPrivilegeAll
              : ChatNotificationKind.teamAitAllPrivilegeManagers,
        );
      }
      return ChatNotification(
        kind: ChatNotificationKind.teamUpdateExtension,
        serverExtension: extension,
      );
    }
    final avatar = info.avatar;
    if (avatar != null && avatar.isNotEmpty) {
      return const ChatNotification(
        kind: ChatNotificationKind.teamUpdateAvatar,
      );
    }
    final inviteMode = info.inviteMode;
    if (inviteMode != null && inviteMode != NIMTeamInviteMode.unknown) {
      return ChatNotification(
        kind: ChatNotificationKind.teamUpdateInviteScope,
        all: inviteMode == NIMTeamInviteMode.inviteModeAll,
      );
    }
    final updateInfoMode = info.updateInfoMode;
    if (updateInfoMode != null &&
        updateInfoMode != NIMTeamUpdateInfoMode.unknown) {
      return ChatNotification(
        kind: ChatNotificationKind.teamUpdateInfoScope,
        all: updateInfoMode == NIMTeamUpdateInfoMode.updateInfoModeAll,
      );
    }
    final agreeMode = info.agreeMode;
    if (agreeMode != null && agreeMode != NIMTeamAgreeMode.unknown) {
      return ChatNotification(
        kind: agreeMode == NIMTeamAgreeMode.agreeModeAuth
            ? ChatNotificationKind.teamUpdateAgreeModeAuth
            : ChatNotificationKind.teamUpdateAgreeModeNoAuth,
      );
    }
    final extensionMode = info.updateExtensionMode;
    if (extensionMode != null &&
        extensionMode != NIMTeamUpdateExtensionMode.unknown) {
      return ChatNotification(
        kind: ChatNotificationKind.teamUpdateExtensionMode,
        all: extensionMode == NIMTeamUpdateExtensionMode.updateExtensionModeAll,
      );
    }
    final chatBannedMode = info.chatBannedMode;
    if (chatBannedMode != null && chatBannedMode != -1) {
      return ChatNotification(
        kind: chatBannedMode == 0
            ? ChatNotificationKind.teamUpdateChatUnbanned
            : ChatNotificationKind.teamUpdateChatBanned,
      );
    }
    return const ChatNotification(kind: ChatNotificationKind.unknown);
  }

  /// Tip messages can carry their display text in `serverExtension` instead
  /// of `text`. The domestic client reads `team/createTip` for the group
  /// creation tip, so keep that fallback here.
  static String? _text(
    NIMMessage message,
    Map<String, dynamic>? serverExtension,
  ) {
    final text = message.text;
    if (message.messageType == NIMMessageType.tip) {
      final createTip = serverExtension?['team/createTip'];
      if (createTip is String && createTip.trim().isNotEmpty) {
        return createTip;
      }
    }
    return text;
  }

  static String _id(NIMMessage message) {
    return message.messageClientId ??
        message.messageServerId ??
        '${message.senderId ?? ''}_${message.createTime ?? 0}';
  }

  static ChatMessageType _type(NIMMessage message) {
    switch (message.messageType) {
      case NIMMessageType.text:
        return ChatMessageType.text;
      case NIMMessageType.image:
        return ChatMessageType.image;
      case NIMMessageType.audio:
        return ChatMessageType.audio;
      case NIMMessageType.video:
        return ChatMessageType.video;
      case NIMMessageType.file:
        return ChatMessageType.file;
      case NIMMessageType.notification:
        return ChatMessageType.notification;
      case NIMMessageType.tip:
        return ChatMessageType.tip;
      case NIMMessageType.avChat:
      case NIMMessageType.call:
        return ChatMessageType.call;
      case NIMMessageType.custom:
        if (message.subType == 1001) {
          return ChatMessageType.sticker;
        }
        if (message.subType == 1000) {
          return ChatMessageType.mergedForward;
        }
        return ChatMessageType.custom;
      case NIMMessageType.invalid:
      case NIMMessageType.location:
      case NIMMessageType.robot:
      case NIMMessageType.chatroomNotification:
      case null:
        return ChatMessageType.unknown;
    }
  }

  static ChatMessageStatus _status(NIMMessage message) {
    final state = message.sendingState;
    if (state == NIMMessageSendingState.sending) {
      return ChatMessageStatus.sending;
    }
    if (state == NIMMessageSendingState.failed) {
      return ChatMessageStatus.failed;
    }
    // A successfully sent message can still carry an HTTP-style status code
    // (200) in `messageStatus.errorCode`. Treating any non-null code as a
    // failure painted a "failed" dot under every delivered message, so only a
    // real error code on a not-succeeded message counts.
    final code = message.messageStatus?.errorCode;
    final hasRealError = code != null && code != 0 && code != 200;
    if (hasRealError && state != NIMMessageSendingState.succeeded) {
      return ChatMessageStatus.failed;
    }
    return message.isSelf == true
        ? ChatMessageStatus.sent
        : ChatMessageStatus.delivered;
  }

  static ChatReplyInfo? _reply(NIMMessageRefer? refer) {
    if (refer == null) {
      return null;
    }
    // The sender name and brief are resolved by the UI from the quoted message;
    // the refer itself only carries identifiers.
    return ChatReplyInfo(
      messageId: refer.messageClientId ?? refer.messageServerId ?? '',
      senderId: refer.senderId ?? '',
    );
  }

  static ChatAttachment? _attachment(NIMMessageAttachment? attachment) {
    if (attachment == null) {
      return null;
    }
    final status = _attachmentStatus(attachment);
    final progress = status == ChatAttachmentStatus.uploaded ||
            status == ChatAttachmentStatus.downloaded
        ? 1.0
        : 0.0;
    if (attachment is NIMMessageImageAttachment) {
      return ChatAttachment(
        url: attachment.url,
        localPath: attachment.path,
        fileName: attachment.name,
        size: attachment.size,
        width: attachment.width,
        height: attachment.height,
        progress: progress,
        status: status,
        raw: attachment.raw,
      );
    }
    if (attachment is NIMMessageVideoAttachment) {
      return ChatAttachment(
        url: attachment.url,
        localPath: attachment.path,
        fileName: attachment.name,
        size: attachment.size,
        duration: attachment.duration,
        width: attachment.width,
        height: attachment.height,
        progress: progress,
        status: status,
        raw: attachment.raw,
      );
    }
    if (attachment is NIMMessageAudioAttachment) {
      return ChatAttachment(
        url: attachment.url,
        localPath: attachment.path,
        fileName: attachment.name,
        size: attachment.size,
        duration: attachment.duration,
        progress: progress,
        status: status,
        raw: attachment.raw,
      );
    }
    if (attachment is NIMMessageFileAttachment) {
      return ChatAttachment(
        url: attachment.url,
        localPath: attachment.path,
        fileName: attachment.name,
        size: attachment.size,
        progress: progress,
        status: status,
        raw: attachment.raw,
      );
    }
    if (attachment is NIMMessageCallAttachment) {
      return ChatAttachment(
        progress: progress,
        status: status,
        raw: attachment.raw,
        callType: attachment.type,
      );
    }
    return ChatAttachment(
      progress: progress,
      status: status,
      raw: attachment.raw,
    );
  }

  static ChatAttachmentStatus _attachmentStatus(
    NIMMessageAttachment attachment,
  ) {
    if (attachment is! NIMMessageFileAttachment) {
      return ChatAttachmentStatus.none;
    }
    switch (attachment.uploadState) {
      case NIMMessageAttachmentUploadState.uploading:
        return ChatAttachmentStatus.uploading;
      case NIMMessageAttachmentUploadState.succeed:
        return ChatAttachmentStatus.uploaded;
      case NIMMessageAttachmentUploadState.failed:
        return ChatAttachmentStatus.failed;
      case NIMMessageAttachmentUploadState.unknown:
      case null:
        return attachment.url != null
            ? ChatAttachmentStatus.uploaded
            : ChatAttachmentStatus.none;
    }
  }

  static Map<String, dynamic>? _json(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(value);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}
