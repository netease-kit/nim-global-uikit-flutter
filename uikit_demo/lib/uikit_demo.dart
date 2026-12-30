// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:contact_kit/contact_kit.dart';
import 'package:conversation_kit/conversation_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:netease_callkit_ui/ne_callkit_ui.dart';

import 'chat/demo_chat_capabilities.dart';
import 'home/demo_home_shell.dart';
import 'l10n/generated/demo_localizations.dart';
import 'theme/demo_theme.dart';

GoRouter _buildDemoRouter({
  required Map<String, GoRouterWidgetBuilder> pageOverrides,
  required String initialLocation,
  required bool callKitEnabled,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    observers: [
      if (callKitEnabled) NECallKitUI.navigatorObserver,
    ],
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const DemoHomeShell(),
      ),
      ...buildUIKitRoutes([
        chatEntryRoute,
        chatSettingsRoute,
        groupPermissionRoute,
        groupAvatarRoute,
        groupNameRoute,
        groupIntroRoute,
        groupNicknameRoute,
        groupMarkRoute,
        chatPinRoute,
        chatFavoritesRoute,
        chatSearchRoute,
        chatReadStatusRoute,
        chatForwardRoute,
        chatImageRoute,
        chatVideoRoute,
        conversationEntryRoute(),
        contactSearchRoute,
        contactEntryRoute,
        contactVerificationRoute,
        addFriendRoute,
        contactBlacklistRoute,
        contactProfileRoute,
        contactTeamsRoute,
        contactTeamProfileRoute,
        teamMembersRoute,
        teamManagementRoute,
        teamManagersRoute,
        teamMemberPickerRoute,
        joinGroupRoute,
        discussionGroupRoute,
        advancedGroupRoute,
        contactSelectorRoute,
        myProfileRoute,
      ], pageOverrides: pageOverrides),
    ],
  );
}

/// The runnable demo application.
class UIKitDemoApp extends StatefulWidget {
  /// Creates a demo application.
  const UIKitDemoApp({
    super.key,
    this.pageOverrides = const {},
    this.initialLocation = '/',
    this.locale,
    this.themeMode = ThemeMode.system,
    this.skinId = 'default',
    this.skin,
    this.lightTheme,
    this.darkTheme,
    this.additionalLocalizationsDelegates = const [],
    this.supportedLocales,
    this.appTitle = 'CommsEase',
    this.callKitEnabled = true,
    this.onLogout,
    this.teamCapabilityConfig = const TeamCapabilityConfig(),
  });

  /// Optional host page replacements supplied when mounting this app.
  final Map<String, GoRouterWidgetBuilder> pageOverrides;

  /// The route to display when the app starts.
  final String initialLocation;

  /// Optional locale override for the demo application.
  final Locale? locale;

  /// Optional theme mode override for the demo application.
  final ThemeMode themeMode;

  /// The skin id used when [skin] is not supplied.
  final String skinId;

  /// Optional host-defined skin. This takes precedence over [skinId].
  final UIKitSkin? skin;

  /// Optional host themes. When omitted, themes are generated from the skin.
  final ThemeData? lightTheme;
  final ThemeData? darkTheme;

  /// Extra delegates, such as host localization override delegates.
  /// They are inserted before the Kit defaults.
  final List<LocalizationsDelegate<dynamic>> additionalLocalizationsDelegates;

  /// Locales advertised by the host. Defaults to the Demo locales.
  final List<Locale>? supportedLocales;

  /// Application title used by the demo shell.
  final String appTitle;

  /// Whether the Demo shell should register the optional CallKit UI hooks.
  final bool callKitEnabled;

  /// Optional logout callback shown on the demo home page.
  final VoidCallback? onLogout;

  /// Default host capability gates for group-management pages.
  final TeamCapabilityConfig teamCapabilityConfig;

  @override
  State<UIKitDemoApp> createState() => _UIKitDemoAppState();
}

class _UIKitDemoAppState extends State<UIKitDemoApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = _buildDemoRouter(
      pageOverrides: widget.pageOverrides,
      initialLocation: widget.initialLocation,
      callKitEnabled: widget.callKitEnabled,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    DemoCallBootstrap.configure(enabled: widget.callKitEnabled);
    final skin = widget.skin ?? UIKitSkinCatalog.find(widget.skinId);
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    UIKitPalette.configure(
      skin: skin,
      themeMode: widget.themeMode,
      platformBrightness: platformBrightness,
    );
    return ProviderScope(
      overrides: [
        teamCapabilityConfigProvider
            .overrideWithValue(widget.teamCapabilityConfig),
      ],
      child: MaterialApp.router(
        title: widget.appTitle,
        locale: widget.locale,
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
          ...widget.additionalLocalizationsDelegates,
          DemoLocalizations.delegate,
          ChatKitLocalizations.delegate,
          ConversationKitLocalizations.delegate,
          ContactKitLocalizations.delegate,
          if (widget.callKitEnabled) NECallKitUI.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales:
            widget.supportedLocales ?? DemoLocalizations.supportedLocales,
        theme: widget.lightTheme ?? DemoTheme.light(tokens: skin.light),
        darkTheme: widget.darkTheme ?? DemoTheme.dark(tokens: skin.dark),
        themeMode: widget.themeMode,
        // Keeps the status and navigation bar icons readable on pages without an
        // app bar, and restores them after a page with its own app bar pops.
        builder: (context, child) => UIKitSystemUiScope(
          child: UIKitThemeRebuildScope(
            child: child ?? const SizedBox.shrink(),
          ),
        ),
        routerConfig: _router,
      ),
    );
  }
}
