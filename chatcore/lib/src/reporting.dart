// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:netease_corekit/report/xkit_report.dart';
import 'package:nim_core_v2/nim_core.dart';

const String _reportName = 'chatcore_oversea';
const String _reportVersion = '0.1.0';

bool _reported = false;
bool _reporterInitialized = false;

/// Initializes the shared statistics reporter from the NIM SDK configuration.
///
/// The host owns NIM initialization, so the appKey may not be available until
/// after the module is first used. Calling this again once NIM is initialized
/// makes the queued reports flush.
void initializeUIKitReporter() {
  if (_reporterInitialized) {
    return;
  }
  final appKey = NimCore.instance.sdkOptions?.appKey;
  if (appKey == null || appKey.isEmpty) {
    return;
  }
  _reporterInitialized = true;
  XKitReporter().init(appKey: appKey, imVersion: NimCore.versionName);
}

/// Reports the chatcore module initialization once per process.
void reportChatCoreInitialized() {
  if (_reported) {
    return;
  }
  _reported = true;
  XKitReporter().register(
    moduleName: _reportName,
    moduleVersion: _reportVersion,
  );
}
