// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Semantic visual tokens shared by all UI Kit modules.
@immutable
class UIKitTokens {
  const UIKitTokens({
    required this.background,
    required this.surface,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
    required this.inputBackground,
    required this.brand,
    required this.danger,
    required this.online,
    required this.incomingBubble,
    required this.outgoingBubble,
    required this.incomingText,
    required this.outgoingText,
    required this.pinnedBackground,
  });

  final Color background;
  final Color surface;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;
  final Color divider;
  final Color inputBackground;
  final Color brand;
  final Color danger;
  final Color online;
  final Color incomingBubble;
  final Color outgoingBubble;
  final Color incomingText;
  final Color outgoingText;
  final Color pinnedBackground;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is UIKitTokens &&
        other.background == background &&
        other.surface == surface &&
        other.card == card &&
        other.textPrimary == textPrimary &&
        other.textSecondary == textSecondary &&
        other.divider == divider &&
        other.inputBackground == inputBackground &&
        other.brand == brand &&
        other.danger == danger &&
        other.online == online &&
        other.incomingBubble == incomingBubble &&
        other.outgoingBubble == outgoingBubble &&
        other.incomingText == incomingText &&
        other.outgoingText == outgoingText &&
        other.pinnedBackground == pinnedBackground;
  }

  @override
  int get hashCode => Object.hash(
        background,
        surface,
        card,
        textPrimary,
        textSecondary,
        divider,
        inputBackground,
        brand,
        danger,
        online,
        incomingBubble,
        outgoingBubble,
        incomingText,
        outgoingText,
        pinnedBackground,
      );

  static const defaultLight = UIKitTokens(
    background: Colors.white,
    surface: Color(0xFFF7F8FA),
    card: Colors.white,
    textPrimary: Color(0xFF1F2329),
    textSecondary: Color(0xFF8A9099),
    divider: Color(0xFFEDEFF2),
    inputBackground: Color(0xFFF2F3F5),
    brand: Color(0xFF0A84FF),
    danger: Color(0xFFE5484D),
    online: Color(0xFF34C759),
    incomingBubble: Color(0xFFF2F3F5),
    outgoingBubble: Color(0xFF0A84FF),
    incomingText: Color(0xFF1F2329),
    outgoingText: Colors.white,
    pinnedBackground: Color(0xFFF7F9FC),
  );

  static const defaultDark = UIKitTokens(
    background: Color(0xFF111214),
    surface: Color(0xFF1A1C1F),
    card: Color(0xFF1F2226),
    textPrimary: Color(0xFFF2F3F5),
    textSecondary: Color(0xFF9AA0A8),
    divider: Color(0xFF2C3036),
    inputBackground: Color(0xFF25292E),
    brand: Color(0xFF4C9AFF),
    danger: Color(0xFFFF6369),
    online: Color(0xFF3DDC84),
    incomingBubble: Color(0xFF25292E),
    outgoingBubble: Color(0xFF4C9AFF),
    incomingText: Color(0xFFF2F3F5),
    outgoingText: Colors.white,
    pinnedBackground: Color(0xFF1F2226),
  );

  /// A second skin used to verify that modules consume semantic tokens.
  static const demoLight = UIKitTokens(
    background: Color(0xFFFFFBF5),
    surface: Color(0xFFFFF3E4),
    card: Colors.white,
    textPrimary: Color(0xFF3E2C1C),
    textSecondary: Color(0xFF8B6F55),
    divider: Color(0xFFE9D6BF),
    inputBackground: Color(0xFFFFF0DB),
    brand: Color(0xFFE47B2C),
    danger: Color(0xFFC43D3D),
    online: Color(0xFF2E9B67),
    incomingBubble: Color(0xFFFFF0DB),
    outgoingBubble: Color(0xFFE47B2C),
    incomingText: Color(0xFF3E2C1C),
    outgoingText: Colors.white,
    pinnedBackground: Color(0xFFFFF5E8),
  );

  static const demoDark = UIKitTokens(
    background: Color(0xFF211A14),
    surface: Color(0xFF2D2118),
    card: Color(0xFF38281D),
    textPrimary: Color(0xFFFFF2E2),
    textSecondary: Color(0xFFD0B397),
    divider: Color(0xFF523A28),
    inputBackground: Color(0xFF443020),
    brand: Color(0xFFFFA05C),
    danger: Color(0xFFFF7770),
    online: Color(0xFF63D69A),
    incomingBubble: Color(0xFF443020),
    outgoingBubble: Color(0xFFFFA05C),
    incomingText: Color(0xFFFFF2E2),
    outgoingText: Color(0xFF211A14),
    pinnedBackground: Color(0xFF38281D),
  );
}

/// A skin contains independent light and dark semantic token sets.
@immutable
class UIKitSkin {
  const UIKitSkin({
    required this.id,
    required this.light,
    required this.dark,
  });

  final String id;
  final UIKitTokens light;
  final UIKitTokens dark;

  UIKitTokens tokensFor(Brightness brightness) {
    return brightness == Brightness.dark ? dark : light;
  }
}

/// Registry of skins available to a host application.
abstract final class UIKitSkinCatalog {
  static const defaultSkin = UIKitSkin(
    id: 'default',
    light: UIKitTokens.defaultLight,
    dark: UIKitTokens.defaultDark,
  );

  static const demoSkin = UIKitSkin(
    id: 'demo',
    light: UIKitTokens.demoLight,
    dark: UIKitTokens.demoDark,
  );

  static const skins = <UIKitSkin>[defaultSkin, demoSkin];

  static UIKitSkin find(String id) {
    return skins.firstWhere(
      (skin) => skin.id == id,
      orElse: () => defaultSkin,
    );
  }
}

/// Runtime appearance values shared by the Demo and UI Kit packages.
@immutable
class UIKitAppearanceState {
  const UIKitAppearanceState({
    this.skinId = 'default',
    this.themeMode = ThemeMode.system,
    this.localeCode = 'system',
  });

  final String skinId;
  final ThemeMode themeMode;
  final String localeCode;

  UIKitAppearanceState copyWith({
    String? skinId,
    ThemeMode? themeMode,
    String? localeCode,
  }) {
    return UIKitAppearanceState(
      skinId: skinId ?? this.skinId,
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
    );
  }
}

class UIKitAppearanceController extends Notifier<UIKitAppearanceState> {
  @override
  UIKitAppearanceState build() => const UIKitAppearanceState();

  void setState(UIKitAppearanceState value) {
    state = value;
  }

  void update({
    String? skinId,
    ThemeMode? themeMode,
    String? localeCode,
  }) {
    state = state.copyWith(
      skinId: skinId,
      themeMode: themeMode,
      localeCode: localeCode,
    );
  }
}

final uikitAppearanceControllerProvider =
    NotifierProvider<UIKitAppearanceController, UIKitAppearanceState>(
  UIKitAppearanceController.new,
);

/// Compatibility palette for modules that have not migrated to context tokens.
abstract final class UIKitPalette {
  static UIKitSkin _skin = UIKitSkinCatalog.defaultSkin;
  static Brightness _brightness = Brightness.light;
  static UIKitTokens _tokens = UIKitTokens.defaultLight;
  static int _revision = 0;

  static UIKitTokens get tokens => _tokens;

  static Brightness get brightness => _brightness;

  /// Changes whenever the resolved semantic tokens change.
  ///
  /// Widgets that read the compatibility palette cannot observe the change on
  /// their own, so [UIKitThemeRebuildScope] uses this counter to trigger a
  /// rebuild of the mounted tree while keeping every page state.
  static int get revision => _revision;

  /// Whether the default light skin is active.
  ///
  /// Modules keep their Figma-specific light colors for this combination and
  /// fall back to the semantic tokens for every other skin or mode.
  static bool get isDefaultLight =>
      _brightness == Brightness.light && _tokens == UIKitTokens.defaultLight;

  static set brightness(Brightness value) {
    final nextTokens = _skin.tokensFor(value);
    final changed = _brightness != value || _tokens != nextTokens;
    _brightness = value;
    _tokens = nextTokens;
    if (changed) {
      _revision++;
    }
  }

  static bool get isDark => brightness == Brightness.dark;

  static void setTokens(UIKitTokens tokens, {Brightness? brightness}) {
    final nextBrightness = brightness ?? _brightness;
    final changed = _tokens != tokens || _brightness != nextBrightness;
    _tokens = tokens;
    _brightness = nextBrightness;
    if (changed) {
      _revision++;
    }
  }

  static void configure({
    String skinId = 'default',
    UIKitSkin? skin,
    required ThemeMode themeMode,
    required Brightness platformBrightness,
  }) {
    final nextSkin = skin ?? UIKitSkinCatalog.find(skinId);
    final nextBrightness = themeMode == ThemeMode.dark
        ? Brightness.dark
        : themeMode == ThemeMode.light
            ? Brightness.light
            : platformBrightness;
    final nextTokens = nextSkin.tokensFor(nextBrightness);
    final changed = _brightness != nextBrightness || _tokens != nextTokens;
    _skin = nextSkin;
    _brightness = nextBrightness;
    _tokens = nextTokens;
    if (changed) {
      _revision++;
    }
  }

  static Color get background => _tokens.background;
  static Color get surface => _tokens.surface;
  static Color get card => _tokens.card;
  static Color get textPrimary => _tokens.textPrimary;
  static Color get textSecondary => _tokens.textSecondary;
  static Color get divider => _tokens.divider;
  static Color get inputBackground => _tokens.inputBackground;
  static Color get brand => _tokens.brand;
  static Color get danger => _tokens.danger;
  static Color get online => _tokens.online;
  static Color get incomingBubble => _tokens.incomingBubble;
  static Color get outgoingBubble => _tokens.outgoingBubble;
  static Color get outgoingText => _tokens.outgoingText;
  static Color get incomingText => _tokens.incomingText;
  static Color get pinnedBackground => _tokens.pinnedBackground;
}

/// Status and navigation bar styling shared by the UI Kit host applications.
///
/// Both system bars stay transparent so the page draws edge to edge, and the
/// platform contrast scrim is disabled: on Android the enforced contrast paints
/// a translucent band above white pages, which reads as a status bar with a
/// different background than the page.
abstract final class UIKitSystemUi {
  /// The system bar style that keeps the clock, signal and battery icons
  /// readable on a page with [brightness].
  static SystemUiOverlayStyle forBrightness(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: const Color(0x00000000),
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: const Color(0x00000000),
      systemNavigationBarDividerColor: const Color(0x00000000),
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  /// The style matching the current [UIKitPalette] brightness.
  static SystemUiOverlayStyle get current =>
      forBrightness(UIKitPalette.brightness);
}

/// Applies [UIKitSystemUi] to every route below [child].
///
/// Mount it from `MaterialApp.builder` so pages without an app bar (the
/// conversation, contacts and login pages) keep readable system bar icons, and
/// so the style is restored after a route with its own app bar is popped.
class UIKitSystemUiScope extends StatelessWidget {
  const UIKitSystemUiScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: UIKitSystemUi.forBrightness(Theme.of(context).brightness),
      child: child,
    );
  }
}

/// Forces mounted widgets to rebuild when the resolved palette changes.
///
/// The UI Kit modules still read colors from [UIKitPalette], which is a plain
/// static palette and therefore cannot mark widgets dirty by itself. This scope
/// is mounted from `MaterialApp.builder`: when the theme changes it marks the
/// mounted subtree for rebuild on the next frame, so every page (including
/// pages kept alive by a router or an `IndexedStack`) picks up the new skin
/// and brightness immediately. Page states are preserved because no route or
/// key is recreated.
class UIKitThemeRebuildScope extends StatefulWidget {
  const UIKitThemeRebuildScope({super.key, required this.child});

  final Widget child;

  @override
  State<UIKitThemeRebuildScope> createState() => _UIKitThemeRebuildScopeState();
}

class _UIKitThemeRebuildScopeState extends State<UIKitThemeRebuildScope> {
  int? _revision;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Depend on the theme so appearance changes notify this scope.
    Theme.of(context);
    final revision = UIKitPalette.revision;
    if (_revision != null && _revision != revision) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        _markSubtreeDirty(context as Element);
      });
    }
    _revision = revision;
  }

  void _markSubtreeDirty(Element element) {
    element.visitChildren((child) {
      if (!child.mounted) {
        return;
      }
      _markSubtreeDirty(child);
      if (!child.dirty) {
        child.markNeedsBuild();
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
