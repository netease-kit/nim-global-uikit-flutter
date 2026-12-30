// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:netease_callkit_ui/ne_callkit_ui.dart';
import 'package:uikit_demo/uikit_demo.dart';

import '../chat/demo_chat_capabilities.dart';
import '../l10n/generated/demo_localizations.dart';
import '../settings/demo_settings_controller.dart';
import '../settings/demo_settings_repository.dart';
import '../theme/demo_theme.dart';
import 'demo_session_controller.dart';
import 'login/welcome_page.dart';

/// Mounts the welcome/login flow or the authenticated demo shell.
class AuthGate extends ConsumerWidget {
  /// Creates an auth gate.
  const AuthGate({
    super.key,
    this.pageOverrides = const {},
    this.initialLocation = '/',
    this.skin,
    this.lightTheme,
    this.darkTheme,
    this.additionalLocalizationsDelegates = const [],
    this.supportedLocales,
    this.appTitle = 'CommsEase',
    this.callKitEnabled = true,
  });

  /// Optional host page replacements supplied when mounting the demo.
  final Map<String, GoRouterWidgetBuilder> pageOverrides;

  /// The route to display when the authenticated app starts.
  final String initialLocation;

  final UIKitSkin? skin;
  final ThemeData? lightTheme;
  final ThemeData? darkTheme;
  final List<LocalizationsDelegate<dynamic>> additionalLocalizationsDelegates;
  final List<Locale>? supportedLocales;
  final String appTitle;
  final bool callKitEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    DemoCallBootstrap.configure(enabled: callKitEnabled);
    final session = ref.watch(demoSessionControllerProvider);
    final settings = ref.watch(demoSettingsControllerProvider);
    final data = settings.value ?? const DemoSettingsData();
    final themeMode = themeModeFromName(data.themeMode);
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    UIKitPalette.configure(
      skin: skin ?? UIKitSkinCatalog.find(data.skin),
      themeMode: themeMode,
      platformBrightness: platformBrightness,
    );
    final locale = _localeFor(data.localeCode);
    switch (session.stage) {
      case DemoSessionStage.initializing:
        return _DemoMaterialApp(
          home:
              _SplashPage(message: DemoLocalizations.of(context)?.initializing),
          locale: locale,
          themeMode: themeMode,
          skinId: data.skin,
          skin: skin,
          lightTheme: lightTheme,
          darkTheme: darkTheme,
          additionalLocalizationsDelegates: additionalLocalizationsDelegates,
          supportedLocales: supportedLocales,
          appTitle: appTitle,
          callKitEnabled: callKitEnabled,
        );
      case DemoSessionStage.authenticating:
        return _DemoMaterialApp(
          home: _SplashPage(
            message: DemoLocalizations.of(context)?.loginInProgress,
            showLottie: true,
          ),
          locale: locale,
          themeMode: themeMode,
          skinId: data.skin,
          skin: skin,
          lightTheme: lightTheme,
          darkTheme: darkTheme,
          additionalLocalizationsDelegates: additionalLocalizationsDelegates,
          supportedLocales: supportedLocales,
          appTitle: appTitle,
          callKitEnabled: callKitEnabled,
        );
      case DemoSessionStage.unauthenticated:
        return _DemoMaterialApp(
          home: const WelcomePage(),
          locale: locale,
          themeMode: themeMode,
          skinId: data.skin,
          skin: skin,
          lightTheme: lightTheme,
          darkTheme: darkTheme,
          additionalLocalizationsDelegates: additionalLocalizationsDelegates,
          supportedLocales: supportedLocales,
          appTitle: appTitle,
          callKitEnabled: callKitEnabled,
        );
      case DemoSessionStage.authenticated:
        return UIKitDemoApp(
          pageOverrides: pageOverrides,
          initialLocation: initialLocation,
          locale: locale,
          themeMode: themeMode,
          skinId: data.skin,
          skin: skin,
          lightTheme: lightTheme,
          darkTheme: darkTheme,
          additionalLocalizationsDelegates: additionalLocalizationsDelegates,
          supportedLocales: supportedLocales,
          appTitle: appTitle,
          callKitEnabled: callKitEnabled,
          onLogout: () {
            unawaited(
                ref.read(demoSessionControllerProvider.notifier).logout());
          },
        );
    }
  }
}

class _DemoMaterialApp extends StatelessWidget {
  const _DemoMaterialApp({
    required this.home,
    required this.locale,
    required this.themeMode,
    required this.skinId,
    this.skin,
    this.lightTheme,
    this.darkTheme,
    this.additionalLocalizationsDelegates = const [],
    this.supportedLocales,
    this.appTitle = 'CommsEase',
    this.callKitEnabled = true,
  });

  final Widget home;
  final Locale? locale;
  final ThemeMode themeMode;
  final String skinId;
  final UIKitSkin? skin;
  final ThemeData? lightTheme;
  final ThemeData? darkTheme;
  final List<LocalizationsDelegate<dynamic>> additionalLocalizationsDelegates;
  final List<Locale>? supportedLocales;
  final String appTitle;
  final bool callKitEnabled;

  @override
  Widget build(BuildContext context) {
    final skin = this.skin ?? UIKitSkinCatalog.find(skinId);
    return MaterialApp(
      title: appTitle,
      locale: locale,
      theme: lightTheme ?? DemoTheme.light(tokens: skin.light),
      darkTheme: darkTheme ?? DemoTheme.dark(tokens: skin.dark),
      themeMode: themeMode,
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        ...additionalLocalizationsDelegates,
        DemoLocalizations.delegate,
        if (callKitEnabled) NECallKitUI.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: supportedLocales ?? DemoLocalizations.supportedLocales,
      navigatorObservers: [
        if (callKitEnabled) NECallKitUI.navigatorObserver,
      ],
      builder: (context, child) => UIKitSystemUiScope(
        child: UIKitThemeRebuildScope(
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      home: home,
    );
  }
}

class _SplashPage extends StatelessWidget {
  const _SplashPage({this.message, this.showLottie = false});

  final String? message;
  final bool showLottie;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showLottie)
              Lottie.asset(
                'assets/login_loading.json',
                width: 96,
                height: 96,
                errorBuilder: (_, __, ___) => const CircularProgressIndicator(),
              )
            else
              const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(message ?? DemoLocalizations.of(context)!.initializing),
          ],
        ),
      ),
    );
  }
}

Locale? _localeFor(String code) {
  if (code == 'system') {
    return null;
  }
  return Locale(code);
}
