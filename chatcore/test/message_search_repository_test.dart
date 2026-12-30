// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nim_core_v2/nim_core.dart';

void main() {
  test('search maps message types, keyword and paging parameters', () async {
    final service = _FakeMessageService(
      local: _result(
        messages: [_message('image-1', NIMMessageType.image)],
        nextPageToken: 'next-token',
        hasMore: true,
      ),
    );
    final repository = NimMessageSearchRepository(messageService: service);

    final page = await repository.search(
      conversationId: 'p2p:a1',
      keyword: ' hello ',
      types: const {ChatMessageType.image, ChatMessageType.file},
      pageToken: 'token',
      limit: 20,
    );

    final params = service.localParams!;
    expect(params.conversationId, 'p2p:a1');
    expect(params.keywordList, ['hello']);
    expect(params.messageTypes, [NIMMessageType.image, NIMMessageType.file]);
    expect(params.pageToken, 'token');
    expect(params.limit, 20);
    expect(
        params.direction, NIMSearchDirection.V2NIM_SEARCH_DIRECTION_BACKWARD);
    expect(page.source, ChatSearchSource.local);
    expect(page.hasMore, isTrue);
    expect(page.nextPageToken, 'next-token');
    expect(page.messages.single.id, 'image-1');
    expect(page.messages.single.type, ChatMessageType.image);
  });

  test('search falls back to cloud when the first local page is empty',
      () async {
    final service = _FakeMessageService(
      local: _result(messages: const []),
      cloud: _result(messages: [_message('file-1', NIMMessageType.file)]),
    );
    final repository = NimMessageSearchRepository(messageService: service);

    final page = await repository.search(
      conversationId: 'p2p:a1',
      keyword: 'report',
      types: const {ChatMessageType.file},
    );

    expect(service.localCalls, 1);
    expect(service.cloudCalls, 1);
    expect(page.source, ChatSearchSource.cloud);
    expect(page.messages.single.type, ChatMessageType.file);
  });

  test('subsequent pages keep the cloud source and page token', () async {
    final service = _FakeMessageService(
      local: _result(messages: const []),
      cloud: _result(
        messages: [_message('text-1', NIMMessageType.text)],
        nextPageToken: 'next',
        hasMore: true,
      ),
    );
    final repository = NimMessageSearchRepository(messageService: service);

    final page = await repository.search(
      conversationId: 'p2p:a1',
      keyword: 'hello',
      pageToken: 'cloud-token',
      source: ChatSearchSource.cloud,
    );

    expect(service.localCalls, 0);
    expect(service.cloudCalls, 1);
    expect(service.cloudParams!.pageToken, 'cloud-token');
    expect(page.nextPageToken, 'next');
  });
}

NIMMessage _message(String id, NIMMessageType type) {
  final message = NIMMessage(
    messageType: type,
    sendingState: NIMMessageSendingState.succeeded,
  );
  message
    ..conversationId = 'p2p:a1'
    ..senderId = 'a1'
    ..messageClientId = id
    ..createTime = 1000;
  return message;
}

NIMMessageSearchResult _result({
  required List<NIMMessage> messages,
  String? nextPageToken,
  bool hasMore = false,
}) {
  return NIMMessageSearchResult(
    items: [
      NIMMessageSearchItem(
        conversationId: 'p2p:a1',
        messages: messages,
        count: messages.length,
      ),
    ],
    nextPageToken: nextPageToken,
    hasMore: hasMore,
  );
}

class _FakeMessageService implements MessageService {
  _FakeMessageService({this.local, this.cloud});

  final NIMMessageSearchResult? local;
  final NIMMessageSearchResult? cloud;
  int localCalls = 0;
  int cloudCalls = 0;
  NIMMessageSearchExParams? localParams;
  NIMMessageSearchExParams? cloudParams;

  @override
  Future<NIMResult<NIMMessageSearchResult>> searchLocalMessages(
    NIMMessageSearchExParams params,
  ) async {
    localCalls++;
    localParams = params;
    return NIMResult.success(data: local);
  }

  @override
  Future<NIMResult<NIMMessageSearchResult>> searchCloudMessagesEx(
    NIMMessageSearchExParams params,
  ) async {
    cloudCalls++;
    cloudParams = params;
    return NIMResult.success(data: cloud);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
