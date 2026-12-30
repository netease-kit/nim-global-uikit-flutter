// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/chatkit_localizations.dart';
import 'chat_selection.dart';

/// Opens the forward contact selector and forwards [message] to the selected
/// conversations, followed by the optional comment.
Future<void> forwardChatMessage({
  required BuildContext context,
  required WidgetRef ref,
  required ChatMessage message,
}) async {
  final localizations = ChatKitLocalizations.of(context)!;
  final result = await context.pushNamed<ContactSelectionResult>(
    UIKitRouteNames.contactSelector,
    queryParameters: {
      UIKitRouteParams.mode: ContactSelectorMode.forward.name,
      UIKitRouteParams.tabs: ContactSelectorTabs.forward.name,
      UIKitRouteParams.maxSelection:
          ChatSelectionRules.maxTargetConversations.toString(),
    },
  );
  if (result == null || result.conversationIds.isEmpty || !context.mounted) {
    return;
  }
  final repository = ref.read(chatMessageRepositoryProvider);
  for (final target in result.conversationIds) {
    try {
      await repository.forwardMessage(message.id, target);
      final comment = result.comment;
      if (comment != null && comment.isNotEmpty) {
        await repository.send(
          ChatSendRequest(
            conversationId: target,
            type: ChatMessageType.text,
            text: comment,
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizations.operationFailed)),
        );
      }
      break;
    }
  }
}
