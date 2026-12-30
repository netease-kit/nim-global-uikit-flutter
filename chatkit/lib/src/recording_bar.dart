// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'chat_theme.dart';
import 'glass_bar.dart';

/// `m:ss` label used by the recording bar.
String formatRecordingDuration(int milliseconds) {
  final totalSeconds = (milliseconds / 1000).ceil();
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

/// Replaces the composer while a take is in progress.
///
/// Figma: a blue pill holding a white round cancel button, the live waveform,
/// the elapsed time and a white send pill.
class RecordingBar extends StatelessWidget {
  const RecordingBar({
    super.key,
    required this.elapsedMs,
    required this.levels,
    required this.cancelling,
    required this.onCancel,
    required this.onSend,
    required this.safeBottom,
    this.replyBar,
  });

  final int elapsedMs;
  final List<double> levels;
  final bool cancelling;
  final VoidCallback onCancel;
  final VoidCallback onSend;
  final double safeBottom;

  /// The reply preview, drawn on the same glass surface as the recording bar.
  final Widget? replyBar;

  @override
  Widget build(BuildContext context) {
    final background = ChatTheme.background;
    final reply = replyBar;
    return GlassBar(
      colors: [
        background,
        background,
        background.withValues(alpha: .6),
        background.withValues(alpha: 0),
      ],
      stops: const [0, .46, .74, .93],
      sigma: ChatTheme.barBlurSigma,
      opaqueAtBottom: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (reply != null) ...[
            reply,
            const SizedBox(height: ChatTheme.replyBarGap),
          ],
          Padding(
            padding: EdgeInsets.only(
              left: 12,
              right: 12,
              bottom: safeBottom + ChatTheme.composerBottomGap,
            ),
            child: Container(
              height: ChatTheme.composerHeight,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: ChatTheme.primary,
                borderRadius: BorderRadius.circular(ChatTheme.bubbleRadius),
              ),
              child: Row(
                children: [
                  _RecordingCircleButton(
                    icon: Icons.delete_outline,
                    onPressed: onCancel,
                    highlighted: cancelling,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CustomPaint(
                      painter: _LiveWaveformPainter(
                        levels: levels,
                        color: ChatTheme.outgoingText,
                      ),
                      size: const Size.fromHeight(20),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatRecordingDuration(elapsedMs),
                    style: TextStyle(
                      color: ChatTheme.outgoingText,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 48,
                    height: 32,
                    child: Material(
                      color: Colors.white,
                      shape: const StadiumBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onSend,
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/icons/chat_send.svg',
                            package: 'chatkit',
                            width: 17,
                            height: 17,
                            colorFilter: ColorFilter.mode(
                              ChatTheme.primary,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordingCircleButton extends StatelessWidget {
  const _RecordingCircleButton({
    required this.icon,
    required this.onPressed,
    this.highlighted = false,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: Material(
        color: highlighted ? const Color(0xFFFF5A5F) : Colors.white,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Icon(icon, size: 19, color: const Color(0xFF555555)),
        ),
      ),
    );
  }
}

/// The rolling waveform shown while recording; the newest sample is on the
/// right and scrolls the older bars out.
class _LiveWaveformPainter extends CustomPainter {
  const _LiveWaveformPainter({required this.levels, required this.color});

  final List<double> levels;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const barWidth = 2.0;
    const gap = 4.0;
    final slot = barWidth + gap;
    final capacity = (size.width / slot).floor().clamp(1, 1 << 20);
    final start = levels.length > capacity ? levels.length - capacity : 0;
    final shown = levels.length > capacity ? levels.sublist(start) : levels;
    final mid = size.height / 2;
    final paint = Paint()..color = color;
    for (var i = 0; i < shown.length; i++) {
      final height = (size.height * shown[i]).clamp(3.0, size.height);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * slot, mid - height / 2, barWidth, height),
          const Radius.circular(1),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LiveWaveformPainter oldDelegate) => true;
}
