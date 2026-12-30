// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:nim_core_v2/nim_core.dart';

import '../storage.dart';
import 'mappers.dart';
import 'models.dart';

/// Reads and handles friend and team verification messages.
abstract interface class VerificationRepository {
  Future<VerificationPageResult> loadFriendApplications({
    required int offset,
    required int limit,
  });

  Future<VerificationPageResult> loadTeamApplications({
    required int offset,
    required int limit,
  });

  Future<int> loadUnreadCount();

  Future<void> acceptFriendApplication(
    String applicationId, {
    required String greeting,
  });

  Future<void> rejectFriendApplication(String applicationId);

  Future<void> acceptTeamApplication(String applicationId);

  Future<void> rejectTeamApplication(String applicationId);

  Future<void> clearFriendApplications();

  Future<void> clearTeamApplications();

  Future<void> markFriendApplicationsRead();

  Future<void> markTeamApplicationsRead();

  Stream<void> get changes;
}

/// A [VerificationRepository] backed by NIM friend and team services.
class NimVerificationRepository implements VerificationRepository {
  NimVerificationRepository({UIKitKeyValueStore? store}) : _store = store {
    _subscriptions
      ..add(
        NimCore.instance.friendService.onFriendAddApplication.listen(
          (_) => _notifyChanged(),
        ),
      )
      ..add(
        NimCore.instance.friendService.onFriendAddRejected.listen(
          (_) => _notifyChanged(),
        ),
      )
      ..add(
        NimCore.instance.teamService.onReceiveTeamJoinActionInfo.listen(
          (_) => _notifyChanged(),
        ),
      );
  }

  static const _teamReadAtKey = 'contact.teamVerification.readAt';

  static final _teamActionTypes = <int>[
    NIMTeamJoinActionType.joinActionTypeApplication.index,
    NIMTeamJoinActionType.joinActionTypeInvitation.index,
    NIMTeamJoinActionType.joinActionTypeRejectApplication.index,
    NIMTeamJoinActionType.joinActionTypeRejectInvitation.index,
  ];

  final UIKitKeyValueStore? _store;
  final _changes = StreamController<void>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];
  final _friendCache = <String, NIMFriendAddApplication>{};
  final _teamCache = <String, NIMTeamJoinActionInfo>{};
  int? _teamReadAt;
  bool _disposed = false;

  @override
  Stream<void> get changes => _changes.stream;

  void _notifyChanged() {
    if (!_disposed) {
      _changes.add(null);
    }
  }

  Future<int> _loadTeamReadAt() async {
    final cached = _teamReadAt;
    if (cached != null) {
      return cached;
    }
    var value = 0;
    final store = _store;
    if (store != null) {
      try {
        final stored = await store.read(_teamReadAtKey);
        if (stored is num) {
          value = stored.toInt();
        }
      } catch (_) {
        // Fall back to the in-memory read time when storage is unavailable.
      }
    }
    _teamReadAt = value;
    return value;
  }

  @override
  Future<VerificationPageResult> loadFriendApplications({
    required int offset,
    required int limit,
  }) async {
    final result = await NimCore.instance.friendService.getAddApplicationList(
      NIMFriendAddApplicationQueryOption(
        offset: offset,
        limit: limit,
        type: NIMFriendAddApplicationType.nimFriendAddApplicationTypeToSelf,
      ),
    );
    if (!result.isSuccess || result.data == null) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to load friend applications',
      );
    }
    final page = result.data!;
    final items = (page.infos ?? const <NIMFriendAddApplication>[])
        .map(VerificationMapper.friendApplication)
        .toList(growable: false);
    for (var index = 0; index < items.length; index++) {
      _friendCache[items[index].id] = page.infos![index];
    }
    return VerificationPageResult(
      items: items,
      offset: page.offset,
      finished: page.finished ?? items.isEmpty,
    );
  }

  @override
  Future<VerificationPageResult> loadTeamApplications({
    required int offset,
    required int limit,
  }) async {
    final readAt = await _loadTeamReadAt();
    final result = await NimCore.instance.teamService.getTeamJoinActionInfoList(
      NIMTeamJoinActionInfoQueryOption(
        offset: offset,
        limit: limit,
        types: _teamActionTypes,
      ),
    );
    if (!result.isSuccess || result.data == null) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to load team applications',
      );
    }
    final page = result.data!;
    final applications = page.infos ?? const <NIMTeamJoinActionInfo>[];
    final teamIds = applications.map((item) => item.teamId).toSet().toList();
    final teams = await _loadTeams(teamIds);
    final items = applications.map((application) {
      final team = teams[application.teamId];
      final item = VerificationMapper.teamApplication(
        application,
        teamName: team?.name,
        teamAvatar: team?.avatar,
      );
      _teamCache[item.id] = application;
      return VerificationItem(
        id: item.id,
        tab: item.tab,
        targetId: item.targetId,
        title: item.title,
        avatarUrl: item.avatarUrl,
        postscript: item.postscript,
        status: item.status,
        unread: application.actionStatus ==
                NIMTeamJoinActionStatus.joinActionStatusInit &&
            (application.timestamp ?? 0) > readAt,
        timestamp: item.timestamp,
        teamAction: item.teamAction,
      );
    }).toList(growable: false);
    return VerificationPageResult(
      items: items,
      offset: page.offset,
      finished: page.finished,
    );
  }

  @override
  Future<int> loadUnreadCount() async {
    final readAt = await _loadTeamReadAt();
    final friendResult =
        await NimCore.instance.friendService.getAddApplicationUnreadCount();
    final teamResult =
        await NimCore.instance.teamService.getTeamJoinActionInfoList(
      NIMTeamJoinActionInfoQueryOption(
        limit: 100,
        types: _teamActionTypes,
        status: [NIMTeamJoinActionStatus.joinActionStatusInit.index],
      ),
    );
    final friendUnread = friendResult.isSuccess ? friendResult.data ?? 0 : 0;
    var teamUnread = 0;
    if (teamResult.isSuccess && teamResult.data?.infos != null) {
      for (final item in teamResult.data!.infos!) {
        if ((item.timestamp ?? 0) > readAt) {
          teamUnread++;
        }
      }
    }
    return friendUnread + teamUnread;
  }

  @override
  Future<void> acceptFriendApplication(
    String applicationId, {
    required String greeting,
  }) async {
    final application = _friendCache[applicationId];
    if (application == null) {
      throw const ContactException(-1, 'Friend application not found');
    }
    final result = await NimCore.instance.friendService.acceptAddApplication(
      application,
    );
    if (!result.isSuccess) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to accept the friend application',
      );
    }
    await _sendGreeting(application.applicantAccountId, greeting);
    _changes.add(null);
  }

  @override
  Future<void> rejectFriendApplication(String applicationId) async {
    final application = _friendCache[applicationId];
    if (application == null) {
      throw const ContactException(-1, 'Friend application not found');
    }
    final result = await NimCore.instance.friendService.rejectAddApplication(
      application,
      '',
    );
    if (!result.isSuccess) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to reject the friend application',
      );
    }
    _changes.add(null);
  }

  @override
  Future<void> acceptTeamApplication(String applicationId) async {
    final application = _teamCache[applicationId];
    if (application == null) {
      throw const ContactException(-1, 'Team application not found');
    }
    final result =
        application.actionType == NIMTeamJoinActionType.joinActionTypeInvitation
            ? await NimCore.instance.teamService.acceptInvitation(application)
            : await NimCore.instance.teamService.acceptJoinApplication(
                application,
              );
    if (!result.isSuccess) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to accept the team application',
      );
    }
    _changes.add(null);
  }

  @override
  Future<void> rejectTeamApplication(String applicationId) async {
    final application = _teamCache[applicationId];
    if (application == null) {
      throw const ContactException(-1, 'Team application not found');
    }
    final result =
        application.actionType == NIMTeamJoinActionType.joinActionTypeInvitation
            ? await NimCore.instance.teamService.rejectInvitation(
                application,
                '',
              )
            : await NimCore.instance.teamService.rejectJoinApplication(
                application,
                '',
              );
    if (!result.isSuccess) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to reject the team application',
      );
    }
    _changes.add(null);
  }

  @override
  Future<void> clearFriendApplications() async {
    final result =
        await NimCore.instance.friendService.clearAllAddApplication();
    if (!result.isSuccess) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to clear friend applications',
      );
    }
    _friendCache.clear();
    _changes.add(null);
  }

  @override
  Future<void> clearTeamApplications() async {
    final result =
        await NimCore.instance.teamService.clearAllTeamJoinActionInfo();
    if (!result.isSuccess) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to clear team applications',
      );
    }
    _teamCache.clear();
    _changes.add(null);
  }

  @override
  Future<void> markFriendApplicationsRead() async {
    final result = await NimCore.instance.friendService.setAddApplicationRead();
    if (result.isSuccess) {
      _changes.add(null);
    }
  }

  @override
  Future<void> markTeamApplicationsRead() async {
    _teamReadAt = DateTime.now().millisecondsSinceEpoch;
    final store = _store;
    if (store != null) {
      try {
        await store.write(_teamReadAtKey, _teamReadAt);
      } catch (_) {
        // Keep the in-memory read time when storage is unavailable.
      }
    }
    _changes.add(null);
  }

  Future<Map<String, NIMTeam>> _loadTeams(List<String> teamIds) async {
    if (teamIds.isEmpty) {
      return const <String, NIMTeam>{};
    }
    final result = await NimCore.instance.teamService.getTeamInfoByIds(
      teamIds,
      NIMTeamType.typeNormal,
    );
    if (!result.isSuccess || result.data == null) {
      return const <String, NIMTeam>{};
    }
    return {
      for (final team in result.data!) team.teamId: team,
    };
  }

  Future<void> _sendGreeting(String? accountId, String greeting) async {
    if (accountId == null || accountId.isEmpty) {
      return;
    }
    try {
      final messageResult = await MessageCreator.createTextMessage(greeting);
      if (!messageResult.isSuccess || messageResult.data == null) {
        return;
      }
      final conversationId = await NimCore.instance.conversationIdUtil
          .p2pConversationId(accountId);
      final id = conversationId.data;
      if (id == null || id.isEmpty) {
        return;
      }
      await NimCore.instance.messageService.sendMessage(
        message: messageResult.data!,
        conversationId: id,
      );
    } catch (_) {
      // The greeting is best-effort; the application result is already accepted.
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _changes.close();
  }
}
