// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/src/conversation/mention_tracker.dart';
import 'package:chatcore/src/conversation/mention_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MentionStore', () {
    test('tracks and clears conversation mentions per account', () async {
      final store = InMemoryMentionStore();
      await store.markMentioned(
        accountId: 'me',
        conversationId: 'c1',
        messageId: 'm1',
      );
      await store.markMentioned(
        accountId: 'me',
        conversationId: 'c1',
        messageId: 'm2',
      );
      await store.markMentioned(
        accountId: 'other',
        conversationId: 'c2',
        messageId: 'm3',
      );

      expect(await store.loadMentionedConversationIds('me'), {'c1'});
      expect(await store.loadMentionedConversationIds('other'), {'c2'});

      await store.clearMessage(
        accountId: 'me',
        conversationId: 'c1',
        messageId: 'm1',
      );
      expect(await store.loadMentionedConversationIds('me'), {'c1'});

      await store.clearMessage(
        accountId: 'me',
        conversationId: 'c1',
        messageId: 'm2',
      );
      expect(await store.loadMentionedConversationIds('me'), isEmpty);
    });
  });

  group('serverExtensionMentionsAccount', () {
    test('detects direct and at-all mentions', () {
      expect(
        serverExtensionMentionsAccount(
          '{"yxAitMsg":{"me":{"text":"@me"}}}',
          'me',
        ),
        isTrue,
      );
      expect(
        serverExtensionMentionsAccount(
          '{"yxAitMsg":{"ait_all":{"text":"@all"}}}',
          'me',
        ),
        isTrue,
      );
      expect(
        serverExtensionMentionsAccount(
          '{"yxAitMsg":{"other":{"text":"@other"}}}',
          'me',
        ),
        isFalse,
      );
    });

    test('ignores invalid payloads', () {
      expect(serverExtensionMentionsAccount(null, 'me'), isFalse);
      expect(serverExtensionMentionsAccount('', 'me'), isFalse);
      expect(serverExtensionMentionsAccount('not-json', 'me'), isFalse);
      expect(serverExtensionMentionsAccount('{"other":1}', 'me'), isFalse);
    });
  });
}
