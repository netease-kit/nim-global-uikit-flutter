// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:nim_core_v2/nim_core.dart';

import 'models.dart';

/// Translates chat messages through NIM.
abstract interface class ChatTranslationService {
  Future<String> translate(ChatMessage message, String targetLanguage);
}

/// NIM translation implementation.
class NimChatTranslationService implements ChatTranslationService {
  NimChatTranslationService({MessageService? messageService})
      : _service = messageService ?? NimCore.instance.messageService;

  final MessageService _service;

  @override
  Future<String> translate(ChatMessage message, String targetLanguage) async {
    final text = message.text;
    if (text == null || text.isEmpty) {
      throw const ChatException(-1, 'Message has no text to translate');
    }
    final result = await _service.translateText(
      params: NIMTextTranslateParams(
        text: text,
        targetLanguage: targetLanguage,
      ),
    );
    if (!result.isSuccess || result.data?.translatedText == null) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
    return result.data!.translatedText!;
  }
}
