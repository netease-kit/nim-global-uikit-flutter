// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:intl/intl.dart';

/// Domestic `ChatUIConfig.showTimeInterval` default: a timestamp separator is
/// inserted when the gap between two adjacent messages is longer than this.
const chatTimeSeparatorGap = Duration(minutes: 5);

/// Formats a chat timestamp the way the domestic client does:
///
/// * another year: `yyyy-MM-dd HH:mm`
/// * another month/day in the current year: `MM-dd HH:mm`
/// * same day: `HH:mm`
///
/// [now] is injectable for tests.
String formatChatTimestamp(DateTime time, {DateTime? now}) {
  final current = now ?? DateTime.now();
  if (current.year != time.year) {
    return DateFormat('yyyy-MM-dd HH:mm').format(time);
  }
  if (current.month != time.month || current.day != time.day) {
    return DateFormat('MM-dd HH:mm').format(time);
  }
  return DateFormat('HH:mm').format(time);
}
