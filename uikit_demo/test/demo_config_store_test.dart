// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uikit_demo/config/demo_config_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('persists node and private configuration', () async {
    SharedPreferences.setMockInitialValues({});
    final store = DemoConfigStore();

    await store.saveNode(DemoNode.overseas);
    expect(await store.readNode(), DemoNode.overseas);

    const config = DemoPrivateConfig(
      appkey: 'key',
      link: 'link',
      lbs: 'lbs',
      nosLbs: 'nos-lbs',
      nosUploader: 'uploader',
      nosUploaderHost: 'host',
      nosDownloader: 'downloader',
      module: 'module',
    );
    await store.savePrivateConfig(config);
    final loaded = await store.readPrivateConfig();

    expect(loaded?.appkey, 'key');
    expect(loaded?.link, 'link');
    expect(loaded?.nosDownloader, 'downloader');
    expect(loaded?.module, 'module');
  });

  test('persists push configuration', () async {
    SharedPreferences.setMockInitialValues({});
    final store = DemoConfigStore();

    await store.savePushConfig(true, '{"push":true}');

    expect(await store.readPushEnabled(), isTrue);
    expect(await store.readPushConfig(), '{"push":true}');
  });
}
