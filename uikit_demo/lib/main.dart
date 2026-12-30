// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uikit_demo/auth/auth_gate.dart';
import 'package:uikit_demo/chat/demo_chat_capabilities.dart';
import 'package:uikit_demo/l10n/generated/demo_localizations.dart';
import 'package:uikit_demo/settings/demo_settings_controller.dart';
import 'package:uikit_demo/storage/shared_preferences_key_value_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const replaceChatPage = bool.fromEnvironment('UIKIT_DEMO_REPLACE_CHAT');
  runApp(
    ProviderScope(
      overrides: [
        chatCallCapabilityProvider.overrideWithValue(DemoCallCapability()),
        stickerCapabilityProvider.overrideWithValue(DemoStickerCapability()),
        chatPushCapabilityProvider.overrideWithValue(
          const DemoPushCapability(),
        ),
        chatReadReceiptEnabledProvider.overrideWith(
          (ref) =>
              ref.watch(demoSettingsControllerProvider).value?.readReceipt ??
              true,
        ),
        keyValueStoreProvider.overrideWithValue(
          const SharedPreferencesKeyValueStore(),
        ),
      ],
      child: AuthGate(
        pageOverrides: {
          if (replaceChatPage)
            UIKitRouteNames.chat: (context, state) => Scaffold(
                  appBar: AppBar(
                    title: Text(DemoLocalizations.of(context)!.customerChat),
                  ),
                  body: Center(
                    child: Text(state.uri.queryParameters['source'] ?? ''),
                  ),
                ),
        },
      ),
    ),
  );
}
