// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('chat routes have unique names and paths', () {
    final routes = buildUIKitRoutes([
      chatEntryRoute,
      chatSettingsRoute,
      chatPinRoute,
      chatFavoritesRoute,
      chatSearchRoute,
      chatReadStatusRoute,
      chatForwardRoute,
      chatImageRoute,
      chatVideoRoute,
    ]);

    expect(routes, hasLength(9));
    expect(routes.map((route) => route.name).toSet(), hasLength(9));
    expect(
      routes.map((route) => route.path.toLowerCase()).toSet(),
      hasLength(9),
    );
  });
}
