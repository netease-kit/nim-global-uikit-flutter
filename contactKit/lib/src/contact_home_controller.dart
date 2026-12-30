// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lpinyin/lpinyin.dart';

import 'reporting.dart';

/// Row metrics shared by the contacts list layout and offset math.
abstract final class ContactListMetrics {
  /// Height of a letter section header, including its top gap and divider.
  static const sectionHeaderHeight = 44.0;

  /// Height of a single friend row.
  static const friendRowHeight = 64.0;

  /// Height of one of the top entry rows.
  static const entryRowHeight = 64.0;

  /// Top padding above the entry rows inside the scrollable list.
  static const entryListTopPadding = 24.0;
}

/// One letter group in the contacts list.
class ContactSection {
  const ContactSection({required this.letter, required this.friends});

  final String letter;
  final List<FriendSummary> friends;
}

/// The state of the contacts home page.
class ContactHomeState {
  const ContactHomeState({
    required this.sections,
    required this.indexLetters,
    required this.unreadCount,
  });

  final List<ContactSection> sections;
  final List<String> indexLetters;
  final int unreadCount;

  List<FriendSummary> get friends => [
        for (final section in sections) ...section.friends,
      ];

  OffsetEntry? offsetForLetter(String letter, {double leadingOffset = 0}) {
    var offset = leadingOffset;
    for (final section in sections) {
      if (section.letter == letter) {
        return OffsetEntry(offset);
      }
      offset += ContactListMetrics.sectionHeaderHeight;
      offset += section.friends.length * ContactListMetrics.friendRowHeight;
    }
    return null;
  }
}

/// A simple offset wrapper used by the index bar.
class OffsetEntry {
  const OffsetEntry(this.offset);

  final double offset;
}

/// Loads and groups friends for the contacts home page.
///
/// Presence is subscribed for the loaded friends and merged into each
/// [FriendSummary.online] value, matching the domestic contact list behavior.
class ContactHomeController extends AsyncNotifier<ContactHomeState> {
  FriendRepository get _friendRepository => ref.read(friendRepositoryProvider);
  VerificationRepository get _verificationRepository =>
      ref.read(verificationRepositoryProvider);
  PresenceRepository get _presenceRepository =>
      ref.read(presenceRepositoryProvider);

  Map<String, bool> _presence = const <String, bool>{};

  @override
  Future<ContactHomeState> build() async {
    reportContactKitInitialized();
    final friendRepository = _friendRepository;
    final verificationRepository = _verificationRepository;
    final presenceRepository = _presenceRepository;
    _presence = Map<String, bool>.of(presenceRepository.cachedStatuses);

    final friendSubscription = friendRepository.changes.listen((_) {
      unawaited(_reload());
    });
    final verificationSubscription = verificationRepository.changes.listen((_) {
      unawaited(_reloadUnread());
    });
    final presenceSubscription = presenceRepository.changes.listen(_onPresence);
    ref.listen<int>(syncRevisionProvider, (_, __) {
      unawaited(_reload());
    });
    ref.onDispose(() {
      unawaited(friendSubscription.cancel());
      unawaited(verificationSubscription.cancel());
      unawaited(presenceSubscription.cancel());
    });

    final friends = await friendRepository.loadFriends();
    _subscribeFriends(friends);
    return _buildState(friends, await _loadUnread(verificationRepository));
  }

  Future<void> retry() async {
    state = const AsyncLoading<ContactHomeState>();
    state = await AsyncValue.guard(_load);
  }

  Future<ContactHomeState> _load() async {
    final friends = await _friendRepository.loadFriends();
    _subscribeFriends(friends);
    return _buildState(friends, await _loadUnread(_verificationRepository));
  }

  void _subscribeFriends(List<FriendSummary> friends) {
    final accountIds = friends
        .map((friend) => friend.accountId)
        .where((accountId) => accountId.isNotEmpty)
        .toSet();
    if (accountIds.isEmpty) {
      return;
    }
    unawaited(_presenceRepository.subscribe(accountIds));
  }

  void _onPresence(Map<String, bool> statuses) {
    _presence = Map<String, bool>.of(statuses);
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(
      ContactHomeState(
        sections: [
          for (final section in current.sections)
            ContactSection(
              letter: section.letter,
              friends: [
                for (final friend in section.friends) _withOnline(friend),
              ],
            ),
        ],
        indexLetters: current.indexLetters,
        unreadCount: current.unreadCount,
      ),
    );
  }

  Future<int> _loadUnread(VerificationRepository repository) async {
    try {
      return await repository.loadUnreadCount();
    } catch (_) {
      return 0;
    }
  }

  Future<void> _reload() async {
    final current = state.valueOrNull;
    try {
      final next = await _load();
      state = AsyncData(next);
    } catch (error) {
      if (current != null) {
        state = AsyncData(current);
      } else {
        state = AsyncError(error, StackTrace.current);
      }
    }
  }

  Future<void> _reloadUnread() async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    try {
      final unread = await _verificationRepository.loadUnreadCount();
      state = AsyncData(
        ContactHomeState(
          sections: current.sections,
          indexLetters: current.indexLetters,
          unreadCount: unread,
        ),
      );
    } catch (_) {
      // Keep the previous unread count.
    }
  }

  ContactHomeState _buildState(List<FriendSummary> friends, int unread) {
    final grouped = <String, List<FriendSummary>>{};
    for (final friend in friends) {
      final decorated = _withOnline(friend);
      grouped.putIfAbsent(_letterFor(decorated.title), () => []).add(decorated);
    }
    final letters = grouped.keys.toList()
      ..sort((a, b) {
        if (a == '#') return 1;
        if (b == '#') return -1;
        return a.compareTo(b);
      });
    final sections = [
      for (final letter in letters)
        ContactSection(
          letter: letter,
          friends: grouped[letter]!..sort((a, b) => a.title.compareTo(b.title)),
        ),
    ];
    return ContactHomeState(
      sections: sections,
      indexLetters: letters,
      unreadCount: unread,
    );
  }

  FriendSummary _withOnline(FriendSummary friend) {
    return friend.copyWith(
      online: _presence[friend.accountId] ?? friend.online,
    );
  }

  String _letterFor(String title) {
    if (title.isEmpty) {
      return '#';
    }
    final short = PinyinHelper.getShortPinyin(title).toUpperCase();
    if (short.isEmpty) {
      return '#';
    }
    final first = short[0];
    return RegExp(r'[A-Z]').hasMatch(first) ? first : '#';
  }
}

/// Provides the contacts home state.
final contactHomeControllerProvider =
    AsyncNotifierProvider<ContactHomeController, ContactHomeState>(
  ContactHomeController.new,
);
