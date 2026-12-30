// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:uikit_demo/chat/demo_chat_capabilities.dart';

void main() {
  test('resolves the peer account id from NIM conversation ids', () {
    expect(DemoCallCapability.peerAccountIdOf('p2p|1|a1'), 'a1');
    expect(DemoCallCapability.peerAccountIdOf('p2p:a1'), 'a1');
    expect(DemoCallCapability.peerAccountIdOf('team|1|t1'), isNull);
    expect(DemoCallCapability.peerAccountIdOf('team:t1'), isNull);
    expect(DemoCallCapability.peerAccountIdOf('a1'), 'a1');
    expect(DemoCallCapability.peerAccountIdOf(''), isNull);
  });

  test('disabling the optional CallKit capability hides call availability', () {
    DemoCallBootstrap.configure(enabled: false);
    addTearDown(() => DemoCallBootstrap.configure(enabled: true));

    expect(DemoCallBootstrap.isEnabled, isFalse);
    expect(DemoCallCapability().isAvailable, isFalse);
  });
}
