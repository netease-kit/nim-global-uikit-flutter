// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatkit/src/chat_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 9, 18, 30);

  test('same day shows HH:mm', () {
    expect(
      formatChatTimestamp(DateTime(2026, 12, 9, 10, 37), now: now),
      '10:37',
    );
  });

  test('another day in the same year shows MM-dd HH:mm', () {
    expect(
      formatChatTimestamp(DateTime(2026, 12, 8, 10, 37), now: now),
      '12-08 10:37',
    );
  });

  test('another month in the same year shows MM-dd HH:mm', () {
    expect(
      formatChatTimestamp(DateTime(2026, 11, 30, 9, 5), now: now),
      '11-30 09:05',
    );
  });

  test('another year shows yyyy-MM-dd HH:mm', () {
    expect(
      formatChatTimestamp(DateTime(2025, 12, 31, 23, 5), now: now),
      '2025-12-31 23:05',
    );
  });

  test('timestamp separator gap matches the domestic five minutes', () {
    expect(chatTimeSeparatorGap, const Duration(minutes: 5));
  });
}
