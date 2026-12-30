import 'package:chatkit/src/audio_waveform.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('voiceLabelMs', () {
    test('shows the full length before playback starts', () {
      expect(
        voiceLabelMs(durationMs: 12000, positionMs: 0, progress: 0),
        12000,
      );
    });

    test('counts down while playing', () {
      expect(
        voiceLabelMs(durationMs: 12000, positionMs: 3000, progress: .25),
        9000,
      );
      expect(
        voiceLabelMs(durationMs: 12000, positionMs: 11000, progress: .92),
        1000,
      );
    });

    test('keeps counting down when paused midway', () {
      expect(
        voiceLabelMs(durationMs: 12000, positionMs: 6000, progress: .5),
        6000,
      );
    });

    test('returns to the full length once finished', () {
      expect(
        voiceLabelMs(durationMs: 12000, positionMs: 0, progress: 1),
        12000,
      );
    });

    test('never goes negative', () {
      expect(
        voiceLabelMs(durationMs: 1000, positionMs: 1500, progress: .9),
        0,
      );
    });
  });

  group('voiceBubbleWidth', () {
    test('keeps short takes at the minimum width', () {
      expect(voiceBubbleWidth(durationMs: 1000, screenWidth: 402), 156);
      expect(voiceBubbleWidth(durationMs: 2000, screenWidth: 402), 156);
    });

    test('adds eight points for every extra second', () {
      expect(voiceBubbleWidth(durationMs: 7000, screenWidth: 402), 196);
      expect(voiceBubbleWidth(durationMs: 12000, screenWidth: 402), 236);
    });

    test('grows with duration and caps at the bubble width', () {
      final widths = [1000, 5000, 10000, 20000, 60000]
          .map((ms) => voiceBubbleWidth(durationMs: ms, screenWidth: 402))
          .toList();
      for (var i = 1; i < widths.length; i++) {
        expect(widths[i], greaterThanOrEqualTo(widths[i - 1]));
      }
      expect(widths.last, closeTo(402 * .72, .01));
      expect(
        voiceBubbleWidth(durationMs: 60000, screenWidth: 1000),
        300,
      );
    });

    test('never exceeds a very narrow screen', () {
      expect(voiceBubbleWidth(durationMs: 60000, screenWidth: 200), 144);
    });
  });

  group('levelFromDecibels', () {
    test('silence stays near the floor', () {
      expect(AudioWaveforms.levelFromDecibels(-60), lessThan(.1));
    });

    test('peak reaches full height', () {
      expect(AudioWaveforms.levelFromDecibels(0), closeTo(1, .01));
    });
  });
}
