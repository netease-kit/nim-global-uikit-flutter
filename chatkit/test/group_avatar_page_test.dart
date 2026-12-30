// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

TeamSettings _settings({bool canUpdate = true}) {
  return TeamSettings(
    teamId: 'team-1',
    name: 'Skyward Navigator',
    kind: TeamKind.advanced,
    myRole: canUpdate ? TeamRole.owner : TeamRole.member,
    memberCount: 24,
    inviteScope: TeamInviteScope.everyone,
    updateInfoScope:
        canUpdate ? TeamUpdateScope.admins : TeamUpdateScope.admins,
    requireInviteeConsent: true,
    muteAllMembers: false,
  );
}

Future<void> _pumpAvatarPage(WidgetTester tester, TeamSettings settings) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        teamSettingsProvider.overrideWith((ref, teamId) async => settings),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          ChatKitLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
        home: EditGroupAvatarPage(conversationId: 'team|1|team-1'),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 120));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every preset avatar is bundled', () async {
    expect(kGroupAvatarPresets.length, 8);
    for (final path in kGroupAvatarPresets) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(0), reason: path);
    }
  });

  testWidgets('the avatar page matches the creation picker and disables Done', (
    tester,
  ) async {
    await _pumpAvatarPage(tester, _settings());

    expect(find.byKey(const ValueKey('groupAvatarPicker')), findsOneWidget);
    expect(find.text('Avatar'), findsOneWidget);
    expect(find.text('Default Avatar'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(kGroupAvatarPresets.length));
    expect(find.byType(TextField), findsNothing);
    for (var index = 0; index < kGroupAvatarPresets.length; index++) {
      expect(find.byKey(ValueKey('groupAvatarPreset-$index')), findsOneWidget);
    }

    final done = tester.widget<TextButton>(
      find.byKey(const ValueKey('groupAvatarDone')),
    );
    expect(done.onPressed, isNull);
  });

  testWidgets('selecting a preset enables Done and offers shoot / album', (
    tester,
  ) async {
    await _pumpAvatarPage(tester, _settings());

    await tester.tap(find.byKey(const ValueKey('groupAvatarPreset-3')));
    await tester.pump();
    final done = tester.widget<TextButton>(
      find.byKey(const ValueKey('groupAvatarDone')),
    );
    expect(done.onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('groupAvatarCameraMenu')));
    await tester.pumpAndSettle();
    expect(find.text('Shoot'), findsOneWidget);
    expect(find.text('Album'), findsOneWidget);
  });

  testWidgets('a read-only member sees no avatar editing actions', (
    tester,
  ) async {
    await _pumpAvatarPage(tester, _settings(canUpdate: false));

    expect(find.text('Done'), findsNothing);
    expect(find.text('Default Avatar'), findsNothing);
    expect(find.byKey(const ValueKey('groupAvatarCameraMenu')), findsNothing);
    expect(find.byKey(const ValueKey('groupAvatarCancel')), findsOneWidget);
  });
}
