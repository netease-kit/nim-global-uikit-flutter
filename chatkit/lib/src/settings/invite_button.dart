// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

import '../chat_theme.dart';

/// Dashed circle holding a plus icon, used as the invite / add entry.
///
/// Shared by the single chat settings card and the group member strip.
class InviteButton extends StatelessWidget {
  const InviteButton({
    super.key,
    required this.label,
    this.size = 42,
    this.enabled = true,
    this.onTap,
    this.filled = false,
  });

  final String label;
  final double size;
  final bool enabled;
  final VoidCallback? onTap;

  /// Group settings use the solid Figma disc; the single chat settings card
  /// keeps the dashed circle.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: filled
            ? Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: ChatTheme.groupPageBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add,
                  size: size * .48,
                  color: enabled
                      ? ChatTheme.incomingText
                      : ChatTheme.inviteDisabled,
                ),
              )
            : CustomPaint(
                painter: _DashedCirclePainter(
                  color: enabled
                      ? ChatTheme.inviteDisabled
                      : ChatTheme.inviteBorderDisabled,
                ),
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Icon(
                    Icons.add,
                    size: size * .48,
                    color: enabled
                        ? ChatTheme.inviteIcon
                        : ChatTheme.inviteDisabled,
                  ),
                ),
              ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rect = Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1);
    const segments = 24;
    final sweep = 6.283185307179586 / segments;
    for (var i = 0; i < segments; i++) {
      canvas.drawArc(rect, i * sweep, sweep * .55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color;
}
