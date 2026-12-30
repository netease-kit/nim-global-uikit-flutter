// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

import 'conversation_theme.dart';

/// The avatar of a conversation, including the p2p online indicator.
class ConversationAvatar extends StatelessWidget {
  /// Creates a conversation avatar.
  const ConversationAvatar({
    super.key,
    required this.conversation,
    this.size = 40,
  });

  /// The conversation whose avatar is rendered.
  final ConversationSummary conversation;

  /// The avatar diameter.
  final double size;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = conversation.avatarUrl;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipOval(
            child: SizedBox(
              width: size,
              height: size,
              child: avatarUrl == null
                  ? _fallback()
                  : Image.network(
                      avatarUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _fallback(),
                    ),
            ),
          ),
          if (conversation.kind == ConversationKind.p2p)
            PositionedDirectional(
              end: -1,
              bottom: -1,
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: conversation.online
                      ? ConversationTheme.online
                      : ConversationTheme.offline,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _fallback() {
    final title = conversation.title.trim();
    final initial = title.isEmpty
        ? '?'
        : String.fromCharCode(title.runes.first).toUpperCase();
    return ColoredBox(
      color: ConversationTheme.avatarColorFor(conversation.targetId),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.38,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
