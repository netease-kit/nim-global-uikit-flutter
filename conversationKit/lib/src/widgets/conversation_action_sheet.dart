// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

import '../../l10n/generated/conversation_kit_localizations.dart';
import 'conversation_theme.dart';

/// Actions available from the long-press conversation sheet.
enum ConversationAction { togglePin, delete }

/// Shows the long-press action sheet for [conversation].
Future<ConversationAction?> showConversationActionSheet(
  BuildContext context,
  ConversationSummary conversation,
) {
  final localizations = ConversationKitLocalizations.of(context)!;
  return showModalBottomSheet<ConversationAction>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  conversation.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ConversationTheme.secondaryText,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: Icon(
                conversation.pinned ? Icons.push_pin_outlined : Icons.push_pin,
                color: ConversationTheme.primaryText,
              ),
              title: Text(
                conversation.pinned ? localizations.unpin : localizations.pin,
              ),
              onTap: () => Navigator.of(
                sheetContext,
              ).pop(ConversationAction.togglePin),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: ConversationTheme.unread,
              ),
              title: Text(
                localizations.deleteConversation,
                style: TextStyle(color: ConversationTheme.unread),
              ),
              onTap: () =>
                  Navigator.of(sheetContext).pop(ConversationAction.delete),
            ),
          ],
        ),
      );
    },
  );
}
