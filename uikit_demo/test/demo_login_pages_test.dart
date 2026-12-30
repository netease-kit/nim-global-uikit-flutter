// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uikit_demo/auth/login/account_login_page.dart';
import 'package:uikit_demo/auth/login/phone_login_page.dart';
import 'package:uikit_demo/auth/login/region_select_page.dart';
import 'package:uikit_demo/auth/login/welcome_page.dart';
import 'package:uikit_demo/l10n/generated/demo_localizations.dart';

void main() {
  testWidgets('shows welcome entry points', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            DemoLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: DemoLocalizations.supportedLocales,
          home: const WelcomePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in / Register'), findsNothing);
    expect(find.text('Email sign in'), findsNothing);
    expect(find.text('Sign in with accid and Token'), findsOneWidget);
    expect(find.text('Node selection'), findsNothing);
    expect(find.text('Private configuration'), findsNothing);
    expect(find.text('Terms of Service'), findsNothing);
  });

  testWidgets('opens the manual accid token login from welcome', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            DemoLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: DemoLocalizations.supportedLocales,
          home: const WelcomePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign in with accid and Token'));
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(AppBar, 'Sign in with accid and Token'),
      findsOneWidget,
    );
    expect(find.text('accid'), findsOneWidget);
    expect(find.text('Token'), findsOneWidget);
  });

  testWidgets('validates empty account token login', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            DemoLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: DemoLocalizations.supportedLocales,
          home: const AccountLoginPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('accid and token are required.'), findsOneWidget);
  });

  testWidgets('phone login requires agreement', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            DemoLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: DemoLocalizations.supportedLocales,
          home: const PhoneLoginPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Sign in'),
    );
    expect(button.onPressed, isNull);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    final enabled = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Sign in'),
    );
    expect(enabled.onPressed, isNotNull);
  });

  testWidgets('filters and shows regions', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RegionSelectPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('China'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Japan');
    await tester.pumpAndSettle();

    expect(find.text('Japan'), findsWidgets);
    expect(find.text('China'), findsNothing);
  });
}
