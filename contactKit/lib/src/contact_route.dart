// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'add_friend_page.dart';
import 'blacklist_page.dart';
import 'contact_home_page.dart';
import 'contact_search_page.dart';
import 'contact_selector_page.dart';
import 'friend_profile_page.dart';
import 'group_creation_page.dart';
import 'my_profile_page.dart';
import 'reporting.dart';
import 'team_list_page.dart';
import 'team_management_pages.dart';
import 'team_profile_page.dart';
import 'team_search_page.dart';
import 'verification_page.dart';

/// The default contact entry route.
final contactEntryRoute = _buildContactEntryRoute();

UIKitRouteDefinition _buildContactEntryRoute() {
  reportContactKitInitialized();
  return UIKitRouteDefinition(
    name: UIKitRouteNames.contacts,
    path: UIKitRoutePaths.contacts,
    defaultBuilder: (context, state) => const ContactHomePage(),
  );
}

/// The verification message route.
final contactVerificationRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.contactVerification,
  path: UIKitRoutePaths.contactVerification,
  defaultBuilder: (context, state) => const VerificationPage(),
);

/// The people search / add-friend route.
final addFriendRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.addFriend,
  path: UIKitRoutePaths.addFriend,
  defaultBuilder: (context, state) => const AddFriendPage(),
);

/// The blacklist route.
final contactBlacklistRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.contactBlacklist,
  path: UIKitRoutePaths.contactBlacklist,
  defaultBuilder: (context, state) => const BlacklistPage(),
);

/// The friend profile route.
final contactProfileRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.contactProfile,
  path: UIKitRoutePaths.contactProfile,
  defaultBuilder: (context, state) => FriendProfilePage(
    accountId: state.uri.queryParameters[UIKitRouteParams.accountId] ?? '',
  ),
);

/// The joined team list route.
final contactTeamsRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.contactTeams,
  path: UIKitRoutePaths.contactTeams,
  defaultBuilder: (context, state) => TeamListPage(
    selectMode:
        state.uri.queryParameters[UIKitRouteParams.selectMode] == 'true',
  ),
);

/// The team profile route.
final contactTeamProfileRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.contactTeamProfile,
  path: UIKitRoutePaths.contactTeamProfile,
  defaultBuilder: (context, state) => TeamProfilePage(
    teamId: state.uri.queryParameters[UIKitRouteParams.teamId] ?? '',
  ),
);

/// The join-group route.
final joinGroupRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.joinGroup,
  path: UIKitRoutePaths.joinGroup,
  defaultBuilder: (context, state) => const TeamSearchPage(),
);

/// The discussion-group creation route.
final discussionGroupRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.discussionGroup,
  path: UIKitRoutePaths.discussionGroup,
  defaultBuilder: (context, state) => GroupCreationPage(
    kind: GroupKind.discussion,
    maxMembers: _maxMembers(state.uri.queryParameters),
  ),
);

/// The advanced-group creation route.
final advancedGroupRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.advancedGroup,
  path: UIKitRoutePaths.advancedGroup,
  defaultBuilder: (context, state) => GroupCreationPage(
    kind: GroupKind.advanced,
    maxMembers: _maxMembers(state.uri.queryParameters),
  ),
);

/// The generic contact selector route.
final contactSelectorRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.contactSelector,
  path: UIKitRoutePaths.contactSelector,
  defaultBuilder: (context, state) {
    final params = state.uri.queryParameters;
    final mode = ContactSelectorMode.values.firstWhere(
      (value) => value.name == params[UIKitRouteParams.mode],
      orElse: () => ContactSelectorMode.multiple,
    );
    final tabs = ContactSelectorTabs.values.firstWhere(
      (value) => value.name == params[UIKitRouteParams.tabs],
      orElse: () => ContactSelectorTabs.friends,
    );
    final presentation = ContactSelectorPresentation.values.firstWhere(
      (value) => value.name == params[UIKitRouteParams.presentation],
      orElse: () => ContactSelectorPresentation.standard,
    );
    final maxSelection = int.tryParse(
          params[UIKitRouteParams.maxSelection] ?? '',
        ) ??
        10;
    final excluded = (params[UIKitRouteParams.excluded] ?? '')
        .split(',')
        .where((value) => value.isNotEmpty)
        .toSet();
    return ContactSelectorPage(
      request: ContactSelectorRequest(
        mode: mode,
        tabs: tabs,
        maxSelection: maxSelection,
        excludedAccountIds: excluded,
      ),
      presentation: presentation,
    );
  },
  pageBuilder: _contactSelectorPageBuilder,
);

Page<dynamic> _contactSelectorPageBuilder(
  BuildContext context,
  GoRouterState state,
) {
  final child = contactSelectorRoute.defaultBuilder(context, state);
  final mode = state.uri.queryParameters[UIKitRouteParams.mode];
  if (mode != ContactSelectorMode.forward.name) {
    return MaterialPage<dynamic>(
      key: state.pageKey,
      name: state.name,
      arguments: state.extra,
      child: child,
    );
  }

  return CustomTransitionPage<dynamic>(
    key: state.pageKey,
    name: state.name,
    arguments: state.extra,
    opaque: false,
    barrierDismissible: true,
    barrierColor: Colors.black54,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (
      context,
      animation,
      secondaryAnimation,
      child,
    ) {
      final progress = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: progress,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(progress),
          child: child,
        ),
      );
    },
    child: child,
  );
}

/// The global friend/group search route.
final contactSearchRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.search,
  path: UIKitRoutePaths.search,
  defaultBuilder: (context, state) => const ContactSearchPage(),
);

/// The current user's profile placeholder route.
final myProfileRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.myProfile,
  path: UIKitRoutePaths.myProfile,
  defaultBuilder: (context, state) => const MyProfilePage(),
);

int _maxMembers(Map<String, String> params) {
  return int.tryParse(params[UIKitRouteParams.maxMembers] ?? '') ?? 200;
}

/// The advanced-group member list route.
final teamMembersRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.teamMembers,
  path: UIKitRoutePaths.teamMembers,
  defaultBuilder: (context, state) => TeamMembersPage(
    teamId: state.uri.queryParameters[UIKitRouteParams.teamId] ?? '',
  ),
);

/// The advanced-group management route.
final teamManagementRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.teamManagement,
  path: UIKitRoutePaths.teamManagement,
  defaultBuilder: (context, state) => TeamManagementPage(
    teamId: state.uri.queryParameters[UIKitRouteParams.teamId] ?? '',
  ),
);

/// The administrator list route.
final teamManagersRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.teamManagers,
  path: UIKitRoutePaths.teamManagers,
  defaultBuilder: (context, state) => TeamManagersPage(
    teamId: state.uri.queryParameters[UIKitRouteParams.teamId] ?? '',
  ),
);

/// The advanced-group member picker route.
final teamMemberPickerRoute = UIKitRouteDefinition(
  name: UIKitRouteNames.teamMemberPicker,
  path: UIKitRoutePaths.teamMemberPicker,
  defaultBuilder: (context, state) {
    final params = state.uri.queryParameters;
    final excluded = (params[UIKitRouteParams.excluded] ?? '')
        .split(',')
        .where((value) => value.isNotEmpty)
        .toSet();
    return TeamMemberPickerPage(
      teamId: params[UIKitRouteParams.teamId] ?? '',
      maxSelection:
          int.tryParse(params[UIKitRouteParams.maxSelection] ?? '') ?? 10,
      excludedAccountIds: excluded,
    );
  },
);
