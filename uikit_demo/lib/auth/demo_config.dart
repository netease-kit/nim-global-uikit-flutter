// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:flutter/foundation.dart';

/// Demo-only configuration for NIM and the email auth service.
abstract final class DemoConfig {
  /// The NIM application key supplied at build/run time.
  ///
  /// The source distribution intentionally contains no customer or demo
  /// credential. Pass it with `--dart-define=NIM_APP_KEY=...` or enter it in
  /// the private-node settings page.
  static const appKey = String.fromEnvironment('NIM_APP_KEY');

  /// The auth parent scope, overridable for a customer environment.
  static const parentScope = int.fromEnvironment(
    'NIM_PARENT_SCOPE',
    defaultValue: 2,
  );

  /// The auth scope, overridable for a customer environment.
  static const scope = int.fromEnvironment(
    'NIM_SCOPE',
    defaultValue: 7,
  );

  /// The QA auth environment.
  static const testAuthBaseUrl = 'https://yiyong-user-center-qa.netease.im/';

  /// The production auth environment.
  static const onlineAuthBaseUrl = 'https://yiyong-user-center.netease.im/';

  static const _authEnv = String.fromEnvironment('DEMO_AUTH_ENV');

  /// The auth base URL selected by `DEMO_AUTH_ENV` or the build mode.
  static String get authBaseUrl {
    if (_authEnv == 'online') {
      return onlineAuthBaseUrl;
    }
    if (_authEnv == 'test') {
      return testAuthBaseUrl;
    }
    return kDebugMode ? testAuthBaseUrl : onlineAuthBaseUrl;
  }
}
