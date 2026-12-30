// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/src/conversation/conversation_mapper.dart';
import 'package:chatcore/src/conversation/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nim_core_v2/nim_core.dart';

void main() {
  group('ConversationMapper', () {
    test('maps a p2p text conversation', () {
      final conversation = _conversation(
        lastMessage: NIMLastMessage(
          messageType: NIMMessageType.text,
          text: 'hello',
          messageRefer: NIMMessageRefer(createTime: 1234),
        ),
        unreadCount: 135,
        pinned: true,
      );

      final summary = ConversationMapper.fromNim(conversation);

      expect(summary.kind, ConversationKind.p2p);
      expect(summary.targetId, 'peer');
      expect(summary.title, 'Alice');
      expect(summary.pinned, isTrue);
      expect(summary.unreadCount, 135);
      expect(summary.preview.kind, MessagePreviewKind.text);
      expect(summary.preview.text, 'hello');
    });

    test('maps image and revoked previews', () {
      final image = ConversationMapper.fromNim(
        _conversation(
          lastMessage: NIMLastMessage(messageType: NIMMessageType.image),
        ),
      );
      final revoked = ConversationMapper.fromNim(
        _conversation(
          lastMessage: NIMLastMessage(
            lastMessageState: NIMLastMessageState.revoke,
          ),
        ),
      );

      expect(image.preview.kind, MessagePreviewKind.image);
      expect(revoked.preview.kind, MessagePreviewKind.revoked);
    });

    test('uses the empty preview when there is no last message', () {
      final summary = ConversationMapper.fromNim(_conversation());

      expect(summary.preview.kind, MessagePreviewKind.empty);
      expect(summary.lastMessageAt.millisecondsSinceEpoch, 1000);
    });

    test('resolves group target IDs', () {
      final summary = ConversationMapper.fromNim(
        _conversation(type: NIMConversationType.team),
      );

      expect(summary.kind, ConversationKind.team);
      expect(summary.targetId, 'team');
      expect(ConversationMapper.targetIdOf('a|2|b'), 'b');
      expect(ConversationMapper.targetIdOf('plain'), 'plain');
    });

    test('resolves conversation kinds from canonical and legacy IDs', () {
      expect(ConversationMapper.kindOf('me|1|peer'), ConversationKind.p2p);
      expect(ConversationMapper.kindOf('me|2|team'), ConversationKind.team);
      expect(
        ConversationMapper.kindOf('me|3|superTeam'),
        ConversationKind.superTeam,
      );
      expect(ConversationMapper.kindOf('p2p|1|peer'), ConversationKind.p2p);
      expect(ConversationMapper.kindOf('team|1|team'), ConversationKind.team);
      expect(ConversationMapper.kindOf('p2p:peer'), ConversationKind.p2p);
    });

    test('resolves targets from canonical and colon-separated IDs', () {
      expect(ConversationMapper.targetIdOf('me|2|team'), 'team');
      expect(ConversationMapper.targetIdOf('p2p:peer'), 'peer');
    });
  });
}

NIMConversation _conversation({
  NIMConversationType type = NIMConversationType.p2p,
  NIMLastMessage? lastMessage,
  int unreadCount = 0,
  bool pinned = false,
}) {
  return NIMConversation(
    conversationId: type == NIMConversationType.p2p ? 'me|1|peer' : 'me|2|team',
    type: type,
    name: 'Alice',
    mute: false,
    stickTop: pinned,
    unreadCount: unreadCount,
    lastMessage: lastMessage,
    createTime: 1,
    updateTime: 1000,
  );
}
