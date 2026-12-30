// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

import '../../l10n/generated/conversation_kit_localizations.dart';
import 'conversation_avatar.dart';
import 'conversation_format.dart';
import 'conversation_theme.dart';
import 'conversation_unread_badge.dart';

/// One conversation row in the conversation list.
class ConversationListItem extends StatelessWidget {
  /// Creates a conversation list item.
  const ConversationListItem({
    super.key,
    required this.conversation,
    required this.onTap,
    required this.onLongPress,
    this.backgroundColor,
    this.dividerOpacity = 1,
  });

  /// The conversation to render.
  final ConversationSummary conversation;

  /// Called when the row or avatar is tapped.
  final VoidCallback onTap;

  /// Called when the row is long-pressed.
  final VoidCallback onLongPress;

  /// Overrides the row background. Used by the swipe row to fade the card in.
  final Color? backgroundColor;

  /// Opacity of the inset divider below the row; 0 hides it.
  final double dividerOpacity;

  @override
  Widget build(BuildContext context) {
    final localizations = ConversationKitLocalizations.of(context)!;
    final preview = conversationPreviewText(context, conversation.preview);
    final time = conversationTimeText(context, conversation.lastMessageAt);
    final background = backgroundColor ??
        (conversation.pinned
            ? ConversationTheme.pinnedBackground
            : ConversationTheme.rowBackground);
    return Material(
      color: background,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: SizedBox(
          height: ConversationTheme.rowHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ConversationTheme.rowHorizontalPadding,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onTap,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ConversationAvatar(
                        conversation: conversation,
                        size: ConversationTheme.rowAvatarSize,
                      ),
                      if (conversation.unreadCount > 0)
                        PositionedDirectional(
                          end: -4,
                          top: 0,
                          child: ConversationUnreadBadge(
                            unreadCount: conversation.unreadCount,
                            muted: conversation.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: ConversationTheme.rowAvatarGap),
                Expanded(
                  child: SizedBox(
                    height: ConversationTheme.rowHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    conversation.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: ConversationTheme.primaryText,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w500,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  time,
                                  style: TextStyle(
                                    color: ConversationTheme.secondaryText,
                                    fontSize: 12,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  color: ConversationTheme.secondaryText,
                                  fontSize: 13,
                                  height: 1.2,
                                ),
                                children: [
                                  if (conversation.mentioned) ...[
                                    TextSpan(
                                      text: localizations.mentionedMe,
                                      style: TextStyle(
                                        color: ConversationTheme.mention,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const TextSpan(text: '\u00b7'),
                                  ],
                                  TextSpan(text: preview),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        if (dividerOpacity > 0)
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Opacity(
                              opacity: dividerOpacity,
                              child: Container(
                                height: 1,
                                color: ConversationTheme.divider,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
