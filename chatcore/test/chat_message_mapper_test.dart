// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/src/message/message_mapper.dart';
import 'package:chatcore/src/message/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nim_core_v2/nim_core.dart';

void main() {
  NIMMessage message({
    NIMMessageType type = NIMMessageType.text,
    String? text,
    NIMMessageAttachment? attachment,
    int? subType,
    bool isSelf = false,
    String? serverExtension,
  }) {
    final result = NIMMessage(
      messageType: type,
      text: text,
      attachment: attachment,
      subType: subType,
      isSelf: isSelf,
      sendingState: NIMMessageSendingState.succeeded,
    );
    result
      ..conversationId = 'p2p:a1'
      ..senderId = isSelf ? 'me' : 'a1'
      ..messageClientId = 'm1'
      ..createTime = 1000
      ..serverExtension = serverExtension;
    return result;
  }

  test('maps a text message', () {
    final result = ChatMessageMapper.fromNim(
      message(text: 'hello'),
    );

    expect(result.id, 'm1');
    expect(result.conversationId, 'p2p:a1');
    expect(result.type, ChatMessageType.text);
    expect(result.direction, ChatMessageDirection.incoming);
    expect(result.text, 'hello');
    expect(result.timestamp.millisecondsSinceEpoch, 1000);
  });

  test('maps the read receipt flag from the message config', () {
    final missing = message(text: 'hello');
    final enabled = message(text: 'hello')
      ..messageConfig = NIMMessageConfig(readReceiptEnabled: true);
    final disabled = message(text: 'hello')
      ..messageConfig = NIMMessageConfig(readReceiptEnabled: false);

    expect(ChatMessageMapper.fromNim(missing).readReceiptEnabled, isTrue);
    expect(ChatMessageMapper.fromNim(enabled).readReceiptEnabled, isTrue);
    expect(ChatMessageMapper.fromNim(disabled).readReceiptEnabled, isFalse);
  });

  test('maps the yxAitMsg mention tokens', () {
    final result = ChatMessageMapper.fromNim(
      message(
        text: '@Alice hi',
        serverExtension:
            '{"yxAitMsg":{"a1":{"text":"@Alice ","segments":[{"start":0,"end":6,"broken":false}]}}}',
      ),
    );

    expect(result.mentioned, isTrue);
    expect(result.mentions, hasLength(1));
    expect(result.mentions.single.accountId, 'a1');
    expect(result.mentions.single.text, '@Alice');
    expect(result.mentions.single.start, 0);
    expect(result.mentions.single.end, 6);
  });

  test('maps an outgoing image attachment', () {
    final result = ChatMessageMapper.fromNim(
      message(
        type: NIMMessageType.image,
        isSelf: true,
        attachment: NIMMessageImageAttachment(width: 100, height: 200)
          ..url = 'https://example.com/a.png'
          ..name = 'a.png'
          ..size = 12
          ..uploadState = NIMMessageAttachmentUploadState.succeed,
      ),
    );

    expect(result.type, ChatMessageType.image);
    expect(result.direction, ChatMessageDirection.outgoing);
    expect(result.attachment?.url, 'https://example.com/a.png');
    expect(result.attachment?.width, 100);
    expect(result.attachment?.status, ChatAttachmentStatus.uploaded);
  });

  test('maps custom sub types to sticker and merged forward', () {
    final sticker = ChatMessageMapper.fromNim(
      message(type: NIMMessageType.custom, subType: 1001),
    );
    final merged = ChatMessageMapper.fromNim(
      message(type: NIMMessageType.custom, subType: 1000),
    );

    expect(sticker.type, ChatMessageType.sticker);
    expect(merged.type, ChatMessageType.mergedForward);
  });

  test('maps a call record', () {
    final result = ChatMessageMapper.fromNim(
      message(type: NIMMessageType.avChat),
    );

    expect(result.type, ChatMessageType.call);
  });

  test('maps a call record kind', () {
    final result = ChatMessageMapper.fromNim(
      message(
        type: NIMMessageType.call,
        attachment: NIMMessageCallAttachment(type: 2),
      ),
    );

    expect(result.type, ChatMessageType.call);
    expect(result.attachment?.callType, 2);
  });

  test('maps a reply refer to identifiers only', () {
    final source = message(text: 'reply');
    source.threadReply = NIMMessageRefer(
      senderId: 'a1',
      messageClientId: 'quoted-1',
    );

    final result = ChatMessageMapper.fromNim(source);

    expect(result.reply?.messageId, 'quoted-1');
    expect(result.reply?.senderId, 'a1');
    expect(result.reply?.senderName, '');
    expect(result.reply?.summary, '');
  });

  test('reads the group creation tip from serverExtension', () {
    final result = ChatMessageMapper.fromNim(
      message(
        type: NIMMessageType.tip,
        serverExtension: '{"team/createTip":"Group created"}',
      ),
    );

    expect(result.type, ChatMessageType.tip);
    expect(result.text, 'Group created');
  });

  test('maps a team invite notification payload', () {
    final result = ChatMessageMapper.fromNim(
      message(
        type: NIMMessageType.notification,
        attachment: NIMMessageNotificationAttachment(
          type: NIMMessageNotificationType.teamInvite,
          targetIds: const ['a2', 'a3'],
        ),
      ),
    );

    expect(result.type, ChatMessageType.notification);
    expect(result.text, isNull);
    expect(result.notification?.kind, ChatNotificationKind.teamInvite);
    expect(result.notification?.targetIds, ['a2', 'a3']);
  });

  test('maps a team info update notification', () {
    final attachment = NIMMessageNotificationAttachment(
      type: NIMMessageNotificationType.teamUpdateTInfo,
    )..updatedTeamInfo = NIMUpdatedTeamInfo(name: 'Skyward');
    final result = ChatMessageMapper.fromNim(
      message(type: NIMMessageType.notification, attachment: attachment),
    );

    expect(result.notification?.kind, ChatNotificationKind.teamUpdateName);
    expect(result.notification?.teamName, 'Skyward');
  });

  test('maps the @all privilege extension notification', () {
    final attachment = NIMMessageNotificationAttachment(
      type: NIMMessageNotificationType.teamUpdateTInfo,
    )..updatedTeamInfo = NIMUpdatedTeamInfo(
        serverExtension: '{"lastOpt":"yxAllowAt","yxAllowAt":"all"}',
      );
    final result = ChatMessageMapper.fromNim(
      message(type: NIMMessageType.notification, attachment: attachment),
    );

    expect(
      result.notification?.kind,
      ChatNotificationKind.teamAitAllPrivilegeAll,
    );
  });

  test('maps a member mute notification with its target list', () {
    final result = ChatMessageMapper.fromNim(
      message(
        type: NIMMessageType.notification,
        attachment: NIMMessageNotificationAttachment(
          type: NIMMessageNotificationType.teamBannedTeamMember,
          targetIds: const ['a2'],
          chatBanned: true,
        ),
      ),
    );

    expect(result.notification?.kind, ChatNotificationKind.teamMemberBanned);
    expect(result.notification?.targetIds, ['a2']);
  });

  test('keeps the tip text when it is present', () {
    final result = ChatMessageMapper.fromNim(
      message(type: NIMMessageType.tip, text: 'Tip from server'),
    );

    expect(result.text, 'Tip from server');
  });

  test('maps the pin operator and clears it on unpin', () {
    final pinned = ChatMessageMapper.fromNim(
      message(text: 'pinned'),
      pinned: true,
      pinnedBy: 'a2',
    );

    expect(pinned.pinned, isTrue);
    expect(pinned.pinnedBy, 'a2');

    final unpinned = pinned.copyWith(pinned: false, clearPinnedBy: true);
    expect(unpinned.pinned, isFalse);
    expect(unpinned.pinnedBy, isNull);
  });
}
