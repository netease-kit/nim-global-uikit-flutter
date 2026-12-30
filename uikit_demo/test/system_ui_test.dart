// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uikit_demo/theme/demo_theme.dart';

void main() {
  test('light pages use dark system bar icons without a contrast scrim', () {
    final style = UIKitSystemUi.forBrightness(Brightness.light);

    expect(style.statusBarColor, const Color(0x00000000));
    expect(style.statusBarIconBrightness, Brightness.dark);
    expect(style.statusBarBrightness, Brightness.light);
    expect(style.systemStatusBarContrastEnforced, isFalse);
    expect(style.systemNavigationBarColor, const Color(0x00000000));
    expect(style.systemNavigationBarIconBrightness, Brightness.dark);
    expect(style.systemNavigationBarContrastEnforced, isFalse);
  });

  test('dark pages use light system bar icons', () {
    final style = UIKitSystemUi.forBrightness(Brightness.dark);

    expect(style.statusBarIconBrightness, Brightness.light);
    expect(style.statusBarBrightness, Brightness.dark);
    expect(style.systemNavigationBarIconBrightness, Brightness.light);
  });

  test('app bars inherit readable status bar icons in both modes', () {
    final light = DemoTheme.light().appBarTheme.systemOverlayStyle;
    final dark = DemoTheme.dark().appBarTheme.systemOverlayStyle;

    expect(light?.statusBarIconBrightness, Brightness.dark);
    expect(light?.systemStatusBarContrastEnforced, isFalse);
    expect(dark?.statusBarIconBrightness, Brightness.light);
    expect(dark?.systemStatusBarContrastEnforced, isFalse);
  });

  testWidgets('restores the page status bar style after a dark bar pops', (
    tester,
  ) async {
    final calls = _recordOverlayStyles(tester);

    await tester.pumpWidget(
      MaterialApp(
        theme: DemoTheme.light(),
        builder: (context, child) => UIKitSystemUiScope(child: child!),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: AppBar(
                        title: const Text('detail'),
                        systemOverlayStyle: SystemUiOverlayStyle.light,
                      ),
                      body: const SizedBox.shrink(),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // No app bar on this page: the root scope owns the status bar.
    expect(calls, isNotEmpty);
    expect(_iconBrightness(calls.last), Brightness.dark);
    expect(calls.last['systemStatusBarContrastEnforced'], isFalse);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(_iconBrightness(calls.last), Brightness.light);

    // Popping must bring the readable icons back instead of keeping the
    // transparent bar's light icons on a white page.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_iconBrightness(calls.last), Brightness.dark);
  });
}

List<Map<dynamic, dynamic>> _recordOverlayStyles(WidgetTester tester) {
  final calls = <Map<dynamic, dynamic>>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'SystemChrome.setSystemUIOverlayStyle') {
        calls.add(Map<dynamic, dynamic>.from(call.arguments as Map));
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}

Brightness _iconBrightness(Map<dynamic, dynamic> call) {
  return call['statusBarIconBrightness'] == 'Brightness.dark'
      ? Brightness.dark
      : Brightness.light;
}
