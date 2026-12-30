// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:shared_preferences/shared_preferences.dart';

/// Persisted demo settings.
class DemoSettingsData {
  const DemoSettingsData({
    this.localeCode = 'system',
    this.themeMode = 'system',
    this.skin = 'default',
    this.readReceipt = true,
    this.earpieceMode = false,
    this.notificationEnabled = true,
    this.ringEnabled = true,
    this.vibrateEnabled = true,
    this.notificationDetail = true,
    this.translationTarget = 'en',
    this.autoTranslate = false,
    this.autoTranslateTimestamp = 0,
    this.tabIndex = 0,
  });

  final String localeCode;
  final String themeMode;
  final String skin;
  final bool readReceipt;
  final bool earpieceMode;
  final bool notificationEnabled;
  final bool ringEnabled;
  final bool vibrateEnabled;
  final bool notificationDetail;
  final String translationTarget;
  final bool autoTranslate;
  final int autoTranslateTimestamp;
  final int tabIndex;

  DemoSettingsData copyWith({
    String? localeCode,
    String? themeMode,
    String? skin,
    bool? readReceipt,
    bool? earpieceMode,
    bool? notificationEnabled,
    bool? ringEnabled,
    bool? vibrateEnabled,
    bool? notificationDetail,
    String? translationTarget,
    bool? autoTranslate,
    int? autoTranslateTimestamp,
    int? tabIndex,
  }) {
    return DemoSettingsData(
      localeCode: localeCode ?? this.localeCode,
      themeMode: themeMode ?? this.themeMode,
      skin: skin ?? this.skin,
      readReceipt: readReceipt ?? this.readReceipt,
      earpieceMode: earpieceMode ?? this.earpieceMode,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      ringEnabled: ringEnabled ?? this.ringEnabled,
      vibrateEnabled: vibrateEnabled ?? this.vibrateEnabled,
      notificationDetail: notificationDetail ?? this.notificationDetail,
      translationTarget: translationTarget ?? this.translationTarget,
      autoTranslate: autoTranslate ?? this.autoTranslate,
      autoTranslateTimestamp:
          autoTranslateTimestamp ?? this.autoTranslateTimestamp,
      tabIndex: tabIndex ?? this.tabIndex,
    );
  }
}

/// SharedPreferences-backed demo settings store.
class DemoSettingsRepository {
  static const _localeKey = 'demo.settings.locale';
  static const _themeKey = 'demo.settings.theme';
  static const _skinKey = 'demo.settings.skin';
  static const _readReceiptKey = 'demo.settings.read_receipt';
  static const _readReceiptDefaultKey =
      'demo.settings.read_receipt_default_on_v2';
  static const _earpieceKey = 'demo.settings.earpiece';
  static const _notifyKey = 'demo.settings.notify';
  static const _ringKey = 'demo.settings.ring';
  static const _vibrateKey = 'demo.settings.vibrate';
  static const _detailKey = 'demo.settings.notify_detail';
  static const _translationKey = 'demo.settings.translation_target';
  static const _autoTranslateKey = 'demo.settings.auto_translate';
  static const _autoTranslateAtKey = 'demo.settings.auto_translate_at';
  static const _tabKey = 'demo.settings.tab';

  Future<DemoSettingsData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final localeCode = prefs.getString(_localeKey) ?? 'system';
    final themeMode = prefs.getString(_themeKey) ?? 'system';
    final skin = prefs.getString(_skinKey) ?? 'default';
    // Older installs may have persisted the read-receipt switch as off while
    // the feature was still being built. Enable it once after this upgrade so
    // group read receipts are on by default for testing; later user changes
    // through the settings switch keep persisting normally.
    final readReceiptMigrated = prefs.getBool(_readReceiptDefaultKey) ?? false;
    if (!readReceiptMigrated) {
      await prefs.setBool(_readReceiptKey, true);
      await prefs.setBool(_readReceiptDefaultKey, true);
    }
    return DemoSettingsData(
      localeCode: supportedLocaleCodes.contains(localeCode) ? localeCode : 'en',
      themeMode: supportedThemeModes.contains(themeMode) ? themeMode : 'system',
      skin: supportedSkinIds.contains(skin) ? skin : 'default',
      readReceipt:
          readReceiptMigrated ? (prefs.getBool(_readReceiptKey) ?? true) : true,
      earpieceMode: prefs.getBool(_earpieceKey) ?? false,
      notificationEnabled: prefs.getBool(_notifyKey) ?? true,
      ringEnabled: prefs.getBool(_ringKey) ?? true,
      vibrateEnabled: prefs.getBool(_vibrateKey) ?? true,
      notificationDetail: prefs.getBool(_detailKey) ?? true,
      translationTarget: prefs.getString(_translationKey) ?? 'en',
      autoTranslate: prefs.getBool(_autoTranslateKey) ?? false,
      autoTranslateTimestamp: prefs.getInt(_autoTranslateAtKey) ?? 0,
      tabIndex: prefs.getInt(_tabKey) ?? 0,
    );
  }

  static const supportedLocaleCodes = <String>{
    'system',
    'zh',
    'en',
    'fr',
    'ja',
    'ar',
  };

  static const supportedThemeModes = <String>{'system', 'light', 'dark'};

  static const supportedSkinIds = <String>{'default', 'demo'};

  Future<void> save(DemoSettingsData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, data.localeCode);
    await prefs.setString(_themeKey, data.themeMode);
    await prefs.setString(_skinKey, data.skin);
    await prefs.setBool(_readReceiptKey, data.readReceipt);
    await prefs.setBool(_earpieceKey, data.earpieceMode);
    await prefs.setBool(_notifyKey, data.notificationEnabled);
    await prefs.setBool(_ringKey, data.ringEnabled);
    await prefs.setBool(_vibrateKey, data.vibrateEnabled);
    await prefs.setBool(_detailKey, data.notificationDetail);
    await prefs.setString(_translationKey, data.translationTarget);
    await prefs.setBool(_autoTranslateKey, data.autoTranslate);
    await prefs.setInt(_autoTranslateAtKey, data.autoTranslateTimestamp);
    await prefs.setInt(_tabKey, data.tabIndex);
  }
}
