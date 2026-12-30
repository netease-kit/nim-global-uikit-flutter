// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uikit_demo/settings/demo_settings_controller.dart';
import 'package:uikit_demo/settings/demo_settings_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads defaults and persists locale/theme', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final initial = await container.read(demoSettingsControllerProvider.future);
    expect(initial.localeCode, 'system');
    expect(initial.themeMode, 'system');

    await container
        .read(demoSettingsControllerProvider.notifier)
        .setLocale('en');
    await container
        .read(demoSettingsControllerProvider.notifier)
        .setThemeMode(ThemeMode.dark);

    final updated = container.read(demoSettingsControllerProvider).value!;
    expect(updated.localeCode, 'en');
    expect(updated.themeMode, 'dark');
  });

  test('enables read receipts once for existing installs', () async {
    SharedPreferences.setMockInitialValues({
      'demo.settings.read_receipt': false,
    });
    final repository = DemoSettingsRepository();

    final migrated = await repository.load();
    expect(migrated.readReceipt, isTrue);

    await repository.save(migrated.copyWith(readReceipt: false));
    final reloaded = await repository.load();
    expect(reloaded.readReceipt, isFalse);
  });
}
