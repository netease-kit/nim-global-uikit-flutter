// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/src/chat_selection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses domestic multi-selection limits', () {
    expect(ChatSelectionRules.maxMergedMessages, 100);
    expect(ChatSelectionRules.maxOneByOneMessages, 10);
    expect(ChatSelectionRules.maxTargetConversations, 9);
    expect(ChatSelectionRules.maxMergedDepth, 3);
  });

  test('sorts selected messages by timestamp', () {
    final older = _message('older', DateTime(2026, 1, 1, 0, 1));
    final newer = _message('newer', DateTime(2026, 1, 1, 0, 3));
    final middle = _message('middle', DateTime(2026, 1, 1, 0, 2));

    expect(
      ChatSelectionRules.sortByTimestamp([newer, older, middle])
          .map((message) => message.id),
      ['older', 'middle', 'newer'],
    );
  });

  test('filters domestic one-by-one and merged-forward ineligible types', () {
    expect(
      ChatSelectionRules.cannotForwardOneByOne(
        _message('audio', DateTime(2026), type: ChatMessageType.audio),
      ),
      isTrue,
    );
    expect(
      ChatSelectionRules.cannotForwardOneByOne(
        _message('failed', DateTime(2026), status: ChatMessageStatus.failed),
      ),
      isTrue,
    );
    expect(
      ChatSelectionRules.cannotMergeForward(
        _message('call', DateTime(2026), type: ChatMessageType.call),
      ),
      isTrue,
    );
    expect(
      ChatSelectionRules.cannotMergeForward(
        _message(
          'notification',
          DateTime(2026),
          type: ChatMessageType.notification,
        ),
      ),
      isTrue,
    );
    expect(
      ChatSelectionRules.cannotMergeForward(
        _message(
          'deep',
          DateTime(2026),
          type: ChatMessageType.mergedForward,
          attachment: const ChatAttachment(
            raw: '{"type":101,"data":{"depth":3}}',
          ),
        ),
      ),
      isTrue,
    );
  });

  test('treats malformed merged-forward payload as one level', () {
    final message = _message(
      'malformed',
      DateTime(2026),
      type: ChatMessageType.mergedForward,
      attachment: const ChatAttachment(raw: '{bad-json'),
    );

    expect(ChatSelectionRules.mergedForwardDepth(message), 1);
    expect(ChatSelectionRules.cannotMergeForward(message), isFalse);
  });

  test('deletes only outgoing messages that are not revoked', () {
    expect(
      ChatSelectionRules.canDelete(
        _message('outgoing', DateTime(2026), outgoing: true),
      ),
      isTrue,
    );
    expect(
      ChatSelectionRules.canDelete(_message('incoming', DateTime(2026))),
      isFalse,
    );
    expect(
      ChatSelectionRules.canDelete(
        _message('revoked', DateTime(2026), outgoing: true, revoked: true),
      ),
      isFalse,
    );
  });
}

ChatMessage _message(
  String id,
  DateTime timestamp, {
  ChatMessageType type = ChatMessageType.text,
  ChatMessageStatus status = ChatMessageStatus.sent,
  bool outgoing = false,
  bool revoked = false,
  ChatAttachment? attachment,
}) {
  return ChatMessage(
    id: id,
    conversationId: 'p2p:peer',
    type: type,
    direction: outgoing
        ? ChatMessageDirection.outgoing
        : ChatMessageDirection.incoming,
    status: status,
    senderId: outgoing ? 'me' : 'peer',
    timestamp: timestamp,
    revoked: revoked,
    attachment: attachment,
  );
}
