// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

import 'chat_theme.dart';
import 'reaction_emoji.dart';

/// The reaction chips that sit under a bubble.
///
/// Figma places the "add reaction" chip on the left of the row for outgoing
/// messages and on the right for incoming ones, so the row always grows away
/// from the screen edge.
class ReactionsBar extends StatelessWidget {
  const ReactionsBar({
    super.key,
    required this.reactions,
    required this.outgoing,
    required this.onAdd,
    required this.onToggle,
  });

  final List<ChatReaction> reactions;
  final bool outgoing;
  final VoidCallback onAdd;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      for (final reaction in reactions)
        _ReactionChip(
          reaction: reaction,
          onTap: () => onToggle(reaction.emoji),
        ),
    ];
    final add = _AddReactionChip(onTap: onAdd);
    // Figma: the toggle always opens the first row, followed by four chips;
    // every further row holds four chips. The toggle is not counted in the
    // four, so the first row can show five elements.
    final rows = <List<Widget>>[];
    if (chips.isNotEmpty) {
      rows.add([add, ...chips.take(4)]);
    } else {
      rows.add([add]);
    }
    final rest = chips.skip(4).toList();
    for (var i = 0; i < rest.length; i += 4) {
      rows.add(rest.sublist(i, i + 4 > rest.length ? rest.length : i + 4));
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          outgoing ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        for (var r = 0; r < rows.length; r++)
          Padding(
            padding: EdgeInsets.only(bottom: r == rows.length - 1 ? 0 : 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < rows[r].length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  rows[r][i],
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _ReactionChip extends StatelessWidget {
  const _ReactionChip({required this.reaction, required this.onTap});

  final ChatReaction reaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // A single reaction shows only the emoji; the count appears from two up.
    final showCount = reaction.count > 1;
    final mine = reaction.reactedByMe;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 32,
        padding: EdgeInsets.symmetric(horizontal: showCount ? 8 : 0),
        constraints: BoxConstraints(minWidth: 32),
        decoration: BoxDecoration(
          // Reactions the current account took part in are tinted and outlined
          // so they stand out from other people's.
          color: ChatTheme.chipBackground,
          borderRadius: BorderRadius.circular(16),
          border: mine ? Border.all(color: ChatTheme.primary, width: 1) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ReactionEmoji(emoji: reaction.emoji, size: 18),
            if (showCount) ...[
              const SizedBox(width: 4),
              Text(
                '${reaction.count}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: mine ? ChatTheme.primary : ChatTheme.labelText,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AddReactionChip extends StatelessWidget {
  const _AddReactionChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: ChatTheme.chipBackground,
          shape: BoxShape.circle,
          border: Border.all(color: ChatTheme.chipBorder, width: 1),
        ),
        child: Icon(
          Icons.add_reaction_outlined,
          size: 18,
          color: ChatTheme.secondaryText,
        ),
      ),
    );
  }
}
