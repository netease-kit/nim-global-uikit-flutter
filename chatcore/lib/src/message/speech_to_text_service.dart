// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:nim_core_v2/nim_core.dart';

import 'models.dart';

/// Converts chat audio messages to text through NIM.
abstract interface class ChatSpeechToTextService {
  Future<String> voiceToText(ChatMessage message);
}

/// NIM voice-to-text implementation.
class NimChatSpeechToTextService implements ChatSpeechToTextService {
  NimChatSpeechToTextService({MessageService? messageService})
      : _service = messageService ?? NimCore.instance.messageService;

  final MessageService _service;

  @override
  Future<String> voiceToText(ChatMessage message) async {
    final attachment = message.attachment;
    if (attachment == null ||
        (attachment.localPath == null && attachment.url == null)) {
      throw const ChatException(-1, 'Message has no audio attachment');
    }
    final result = await _service.voiceToText(
      params: NIMVoiceToTextParams(
        voicePath: attachment.localPath,
        voiceUrl: attachment.url,
        duration: attachment.duration,
      ),
    );
    if (!result.isSuccess || result.data == null) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
    return result.data!;
  }
}
