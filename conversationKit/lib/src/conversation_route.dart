// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'conversation_page.dart';
import 'reporting.dart';

/// Builds the conversation entry route.
UIKitRouteDefinition conversationEntryRoute() {
  reportConversationKitInitialized();
  return UIKitRouteDefinition(
    name: UIKitRouteNames.conversations,
    path: UIKitRoutePaths.conversations,
    defaultBuilder: (context, state) => const ConversationPage(),
  );
}
