// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

/// Renders a reaction emoji with the bundled Twemoji reaction assets.
///
/// The asset number is the emoji's 1-based position in
/// [ChatReactionEmoji.all], which is also the NIM quick-comment index. Unknown
/// emojis fall back to the platform glyph so older server payloads still show.
class ReactionEmoji extends StatelessWidget {
  const ReactionEmoji({super.key, required this.emoji, required this.size});

  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    final index = ChatReactionEmoji.indexOf(emoji);
    if (index == null) {
      return _Glyph(emoji: emoji, size: size);
    }
    return SizedBox.square(
      dimension: size,
      child: Image.asset(
        'assets/reaction_emoji/${index.toString().padLeft(3, '0')}.png',
        package: 'chatkit',
        width: size,
        height: size,
        fit: BoxFit.contain,
        semanticLabel: emoji,
        errorBuilder: (context, error, stackTrace) =>
            _Glyph(emoji: emoji, size: size),
      ),
    );
  }
}

class _Glyph extends StatelessWidget {
  const _Glyph({required this.emoji, required this.size});

  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: Text(
          emoji,
          style: TextStyle(fontSize: size * .85, height: 1),
        ),
      ),
    );
  }
}
