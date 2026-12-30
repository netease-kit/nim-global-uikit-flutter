// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatkit/chatkit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {double? width}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: width == null ? child : SizedBox(width: width, child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('the default switch keeps the single chat metrics', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        PillSwitch(value: false, onChanged: (_) {}),
      ),
    );

    expect(tester.getSize(find.byType(PillSwitch)), const Size(46, 28));
  });

  testWidgets('the compact switch matches the group settings frame', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        PillSwitch(value: true, onChanged: (_) {}, compact: true),
      ),
    );

    expect(tester.getSize(find.byType(PillSwitch)), const Size(44, 24));
  });

  testWidgets('a busy switch ignores taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        PillSwitch(
          value: false,
          busy: true,
          onChanged: (_) => taps++,
        ),
      ),
    );

    await tester.tap(find.byType(PillSwitch));
    await tester.pump();
    expect(taps, 0);
  });

  testWidgets('the settings row keeps its 46pt height and ellipsises', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SettingsRow(
          title: 'A very long row title that cannot possibly fit in one line',
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
        width: 375,
      ),
    );

    expect(tester.getSize(find.byType(SettingsRow)).height, 46);
    expect(tester.getSize(find.byType(SettingsRow)).width, 375);
    final text = tester.widget<Text>(find.textContaining('A very long row'));
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('the invite button disables its tap when the cap is reached', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        InviteButton(
          label: 'Add',
          enabled: false,
          onTap: () => taps++,
        ),
      ),
    );

    await tester.tap(find.byType(InviteButton));
    await tester.pump();
    expect(taps, 0);
  });
}
