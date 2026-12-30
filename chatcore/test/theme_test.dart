import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resolves light and dark tokens for each skin', () {
    final defaultSkin = UIKitSkinCatalog.find('default');
    final demoSkin = UIKitSkinCatalog.find('demo');

    expect(defaultSkin.tokensFor(Brightness.light), UIKitTokens.defaultLight);
    expect(defaultSkin.tokensFor(Brightness.dark), UIKitTokens.defaultDark);
    expect(demoSkin.tokensFor(Brightness.light), UIKitTokens.demoLight);
    expect(demoSkin.tokensFor(Brightness.dark), UIKitTokens.demoDark);
  });

  test('unknown skins fall back to the default skin', () {
    expect(UIKitSkinCatalog.find('unknown').id, 'default');
  });

  test('compatibility palette follows the selected skin and brightness', () {
    UIKitPalette.configure(
      skinId: 'demo',
      themeMode: ThemeMode.dark,
      platformBrightness: Brightness.light,
    );

    expect(UIKitPalette.brightness, Brightness.dark);
    expect(UIKitPalette.brand, UIKitTokens.demoDark.brand);

    UIKitPalette.configure(
      skinId: 'default',
      themeMode: ThemeMode.light,
      platformBrightness: Brightness.dark,
    );
    expect(UIKitPalette.brightness, Brightness.light);
    expect(UIKitPalette.brand, UIKitTokens.defaultLight.brand);
  });

  test('default light flag and revision follow palette changes', () {
    UIKitPalette.configure(
      skinId: 'default',
      themeMode: ThemeMode.light,
      platformBrightness: Brightness.light,
    );
    expect(UIKitPalette.isDefaultLight, isTrue);
    final before = UIKitPalette.revision;

    UIKitPalette.configure(
      skinId: 'demo',
      themeMode: ThemeMode.light,
      platformBrightness: Brightness.light,
    );
    expect(UIKitPalette.isDefaultLight, isFalse);
    expect(UIKitPalette.revision, greaterThan(before));

    UIKitPalette.configure(
      skinId: 'default',
      themeMode: ThemeMode.light,
      platformBrightness: Brightness.light,
    );
    expect(UIKitPalette.isDefaultLight, isTrue);
  });
}
