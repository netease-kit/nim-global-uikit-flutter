// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

/// Amplitude envelopes for voice messages.
///
/// The recorder samples one level every ~100 ms while recording, so the bars
/// drawn in the composer are the real volume of that take. The same envelope is
/// replayed by the bubble, which is why playback bars line up with what was
/// actually said instead of being decorative noise.
abstract final class AudioWaveforms {
  static final _byKey = <String, List<double>>{};

  /// Number of bars the bubble and the recorder both draw.
  static const barCount = 34;

  /// Converts the recorder's dBFS reading to a 0..1 bar height.
  ///
  /// `record` reports roughly -60 dB (silence) to 0 dB (peak); the curve is
  /// flattened a little so quiet speech still moves the bars.
  static double levelFromDecibels(double decibels) {
    const floor = -45.0;
    if (decibels.isNaN || decibels <= floor) return .08;
    final normalised = ((decibels - floor) / -floor).clamp(0.0, 1.0);
    return .08 + math.pow(normalised, .7) * .92;
  }

  /// Resamples [levels] down to [barCount] bars for display.
  static List<double> resample(List<double> levels) {
    if (levels.isEmpty) return List<double>.filled(barCount, .08);
    if (levels.length == barCount) return List<double>.of(levels);
    return List<double>.generate(barCount, (i) {
      final start = (i * levels.length / barCount).floor();
      final end =
          math.max(start + 1, ((i + 1) * levels.length / barCount).ceil());
      var sum = 0.0;
      for (var j = start; j < end && j < levels.length; j++) {
        sum += levels[j];
      }
      return sum / (end - start).clamp(1, levels.length);
    });
  }

  /// Remembers the envelope of a recording under its file path / url.
  static void store(String? key, List<double> levels) {
    if (key == null || key.isEmpty || levels.isEmpty) return;
    _byKey[key] = resample(levels);
  }

  /// The stored envelope for [key], if this take was recorded in this session.
  static List<double>? lookup(String? key) {
    if (key == null) return null;
    return _byKey[key];
  }

  /// A stable envelope for messages recorded elsewhere (received audio), so the
  /// bars keep the same shape across rebuilds instead of flickering.
  static List<double> fallback(int durationMs) {
    final random = math.Random(durationMs);
    return List<double>.generate(barCount, (i) {
      final envelope = math.sin(i / barCount * math.pi) * .5 + .5;
      return (.18 + random.nextDouble() * .55 * envelope).clamp(.08, 1.0);
    });
  }
}

/// The time label shown in a voice bubble.
///
/// While a take is playing (or paused midway) it counts down the remaining
/// time; once it has not started or has finished it shows the full length, as
/// in the Figma frames.
int voiceLabelMs({
  required int durationMs,
  required int positionMs,
  required double progress,
}) {
  if (progress <= 0 || progress >= 1) return durationMs;
  final remaining = durationMs - positionMs;
  return remaining < 0 ? 0 : remaining;
}

/// Width of a voice bubble for [durationMs] on a [screenWidth]-wide screen.
///
/// The domestic reference makes a two-second bubble 78pt wide, adds 8pt for
/// every extra second and caps it at 265pt. This bubble also carries a play
/// glyph, a waveform and a duration label, so the same duration growth is added
/// to that fixed chrome instead of starting from 78pt.
double voiceBubbleWidth({
  required int durationMs,
  required double screenWidth,
}) {
  // 12pt padding + 32pt glyph + two 12pt gaps + 40pt duration label.
  const chrome = 120.0;
  // The waveform always keeps a few bars, even for a one-second take.
  const minWaveform = 36.0;
  final seconds = (durationMs / 1000).ceil().clamp(1, 60);
  final screenMax = screenWidth * .72;
  final maxWidth = screenMax < 300.0 ? screenMax : 300.0;
  final minWidth = chrome + minWaveform;
  return (minWidth + (seconds - 2).clamp(0, 58) * 8.0)
      .clamp(minWidth < maxWidth ? minWidth : maxWidth, maxWidth);
}
