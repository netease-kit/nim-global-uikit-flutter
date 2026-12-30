// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/src/message/draft_store.dart';
import 'package:chatcore/src/message/models.dart';
import 'package:chatcore/src/storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stores drafts in memory without a key-value store', () async {
    final store = KeyValueChatDraftStore(null);

    await store.write(
      'p2p:a1',
      const ChatDraft(
        text: 'hello @Alice',
        mentions: [
          ChatMessageMention(
            accountId: 'a1',
            text: '@Alice',
            start: 6,
            end: 12,
          ),
        ],
      ),
    );
    final draft = await store.read('p2p:a1');

    expect(draft?.text, 'hello @Alice');
    expect(draft?.mentions, hasLength(1));
    expect(draft?.mentions.single.accountId, 'a1');
    expect(draft?.mentions.single.start, 6);

    await store.clear('p2p:a1');
    expect(await store.read('p2p:a1'), isNull);
  });

  test('persists drafts through the key-value store', () async {
    final keyValue = _FakeKeyValueStore();
    final store = KeyValueChatDraftStore(keyValue);

    await store.write('team:1', const ChatDraft(text: 'draft'));
    expect(await store.read('team:1'), isNotNull);
    expect(keyValue.values, isNotEmpty);

    await store.clear('team:1');
    expect(await store.read('team:1'), isNull);
  });
}

class _FakeKeyValueStore implements UIKitKeyValueStore {
  final values = <String, Object?>{};

  @override
  Future<Object?> read(String key) async => values[key];

  @override
  Future<void> write(String key, Object? value) async {
    values[key] = value;
  }
}
