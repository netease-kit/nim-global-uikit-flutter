// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/chatkit_localizations.dart';
import 'chat_page.dart';
import 'reporting.dart';

/// The default chat entry route.
final chatEntryRoute = _buildChatEntryRoute();

UIKitRouteDefinition _buildChatEntryRoute() {
  reportChatKitInitialized();
  return UIKitRouteDefinition(
    name: UIKitRouteNames.chat,
    path: UIKitRoutePaths.chat,
    defaultBuilder: (context, state) {
      final conversationId =
          state.uri.queryParameters[UIKitRouteParams.conversationId];
      if (conversationId == null || conversationId.isEmpty) {
        return const _NoConversationPage();
      }
      return ChatPage(
        conversationId: conversationId,
        conversationType:
            state.uri.queryParameters[UIKitRouteParams.conversationType],
        initialMessageId: state.uri.queryParameters[UIKitRouteParams.messageId],
      );
    },
  );
}

class _NoConversationPage extends StatelessWidget {
  const _NoConversationPage();

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(localizations.chat)),
      body: Center(child: Text(localizations.noConversationSelected)),
    );
  }
}
