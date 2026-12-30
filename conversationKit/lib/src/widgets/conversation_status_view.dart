// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';

import '../../l10n/generated/conversation_kit_localizations.dart';
import 'conversation_theme.dart';

/// The empty state shown when the account has no conversations.
class ConversationEmptyState extends StatelessWidget {
  /// Creates an empty state.
  const ConversationEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = ConversationKitLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: ConversationTheme.offline,
          ),
          const SizedBox(height: 16),
          Text(
            localizations.emptyConversations,
            style: TextStyle(
              color: ConversationTheme.primaryText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            localizations.emptyConversationsHint,
            style: TextStyle(
              color: ConversationTheme.secondaryText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

/// The error state shown when the first page cannot be loaded.
class ConversationErrorState extends StatelessWidget {
  /// Creates an error state.
  const ConversationErrorState({
    super.key,
    required this.onRetry,
  });

  /// Called when retry is tapped.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final localizations = ConversationKitLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: 56,
            color: ConversationTheme.offline,
          ),
          const SizedBox(height: 12),
          Text(
            localizations.loadFailed,
            style: TextStyle(
              color: ConversationTheme.primaryText,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onRetry,
            child: Text(localizations.retry),
          ),
        ],
      ),
    );
  }
}

/// The initial loading state.
class ConversationLoadingState extends StatelessWidget {
  /// Creates a loading state.
  const ConversationLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
