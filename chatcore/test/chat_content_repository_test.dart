// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nim_core_v2/nim_core.dart';

void main() {
  test('loadMediaMessages requests image and video types', () async {
    final service = _FakeMessageService(
      messages: [
        _message('image-1', NIMMessageType.image),
        _message('video-1', NIMMessageType.video),
      ],
    );
    final repository = NimChatContentRepository(messageService: service);

    final page = await repository.loadMediaMessages(
      conversationId: 'p2p:a1',
    );

    expect(service.listOption!.messageTypes, [1, 3]);
    expect(
      page.messages.map((message) => message.type),
      [ChatMessageType.image, ChatMessageType.video],
    );
    expect(page.hasMore, isFalse);
  });

  test('loadDocumentMessages requests only file messages', () async {
    final service = _FakeMessageService(
      messages: [_message('file-1', NIMMessageType.file)],
    );
    final repository = NimChatContentRepository(messageService: service);

    final page = await repository.loadDocumentMessages(
      conversationId: 'p2p:a1',
    );

    expect(service.listOption!.messageTypes, [6]);
    expect(page.messages.single.type, ChatMessageType.file);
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

class _FakeMessageService implements MessageService {
  _FakeMessageService({this.messages = const <NIMMessage>[]});

  final List<NIMMessage> messages;
  NIMMessageListOption? listOption;

  @override
  Future<NIMResult<List<NIMMessage>>> getMessageList({
    required NIMMessageListOption option,
  }) async {
    listOption = option;
    return NIMResult.success(data: List<NIMMessage>.of(messages));
  }

  @override
  Future<NIMResult<List<NIMMessage>>> getMessageListByIds({
    required List<String> messageClientIds,
  }) async {
    return NIMResult.success(data: const <NIMMessage>[]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
