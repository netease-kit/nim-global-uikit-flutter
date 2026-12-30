// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:convert';

import 'package:chatcore/src/message/mention_codec.dart';
import 'package:chatcore/src/message/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the domestic yxAitMsg payload with a trailing space', () {
    final extension = jsonEncode(<String, dynamic>{
      'yxAitMsg': <String, dynamic>{
        'a2': <String, dynamic>{
          'text': '@Aisha Patel ',
          'segments': <Map<String, dynamic>>[
            <String, dynamic>{'start': 0, 'end': 11, 'broken': false},
          ],
        },
      },
    });

    final mentions = ChatMentionCodec.fromServerExtension(
      extension,
      '@Aisha Patel Ok,fine',
    );

    expect(mentions, hasLength(1));
    expect(mentions.single.accountId, 'a2');
    expect(mentions.single.text, '@Aisha Patel');
    expect(mentions.single.start, 0);
    expect(mentions.single.end, 12);
    expect(mentions.single.isAll, isFalse);
  });

  test('parses an exclusive end and multiple mentions', () {
    final extension = jsonEncode(<String, dynamic>{
      'yxAitMsg': <String, dynamic>{
        'a1': <String, dynamic>{
          'text': '@Alice',
          'segments': <Map<String, dynamic>>[
            <String, dynamic>{'start': 0, 'end': 6, 'broken': false},
          ],
        },
        'ait_all': <String, dynamic>{
          'text': '@All Member',
          'segments': <Map<String, dynamic>>[
            <String, dynamic>{'start': 7, 'end': 18, 'broken': false},
          ],
        },
      },
    });

    final mentions = ChatMentionCodec.fromServerExtension(
      extension,
      '@Alice @All Member hi',
    );

    expect(mentions, hasLength(2));
    expect(mentions.first.text, '@Alice');
    expect(mentions.first.end, 6);
    expect(mentions.last.isAll, isTrue);
    expect(mentions.last.text, '@All Member');
    expect(mentions.last.start, 7);
    expect(mentions.last.end, 18);
  });

  test('ignores payloads that do not match the message text', () {
    final extension = jsonEncode(<String, dynamic>{
      'yxAitMsg': <String, dynamic>{
        'a2': <String, dynamic>{
          'text': '@Deleted User',
          'segments': <Map<String, dynamic>>[
            <String, dynamic>{'start': 0, 'end': 12, 'broken': false},
          ],
        },
      },
    });

    expect(
      ChatMentionCodec.fromServerExtension(extension, 'hello'),
      isEmpty,
    );
  });

  test('encodes the payload with an inclusive end for compatibility', () {
    const text = '@Alice hi';
    final extension = ChatMentionCodec.toServerExtension(
      text,
      const [
        ChatMessageMention(
          accountId: 'a1',
          text: '@Alice',
          start: 0,
          end: 6,
        ),
      ],
    );

    expect(extension, isNotNull);
    final decoded = jsonDecode(extension!) as Map<String, dynamic>;
    final block = (decoded['yxAitMsg'] as Map<String, dynamic>)['a1']
        as Map<String, dynamic>;
    expect(block['text'], '@Alice ');
    final segment =
        (block['segments'] as List<dynamic>).single as Map<String, dynamic>;
    expect(segment['start'], 0);
    // The space is part of the token so the domestic renderer does not
    // duplicate the final glyph.
    expect(segment['end'], 6);
  });

  test('encodes an @all mention under the ait_all key', () {
    const text = '@All Member hi';
    final extension = ChatMentionCodec.toServerExtension(
      text,
      const [
        ChatMessageMention(
          accountId: mentionAllAccountId,
          text: '@All Member',
          start: 0,
          end: 11,
          isAll: true,
        ),
      ],
    );

    expect(extension, isNotNull);
    final decoded = jsonDecode(extension!) as Map<String, dynamic>;
    final blocks = decoded['yxAitMsg'] as Map<String, dynamic>;
    expect(blocks.keys, ['ait_all']);
    final segment = ((blocks['ait_all'] as Map<String, dynamic>)['segments']
            as List<dynamic>)
        .single as Map<String, dynamic>;
    expect(segment['start'], 0);
    expect(segment['end'], 11);
  });

  test('a message mentioning me or everyone is detected', () {
    final message = ChatMessage(
      id: 'm',
      conversationId: 'team:1',
      type: ChatMessageType.text,
      direction: ChatMessageDirection.incoming,
      status: ChatMessageStatus.sent,
      senderId: 'a2',
      timestamp: DateTime(2026, 1, 1),
      mentions: [
        ChatMessageMention(
          accountId: 'a1',
          text: '@Alice',
          start: 0,
          end: 6,
        ),
      ],
    );

    expect(message.mentionsAccount('a1'), isTrue);
    expect(message.mentionsAccount('me'), isFalse);
    expect(message.mentionsAccount(null), isFalse);
  });
}
