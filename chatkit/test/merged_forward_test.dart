// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatkit/chatkit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the domestic merged-forward payload', () {
    final value = ChatMergedForwardData.fromRaw('''
{
  "type": 101,
  "data": {
    "sessionId": "team-1",
    "sessionName": "Project team",
    "url": "https://example.test/merged",
    "md5": "abc",
    "depth": 2,
    "abstracts": [
      {"senderNick": "Alice", "content": "Hello", "userAccId": "a1"},
      {"senderNick": "Bob", "content": "Image", "userAccId": "b1"}
    ]
  }
}
''');

    expect(value.messageIds, isEmpty);
    expect(value.sourceName, 'Project team');
    expect(value.depth, 2);
    expect(value.abstracts, hasLength(2));
    expect(value.abstracts.first.senderName, 'Alice');
    expect(value.abstracts.last.accountId, 'b1');
  });

  test('keeps compatibility with the legacy message id payload', () {
    final value = ChatMergedForwardData.fromRaw(
      '{"messageIds":["m1","m2","m1"],"depth":1}',
    );

    expect(value.messageIds, ['m1', 'm2']);
    expect(value.depth, 1);
    expect(value.abstracts, isEmpty);
  });

  test('falls back to abstracts when the payload is malformed or incomplete',
      () {
    final malformed = ChatMergedForwardData.fromRaw('{not-json');
    expect(malformed.messageIds, isEmpty);
    expect(malformed.abstracts, isEmpty);

    final abstracts = ChatMergedForwardData.fromRaw(
      '{"data":{"abstracts":[{"senderNick":"Alice","content":"Hi"}]}}',
    );
    expect(abstracts.abstracts.single.senderName, 'Alice');
    expect(abstracts.abstracts.single.content, 'Hi');
  });
}
