// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

typedef DemoNotificationHandler = void Function(
  String conversationId,
  String conversationType,
);

/// Bridge for host push handlers to open a chat inside the demo shell.
abstract final class DemoNotificationRouter {
  static DemoNotificationHandler? _handler;

  static void register(DemoNotificationHandler handler) {
    _handler = handler;
  }

  static void unregister(DemoNotificationHandler handler) {
    if (identical(_handler, handler)) {
      _handler = null;
    }
  }

  static void handle(String conversationId, String conversationType) {
    _handler?.call(conversationId, conversationType);
  }
}
