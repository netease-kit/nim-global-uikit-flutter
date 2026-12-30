// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

/// Figma: an 18x19.5 filled play triangle, or two 4.5x19 bars while playing.
class AudioGlyph extends StatelessWidget {
  const AudioGlyph({super.key, required this.playing, required this.color});

  final bool playing;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(playing ? 13.5 : 18, playing ? 19 : 19.5),
      painter: _AudioGlyphPainter(playing: playing, color: color),
    );
  }
}

class _AudioGlyphPainter extends CustomPainter {
  const _AudioGlyphPainter({required this.playing, required this.color});

  final bool playing;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    if (playing) {
      const barWidth = 4.5;
      const gap = 4.5;
      final radius = Radius.circular(barWidth / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, barWidth, size.height),
          radius,
        ),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barWidth + gap, 0, barWidth, size.height),
          radius,
        ),
        paint,
      );
      return;
    }
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_AudioGlyphPainter oldDelegate) =>
      oldDelegate.playing != playing || oldDelegate.color != color;
}

/// The bar track inside a voice bubble.
///
/// Figma encodes playback progress in each bar's alpha: bars before the
/// playhead are pure white, the rest sit at 50%. A track that has not started
/// (or has finished) is drawn fully bright.
class AudioWaveform extends StatelessWidget {
  const AudioWaveform({
    super.key,
    required this.levels,
    required this.color,
    this.progress = 0,
  });

  final List<double> levels;
  final Color color;

  /// 0 = nothing played yet, 1 = finished.
  final double progress;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AudioWaveformPainter(
        levels: levels,
        color: color,
        progress: progress,
      ),
      size: const Size.fromHeight(32),
    );
  }
}

class _AudioWaveformPainter extends CustomPainter {
  const _AudioWaveformPainter({
    required this.levels,
    required this.color,
    required this.progress,
  });

  final List<double> levels;
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const barWidth = 2.0;
    const pitch = 6.0;
    // Figma bars run from 4pt to 18pt inside the 32pt row.
    const minHeight = 4.0;
    const maxHeight = 18.0;
    const playedAlpha = 1.0;
    const pendingAlpha = .5;
    final count = (size.width / pitch).floor().clamp(1, levels.length);
    final step = levels.length / count;
    final mid = size.height / 2;
    final played = Paint()..color = color.withValues(alpha: playedAlpha);
    final pending = Paint()..color = color.withValues(alpha: pendingAlpha);
    final untouched = progress <= 0 || progress >= 1;
    for (var i = 0; i < count; i++) {
      final level = levels[(i * step).floor().clamp(0, levels.length - 1)];
      final height = minHeight + level * (maxHeight - minHeight);
      final isPlayed = untouched || (i / count) <= progress;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * pitch, mid - height / 2, barWidth, height),
          const Radius.circular(1),
        ),
        isPlayed ? played : pending,
      );
    }
  }

  @override
  bool shouldRepaint(_AudioWaveformPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.levels != levels;
}
