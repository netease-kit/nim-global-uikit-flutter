// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';

import 'conversation_theme.dart';

/// The unread or muted indicator at the end of a conversation row.
class ConversationUnreadBadge extends StatelessWidget {
  /// Creates an unread badge.
  const ConversationUnreadBadge({
    super.key,
    required this.unreadCount,
    required this.muted,
  });

  /// The unread count reported by the SDK.
  final int unreadCount;

  /// Whether the conversation is muted.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    if (muted) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 16,
            color: ConversationTheme.secondaryText,
          ),
          if (unreadCount > 0) ...[
            const SizedBox(width: 6),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ConversationTheme.unread,
              ),
            ),
          ],
        ],
      );
    }
    if (unreadCount <= 0) {
      return const SizedBox.shrink();
    }
    final label = unreadCount >= 100 ? '99+' : '$unreadCount';
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: ConversationTheme.unread,
        borderRadius: BorderRadius.circular(9),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: ConversationTheme.unreadForeground,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          height: 1,
        ),
      ),
    );
  }
}
