// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:io';

import 'package:nim_core_v2/nim_core.dart';

import '../config/demo_config_store.dart';
import 'demo_config.dart';
import 'demo_session.dart';

/// Initializes NIM and logs the demo account in and out.
abstract final class DemoNimBootstrap {
  static Future<void>? _initialization;

  /// Initializes NIM once for the demo process.
  static Future<void> ensureInitialized() {
    return _initialization ??= _initialize();
  }

  /// The app key NIM was initialized with, reused by host capabilities such
  /// as callkit so both SDKs target the same application.
  static Future<String> resolveAppKey() async {
    final configStore = DemoConfigStore();
    final privateConfig = await configStore.readPrivateConfig();
    return privateConfig != null && privateConfig.appkey.isNotEmpty
        ? privateConfig.appkey
        : DemoConfig.appKey;
  }

  static Future<void> _initialize() async {
    if (NimCore.instance.isInitialized) {
      return;
    }
    final configStore = DemoConfigStore();
    final node = await configStore.readNode();
    final privateConfig = await configStore.readPrivateConfig();
    final appKey = await resolveAppKey();
    if (appKey.isEmpty) {
      throw const DemoAuthException(
        'NIM_APP_KEY is required. Pass --dart-define=NIM_APP_KEY=... '
        'or configure a private node.',
      );
    }
    final serverConfig = node == DemoNode.private && privateConfig != null
        ? NIMServerConfig(
            module: privateConfig.module.isEmpty ? null : privateConfig.module,
            lbs: privateConfig.lbs.isEmpty ? null : privateConfig.lbs,
            defaultLink: privateConfig.link.isEmpty ? null : privateConfig.link,
            nosUploadLbs:
                privateConfig.nosLbs.isEmpty ? null : privateConfig.nosLbs,
            nosUploadDefaultLink: privateConfig.nosUploader.isEmpty
                ? null
                : privateConfig.nosUploader,
            nosUpload: privateConfig.nosUploaderHost.isEmpty
                ? null
                : privateConfig.nosUploaderHost,
            nosDownload: privateConfig.nosDownloader.isEmpty
                ? null
                : privateConfig.nosDownloader,
          )
        : null;
    final NIMSDKOptions options;
    if (Platform.isAndroid) {
      options = NIMAndroidSDKOptions(
        appKey: appKey,
        serverConfig: serverConfig,
        shouldSyncStickTopSessionInfos: true,
        enableTeamMessageReadReceipt: true,
      );
    } else {
      options = NIMIOSSDKOptions(
        appKey: appKey,
        serverConfig: serverConfig,
        shouldSyncStickTopSessionInfos: true,
        // Group read receipts must be enabled at SDK init as well; otherwise
        // outgoing group messages never receive read-count updates.
        enableTeamMessageReadReceipt: true,
      );
    }
    final result = await NimCore.instance.initialize(options);
    if (!result.isSuccess) {
      _initialization = null;
      throw DemoAuthException(
        result.errorDetails ?? 'Failed to initialize NIM.',
      );
    }
  }

  /// Logs [session] into NIM.
  static Future<void> login(
    DemoSession session, {
    bool offline = false,
    Duration timeout = const Duration(seconds: 60),
  }) async {
    await ensureInitialized();
    final result = await NimCore.instance.loginService
        .login(
          session.imAccid,
          session.imToken,
          NIMLoginOption(
            syncLevel: NIMDataSyncLevel.dataSyncLevelBasic,
            offlineMode: offline,
          ),
        )
        .timeout(timeout);
    // 191008 is treated as a successful offline login by the platform.
    if (result.code == 191008) {
      return;
    }
    if (!result.isSuccess) {
      throw DemoAuthException(
          result.errorDetails ?? 'Failed to log in to NIM.');
    }
  }

  /// Logs the current NIM account out.
  static Future<void> logout() async {
    if (!NimCore.instance.isInitialized) {
      return;
    }
    await NimCore.instance.loginService.logout();
  }
}
