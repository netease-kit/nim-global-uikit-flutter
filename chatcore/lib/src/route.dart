// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:go_router/go_router.dart';

import 'reporting.dart';

/// Stable route names shared by the UI Kit packages.
abstract final class UIKitRouteNames {
  /// The chat entry route.
  static const chat = 'uikit.chat';

  /// The conversation entry route.
  static const conversations = 'uikit.conversations';

  /// The contact entry route.
  static const contacts = 'uikit.contacts';

  /// The verification message route.
  static const contactVerification = 'uikit.contacts.verification';

  /// The blacklist route.
  static const contactBlacklist = 'uikit.contacts.blacklist';

  /// The friend profile route.
  static const contactProfile = 'uikit.contacts.profile';

  /// The joined team list route.
  static const contactTeams = 'uikit.contacts.teams';

  /// The team profile route.
  static const contactTeamProfile = 'uikit.contacts.teamProfile';

  /// The generic contact selector route.
  static const contactSelector = 'uikit.contacts.selector';

  /// The advanced-group member list route.
  static const teamMembers = 'uikit.teamMembers';

  /// The advanced-group management route.
  static const teamManagement = 'uikit.teamManagement';

  /// The administrator list route.
  static const teamManagers = 'uikit.teamManagers';

  /// The advanced-group member picker route.
  static const teamMemberPicker = 'uikit.teamMemberPicker';

  /// The current user's profile placeholder route.
  static const myProfile = 'uikit.myProfile';

  /// The add-friend route.
  static const addFriend = 'uikit.addFriend';

  /// The join-group route.
  static const joinGroup = 'uikit.joinGroup';

  /// The discussion-group creation route.
  static const discussionGroup = 'uikit.discussionGroup';

  /// The advanced-group creation route.
  static const advancedGroup = 'uikit.advancedGroup';

  /// The global search route.
  static const search = 'uikit.search';

  /// The chat settings page route.
  static const chatSettings = 'uikit.chat.settings';

  /// The chat PIN page route.
  static const chatPin = 'uikit.chat.pin';

  /// The chat favorites page route.
  static const chatFavorites = 'uikit.chat.favorites';

  /// The chat message search route.
  static const chatSearch = 'uikit.chat.search';

  /// The group message read/unread detail route.
  static const chatReadStatus = 'uikit.chat.readStatus';

  /// The merged-forward detail route.
  static const chatForward = 'uikit.chat.forward';

  /// The chat image viewer route.
  static const chatImage = 'uikit.chat.image';

  /// The chat video player route.
  static const chatVideo = 'uikit.chat.video';

  /// The group permission page route.
  static const groupPermission = 'uikit.chat.group.permission';

  /// The group avatar editor route.
  static const groupAvatar = 'uikit.chat.group.avatar';

  /// The group name editor route.
  static const groupName = 'uikit.chat.group.name';

  /// The group introduction editor route.
  static const groupIntro = 'uikit.chat.group.intro';

  /// The "my nickname in the group" editor route.
  static const groupNickname = 'uikit.chat.group.nickname';

  /// The group mark editor route.
  static const groupMark = 'uikit.chat.group.mark';
}

/// Stable canonical paths shared by the UI Kit packages.
abstract final class UIKitRoutePaths {
  /// The chat entry path.
  static const chat = '/uikit/chat';

  /// The conversation entry path.
  static const conversations = '/uikit/conversations';

  /// The contact entry path.
  static const contacts = '/uikit/contacts';

  /// The verification message path.
  static const contactVerification = '/uikit/contacts/verification';

  /// The blacklist path.
  static const contactBlacklist = '/uikit/contacts/blacklist';

  /// The friend profile path.
  static const contactProfile = '/uikit/contacts/profile';

  /// The joined team list path.
  static const contactTeams = '/uikit/contacts/teams';

  /// The team profile path.
  static const contactTeamProfile = '/uikit/contacts/teams/profile';

  /// The generic contact selector path.
  static const contactSelector = '/uikit/contacts/selector';

  /// The advanced-group member list path.
  static const teamMembers = '/uikit/team/members';

  /// The advanced-group management path.
  static const teamManagement = '/uikit/team/management';

  /// The administrator list path.
  static const teamManagers = '/uikit/team/managers';

  /// The advanced-group member picker path.
  static const teamMemberPicker = '/uikit/team/member-picker';

  /// The current user's profile placeholder path.
  static const myProfile = '/uikit/contacts/me';

  /// The add-friend path.
  static const addFriend = '/uikit/contacts/add-friend';

  /// The join-group path.
  static const joinGroup = '/uikit/contacts/join-group';

  /// The discussion-group creation path.
  static const discussionGroup = '/uikit/contacts/create-discussion-group';

  /// The advanced-group creation path.
  static const advancedGroup = '/uikit/contacts/create-advanced-group';

  /// The global search path.
  static const search = '/uikit/search';

  /// The chat settings page path.
  static const chatSettings = '/uikit/chat/settings';

  /// The chat PIN page path.
  static const chatPin = '/uikit/chat/pin';

  /// The chat favorites page path.
  static const chatFavorites = '/uikit/chat/favorites';

  /// The chat message search path.
  static const chatSearch = '/uikit/chat/search';

  /// The group message read/unread detail path.
  static const chatReadStatus = '/uikit/chat/read-status';

  /// The merged-forward detail path.
  static const chatForward = '/uikit/chat/forward';

  /// The chat image viewer path.
  static const chatImage = '/uikit/chat/image';

  /// The chat video player path.
  static const chatVideo = '/uikit/chat/video';

  /// The group permission page path.
  static const groupPermission = '/uikit/chat/group/permission';

  /// The group avatar editor path.
  static const groupAvatar = '/uikit/chat/group/avatar';

  /// The group name editor path.
  static const groupName = '/uikit/chat/group/name';

  /// The group introduction editor path.
  static const groupIntro = '/uikit/chat/group/intro';

  /// The "my nickname in the group" editor path.
  static const groupNickname = '/uikit/chat/group/nickname';

  /// The group mark editor path.
  static const groupMark = '/uikit/chat/group/mark';
}

/// Stable query parameter names shared by the UI Kit packages.
abstract final class UIKitRouteParams {
  /// The conversation identifier passed to the chat page.
  static const conversationId = 'conversationId';

  /// The conversation kind passed to the chat page.
  static const conversationType = 'conversationType';

  /// The source of a navigation request.
  static const source = 'source';

  /// The maximum number of members for group creation.
  static const maxMembers = 'maxMembers';

  /// The message identifier passed to chat sub-pages.
  static const messageId = 'messageId';

  /// Comma-separated message identifiers for merged forward detail.
  static const messageIds = 'messageIds';

  /// The account identifier passed to a profile page.
  static const accountId = 'accountId';

  /// The team identifier passed to a team profile page.
  static const teamId = 'teamId';

  /// The group type passed to group-management pages.
  static const teamType = 'teamType';

  /// The verification tab to open.
  static const tab = 'tab';

  /// The contact selector mode.
  static const mode = 'mode';

  /// The contact selector tabs.
  static const tabs = 'tabs';

  /// The contact selector presentation.
  static const presentation = 'presentation';

  /// The maximum selection count for the contact selector.
  static const maxSelection = 'maxSelection';

  /// Excluded account identifiers for the contact selector.
  static const excluded = 'excluded';

  /// Whether the team list is in selection mode.
  static const selectMode = 'selectMode';
}

/// Supported initial tabs of the in-conversation message search page.
abstract final class ChatSearchTabs {
  /// Keyword search over all message types.
  static const messages = 'messages';

  /// File messages, optionally filtered by keyword.
  static const documents = 'documents';

  /// Photo and video messages, optionally filtered by keyword.
  static const media = 'media';
}

/// Describes one route exported by a UI Kit package.
class UIKitRouteDefinition {
  /// Creates a route definition.
  const UIKitRouteDefinition({
    required this.name,
    required this.path,
    required this.defaultBuilder,
    this.pageBuilder,
  });

  /// The stable route name used for named navigation and overrides.
  final String name;

  /// The canonical URI path for this route.
  final String path;

  /// The default page builder supplied by the UI Kit package.
  final GoRouterWidgetBuilder defaultBuilder;

  /// An optional route page builder for custom presentation, transitions or
  /// modal routes. Host widget overrides take precedence over this builder.
  final GoRouterPageBuilder? pageBuilder;
}

/// Converts module definitions into routes for the host GoRouter.
///
/// The host may override a module page by its stable route name. Overrides
/// share the route definition's path and receive the same [GoRouterState] as
/// the default page.
List<GoRoute> buildUIKitRoutes(
  Iterable<UIKitRouteDefinition> routes, {
  Map<String, GoRouterWidgetBuilder> pageOverrides = const {},
}) {
  reportChatCoreInitialized();
  final definitions = List<UIKitRouteDefinition>.unmodifiable(routes);
  _validateDefinitions(definitions, pageOverrides);

  return definitions.map(
    (definition) {
      final override = pageOverrides[definition.name];
      return GoRoute(
        name: definition.name,
        path: definition.path,
        builder: override ??
            (definition.pageBuilder == null ? definition.defaultBuilder : null),
        pageBuilder: override == null ? definition.pageBuilder : null,
      );
    },
  ).toList(growable: false);
}

void _validateDefinitions(
  List<UIKitRouteDefinition> definitions,
  Map<String, GoRouterWidgetBuilder> pageOverrides,
) {
  final names = <String>{};
  final paths = <String>{};
  for (final definition in definitions) {
    if (!names.add(definition.name)) {
      throw ArgumentError('Duplicate UI Kit route name: ${definition.name}');
    }
    // go_router 14.x matches paths without considering letter case.
    if (!paths.add(definition.path.toLowerCase())) {
      throw ArgumentError('Duplicate UI Kit route path: ${definition.path}');
    }
  }

  final unknownOverrides = pageOverrides.keys
      .where((name) => !names.contains(name))
      .toList(growable: false);
  if (unknownOverrides.isNotEmpty) {
    throw ArgumentError(
      'Unknown UI Kit route override: ${unknownOverrides.join(', ')}',
    );
  }
}
