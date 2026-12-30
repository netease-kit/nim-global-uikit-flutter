// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:contact_kit/contact_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

Widget wrapContactPage(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      ContactKitLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: ContactKitLocalizations.supportedLocales,
    home: child,
  );
}

class FakeFriendRepository implements FriendRepository {
  FakeFriendRepository({this.friends = const [], this.profile});

  List<FriendSummary> friends;
  FriendProfile? profile;
  final addedAccountIds = <String>[];
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<FriendSummary>> loadFriends() async => friends;

  @override
  Future<FriendProfile> loadProfile(String accountId) async {
    final value = profile;
    if (value == null) {
      throw const ContactException(-1, 'not found');
    }
    return value;
  }

  @override
  Future<void> updateAlias(String accountId, String alias) async {}
  @override
  Future<void> setBlocked(String accountId, bool blocked) async {}

  @override
  Future<void> deleteFriend(String accountId) async {}

  @override
  Future<void> addFriend(String accountId, {String? postscript}) async {
    addedAccountIds.add(accountId);
  }
}

class FakeVerificationRepository implements VerificationRepository {
  FakeVerificationRepository({
    this.friendItems = const [],
    this.teamItems = const [],
    this.unread = 0,
  });

  List<VerificationItem> friendItems;
  List<VerificationItem> teamItems;
  int unread;
  final accepted = <String>[];
  final rejected = <String>[];
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  /// Simulates a verification push event from the data layer.
  void emitChange() {
    _changes.add(null);
  }

  @override
  Future<VerificationPageResult> loadFriendApplications({
    required int offset,
    required int limit,
  }) async {
    return VerificationPageResult(
      items: friendItems,
      offset: 0,
      finished: true,
    );
  }

  @override
  Future<VerificationPageResult> loadTeamApplications({
    required int offset,
    required int limit,
  }) async {
    return VerificationPageResult(
      items: teamItems,
      offset: 0,
      finished: true,
    );
  }

  @override
  Future<int> loadUnreadCount() async => unread;

  @override
  Future<void> acceptFriendApplication(
    String applicationId, {
    required String greeting,
  }) async {
    accepted.add(applicationId);
  }

  @override
  Future<void> rejectFriendApplication(String applicationId) async {
    rejected.add(applicationId);
  }

  @override
  Future<void> acceptTeamApplication(String applicationId) async {
    accepted.add(applicationId);
  }

  @override
  Future<void> rejectTeamApplication(String applicationId) async {
    rejected.add(applicationId);
  }

  @override
  Future<void> clearFriendApplications() async {}

  @override
  Future<void> clearTeamApplications() async {}

  @override
  Future<void> markFriendApplicationsRead() async {}

  @override
  Future<void> markTeamApplicationsRead() async {}
}

class FakePresenceRepository implements PresenceRepository {
  FakePresenceRepository({Set<String> online = const <String>{}})
      : online = {...online};

  Set<String> online;
  final _changes = StreamController<Map<String, bool>>.broadcast();

  @override
  Map<String, bool> get cachedStatuses => {
        for (final accountId in online) accountId: true,
      };

  @override
  Stream<Map<String, bool>> get changes => _changes.stream;

  /// Simulates a status push from the presence service.
  void emit(Map<String, bool> statuses) {
    online = {
      for (final entry in statuses.entries)
        if (entry.value) entry.key,
    };
    _changes.add(statuses);
  }

  @override
  Future<void> subscribe(Set<String> accountIds) async {}

  @override
  Future<void> reset() async {
    online = <String>{};
    _changes.add(const <String, bool>{});
  }

  @override
  Future<void> dispose() async {
    await _changes.close();
  }
}

class FakeBlacklistRepository implements BlacklistRepository {
  FakeBlacklistRepository(this.users);

  List<BlockedUser> users;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<BlockedUser>> loadBlockedUsers() async => users;

  @override
  Future<void> unblock(String accountId) async {
    users = users.where((user) => user.accountId != accountId).toList();
    _changes.add(null);
  }

  @override
  Future<void> blockUsers(List<String> accountIds) async {
    users = [
      ...users,
      for (final id in accountIds)
        BlockedUser(accountId: id, title: id, avatarUrl: null),
    ];
    _changes.add(null);
  }
}

class FakeTeamRepository implements TeamRepository {
  FakeTeamRepository({
    this.teams = const [],
    this.profile,
    this.joinOutcome = TeamJoinOutcome.requested,
    this.searchError,
    this.applyError,
  });

  List<TeamSummary> teams;
  TeamProfile? profile;
  TeamJoinOutcome joinOutcome;
  Object? searchError;
  Object? applyError;
  final searchQueries = <String>[];
  final appliedTeamIds = <String>[];
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<TeamSummary>> loadJoinedTeams() async => teams;

  @override
  Future<TeamProfile> loadTeamProfile(String teamId) async {
    final value = profile;
    if (value == null) {
      throw const ContactException(-1, 'not found');
    }
    return value;
  }

  @override
  Future<TeamProfile?> searchTeam(String teamId) async {
    searchQueries.add(teamId);
    final error = searchError;
    if (error != null) {
      throw error;
    }
    return profile;
  }

  @override
  Future<TeamJoinOutcome> applyJoinTeam(String teamId) async {
    appliedTeamIds.add(teamId);
    final error = applyError;
    if (error != null) {
      throw error;
    }
    return joinOutcome;
  }
}

class FakeUserProfileRepository implements UserProfileRepository {
  FakeUserProfileRepository({this.profile, this.searchError});

  FriendProfile? profile;
  Object? searchError;
  final searchQueries = <String>[];

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<FriendProfile> loadUserProfile(
    String accountId, {
    bool refresh = false,
  }) async {
    final value = profile;
    if (value == null) {
      throw const ContactException(-1, 'not found');
    }
    return value;
  }

  @override
  Future<FriendProfile?> searchUserByAccountId(String accountId) async {
    searchQueries.add(accountId);
    final error = searchError;
    if (error != null) {
      throw error;
    }
    return profile;
  }
}

class FakeConversationIdService implements ConversationIdService {
  @override
  Future<String?> p2pConversationId(String accountId) async {
    return 'p2p:$accountId';
  }

  @override
  Future<String?> teamConversationId(String teamId) async {
    return 'team:$teamId';
  }
}

class FakeGroupCreationService implements GroupCreationService {
  FakeGroupCreationService({this.error});

  final ContactException? error;
  int calls = 0;
  GroupKind? kind;
  List<String>? memberIds;
  String? name;
  String? avatarFilePath;
  GroupCreationOptions? options;

  @override
  Future<GroupCreationResult> createGroup({
    required GroupKind kind,
    required List<String> memberIds,
    String? name,
    String? avatarFilePath,
    GroupCreationOptions options = const GroupCreationOptions(),
  }) async {
    calls++;
    this.kind = kind;
    this.memberIds = List<String>.of(memberIds);
    this.name = name;
    this.avatarFilePath = avatarFilePath;
    this.options = options;
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return const GroupCreationResult(
      teamId: 'team-1',
      conversationId: 'team:team-1',
    );
  }
}
