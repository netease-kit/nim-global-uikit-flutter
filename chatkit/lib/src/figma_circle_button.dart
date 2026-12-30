// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'chat_theme.dart';

/// The 44pt glass circle used by the Figma navigation bars.
///
/// Figma stacks four translucent white/grey fills, a hairline light border, a
/// soft drop shadow and a backdrop blur; the flat 82% white version read as a
/// plain white disc. Shared by the chat header and the group settings pages.
class FigmaCircleButton extends StatelessWidget {
  const FigmaCircleButton({
    super.key,
    required this.asset,
    required this.onPressed,
    this.iconSize,
  });

  /// File name under `assets/icons/`, for example `chat_back.svg`.
  final String asset;
  final VoidCallback onPressed;

  /// Optional icon size override; defaults to 24 (18 for the more icon).
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final more = asset == 'chat_more.svg';
    final size = iconSize ?? (more ? 18.0 : 24.0);
    return SizedBox(
      width: 44,
      height: 44,
      child: ClipOval(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  ChatTheme.glassGradientStart,
                  ChatTheme.glassGradientEnd,
                ],
              ),
              border: Border.all(
                color: ChatTheme.glassBorder,
                width: .8,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .12),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: Center(
                  child: SvgPicture.asset(
                    'assets/icons/$asset',
                    package: 'chatkit',
                    width: size,
                    height: size,
                    colorFilter: ColorFilter.mode(
                      ChatTheme.incomingText,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
