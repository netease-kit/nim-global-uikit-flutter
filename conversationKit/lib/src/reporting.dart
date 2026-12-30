// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:netease_corekit/report/xkit_report.dart';

const String _reportName = 'conversation_kit_oversea';
const String _reportVersion = '0.1.0';

bool _reported = false;

/// Reports the conversation_kit module initialization once per process.
void reportConversationKitInitialized() {
  if (_reported) {
    return;
  }
  _reported = true;
  XKitReporter().register(
    moduleName: _reportName,
    moduleVersion: _reportVersion,
  );
}
