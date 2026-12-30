// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chatcore/chatcore.dart';

import 'demo_settings_repository.dart';

final demoSettingsRepositoryProvider = Provider<DemoSettingsRepository>(
  (ref) => DemoSettingsRepository(),
);

class DemoSettingsController extends AsyncNotifier<DemoSettingsData> {
  DemoSettingsRepository get _repository =>
      ref.read(demoSettingsRepositoryProvider);

  @override
  Future<DemoSettingsData> build() async {
    final data = await _repository.load();
    _applyAppearance(data);
    return data;
  }

  void _applyAppearance(DemoSettingsData data) {
    ref.read(uikitAppearanceControllerProvider.notifier).setState(
          UIKitAppearanceState(
            skinId: data.skin,
            themeMode: themeModeFromName(data.themeMode),
            localeCode: data.localeCode,
          ),
        );
  }

  Future<void> _persist(
    DemoSettingsData Function(DemoSettingsData current) update,
  ) async {
    final previous = state.value;
    if (previous == null) {
      return;
    }
    final next = update(previous);
    state = AsyncData(next);
    _applyAppearance(next);
    try {
      await _repository.save(next);
    } catch (error, stackTrace) {
      state = AsyncData(previous);
      _applyAppearance(previous);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<void> setLocale(String localeCode) {
    return _persist((data) => data.copyWith(localeCode: localeCode));
  }

  Future<void> setThemeMode(ThemeMode mode) {
    return _persist((data) => data.copyWith(themeMode: mode.name));
  }

  Future<void> setSkin(String skin) {
    return _persist((data) => data.copyWith(skin: skin));
  }

  Future<void> setReadReceipt(bool value) {
    return _persist((data) => data.copyWith(readReceipt: value));
  }

  Future<void> setEarpieceMode(bool value) {
    return _persist((data) => data.copyWith(earpieceMode: value));
  }

  Future<void> setNotificationEnabled(bool value) {
    return _persist((data) => data.copyWith(notificationEnabled: value));
  }

  Future<void> setRingEnabled(bool value) {
    return _persist((data) => data.copyWith(ringEnabled: value));
  }

  Future<void> setVibrateEnabled(bool value) {
    return _persist((data) => data.copyWith(vibrateEnabled: value));
  }

  Future<void> setNotificationDetail(bool value) {
    return _persist((data) => data.copyWith(notificationDetail: value));
  }

  Future<void> setTranslationTarget(String language) {
    return _persist((data) => data.copyWith(translationTarget: language));
  }

  Future<void> setAutoTranslate(bool value) {
    return _persist(
      (data) => data.copyWith(
        autoTranslate: value,
        autoTranslateTimestamp:
            value ? DateTime.now().millisecondsSinceEpoch : 0,
      ),
    );
  }

  Future<void> setTabIndex(int index) {
    return _persist((data) => data.copyWith(tabIndex: index));
  }
}

final demoSettingsControllerProvider =
    AsyncNotifierProvider<DemoSettingsController, DemoSettingsData>(
  DemoSettingsController.new,
);

ThemeMode themeModeFromName(String name) {
  return ThemeMode.values.firstWhere(
    (value) => value.name == name,
    orElse: () => ThemeMode.system,
  );
}
