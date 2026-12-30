// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:go_router/go_router.dart';

import 'chat_media_preview.dart';
import 'chat_message_read_status_page.dart';
import 'chat_page.dart';
import 'chat_pin_page.dart';
import 'chat_search_page.dart';
import 'chat_secondary_pages.dart';
import 'group_settings/edit_group_avatar_page.dart';
import 'group_settings/edit_group_intro_page.dart';
import 'group_settings/edit_group_mark_page.dart';
import 'group_settings/edit_group_name_page.dart';
import 'group_settings/edit_my_nickname_page.dart';
import 'group_settings/group_permission_page.dart';
import 'group_settings/group_settings_page.dart';

/// Group settings route.
final chatSettingsRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.chatSettings,
  path: UIKitRoutePaths.chatSettings,
  defaultBuilder: (context, state) {
    final conversationId =
        state.uri.queryParameters[UIKitRouteParams.conversationId] ?? '';
    // Direct chats no longer have a settings entry; the header only carries
    // the profile and call actions, so this route is group-only.
    return GroupSettingsPage(conversationId: conversationId);
  },
);

String _conversationIdOf(GoRouterState state) =>
    state.uri.queryParameters[UIKitRouteParams.conversationId] ?? '';

/// Group permission route.
final groupPermissionRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.groupPermission,
  path: UIKitRoutePaths.groupPermission,
  defaultBuilder: (context, state) {
    final scope = state.uri.queryParameters['scope'];
    return GroupPermissionPage(
      conversationId: _conversationIdOf(state),
      scope: scope == 'updateInfo'
          ? GroupPermissionScope.updateInfo
          : GroupPermissionScope.invite,
    );
  },
);

/// Group avatar editor route.
final groupAvatarRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.groupAvatar,
  path: UIKitRoutePaths.groupAvatar,
  defaultBuilder: (context, state) =>
      EditGroupAvatarPage(conversationId: _conversationIdOf(state)),
);

/// Group name editor route.
final groupNameRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.groupName,
  path: UIKitRoutePaths.groupName,
  defaultBuilder: (context, state) =>
      EditGroupNamePage(conversationId: _conversationIdOf(state)),
);

/// Group introduction editor route.
final groupIntroRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.groupIntro,
  path: UIKitRoutePaths.groupIntro,
  defaultBuilder: (context, state) =>
      EditGroupIntroPage(conversationId: _conversationIdOf(state)),
);

/// "My nickname in the group" editor route.
final groupNicknameRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.groupNickname,
  path: UIKitRoutePaths.groupNickname,
  defaultBuilder: (context, state) =>
      EditMyNicknamePage(conversationId: _conversationIdOf(state)),
);

/// Group mark editor route.
final groupMarkRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.groupMark,
  path: UIKitRoutePaths.groupMark,
  defaultBuilder: (context, state) =>
      EditGroupMarkPage(conversationId: _conversationIdOf(state)),
);

/// PIN page route.
final chatPinRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.chatPin,
  path: UIKitRoutePaths.chatPin,
  defaultBuilder: (context, state) => PinPage(
    conversationId:
        state.uri.queryParameters[UIKitRouteParams.conversationId] ?? '',
  ),
);

/// Favorites page route.
final chatFavoritesRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.chatFavorites,
  path: UIKitRoutePaths.chatFavorites,
  defaultBuilder: (context, state) => const FavoritePage(),
);

/// Message search page route.
final chatSearchRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.chatSearch,
  path: UIKitRoutePaths.chatSearch,
  defaultBuilder: (context, state) => ChatSearchPage(
    conversationId:
        state.uri.queryParameters[UIKitRouteParams.conversationId] ?? '',
    initialTab: state.uri.queryParameters[UIKitRouteParams.tab] ??
        ChatSearchTabs.messages,
  ),
);

/// Group message read/unread detail route.
final chatReadStatusRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.chatReadStatus,
  path: UIKitRoutePaths.chatReadStatus,
  defaultBuilder: (context, state) {
    final detail = state.extra;
    return ChatReadStatusPage(
      conversationId: _conversationIdOf(state),
      messageId: state.uri.queryParameters[UIKitRouteParams.messageId] ?? '',
      initialDetail: detail is ChatTeamMessageReceiptDetail ? detail : null,
    );
  },
);

/// Merged-forward detail route.
final chatForwardRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.chatForward,
  path: UIKitRoutePaths.chatForward,
  defaultBuilder: (context, state) {
    final raw = state.uri.queryParameters[UIKitRouteParams.messageIds] ?? '';
    return ChatForwardDetailPage(
      messageIds: raw
          .split(',')
          .where((value) => value.isNotEmpty)
          .toList(growable: false),
      messageId: state.uri.queryParameters[UIKitRouteParams.messageId],
      payload: state.uri.queryParameters['payload'],
    );
  },
);

/// Image viewer route.
final chatImageRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.chatImage,
  path: UIKitRoutePaths.chatImage,
  defaultBuilder: (context, state) => ChatImageViewerPage(
    conversationId:
        state.uri.queryParameters[UIKitRouteParams.conversationId] ?? '',
    messageId: state.uri.queryParameters[UIKitRouteParams.messageId] ?? '',
  ),
);

/// Video player route.
final chatVideoRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.chatVideo,
  path: UIKitRoutePaths.chatVideo,
  defaultBuilder: (context, state) => ChatVideoPlayerPage(
    conversationId:
        state.uri.queryParameters[UIKitRouteParams.conversationId] ?? '',
    messageId: state.uri.queryParameters[UIKitRouteParams.messageId] ?? '',
  ),
);
