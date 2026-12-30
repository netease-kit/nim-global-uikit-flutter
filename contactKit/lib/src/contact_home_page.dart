// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'contact_config.dart';
import 'contact_home_controller.dart';
import 'contact_theme.dart';
import 'widgets/contact_avatar.dart';

/// The contacts home page.
class ContactHomePage extends ConsumerStatefulWidget {
  const ContactHomePage({super.key});

  @override
  ConsumerState<ContactHomePage> createState() => _ContactHomePageState();
}

class _ContactHomePageState extends ConsumerState<ContactHomePage> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _scrollToLetter(
    ContactHomeState state,
    String letter, {
    required double leadingOffset,
  }) async {
    final entry = state.offsetForLetter(letter, leadingOffset: leadingOffset);
    if (entry == null || !_scrollController.hasClients) {
      return;
    }
    await _scrollController.animateTo(
      entry.offset,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(contactHomeControllerProvider);
    final config = ref.watch(contactKitConfigProvider);
    final localizations = ContactKitLocalizations.of(context)!;
    final entryListHeight = ContactListMetrics.entryListTopPadding +
        (config.enableTeam ? 4 : 3) * ContactListMetrics.entryRowHeight;
    final entries = _EntryList(
      unreadCount: asyncState.valueOrNull?.unreadCount ?? 0,
      enableTeam: config.enableTeam,
      onAddFriend: () => context.pushNamed(UIKitRouteNames.addFriend),
      onVerification: () => context.pushNamed(
        UIKitRouteNames.contactVerification,
      ),
      onBlacklist: () => context.pushNamed(
        UIKitRouteNames.contactBlacklist,
      ),
      onTeams: () => context.pushNamed(UIKitRouteNames.contactTeams),
    );
    return Scaffold(
      backgroundColor: ContactTheme.pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              onAddFriend: () => context.pushNamed(UIKitRouteNames.addFriend),
              onSearch: () => context.pushNamed(UIKitRouteNames.addFriend),
            ),
            Expanded(
              child: asyncState.when(
                loading: () => _buildScrollView(
                  entries: entries,
                  slivers: const [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                ),
                error: (error, stackTrace) => _buildScrollView(
                  entries: entries,
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _ErrorState(
                        onRetry: () => ref
                            .read(contactHomeControllerProvider.notifier)
                            .retry(),
                      ),
                    ),
                  ],
                ),
                data: (state) {
                  final scrollView = _buildScrollView(
                    entries: entries,
                    slivers: [
                      if (state.sections.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyState(localizations: localizations),
                        )
                      else
                        for (final section in state.sections) ...[
                          SliverToBoxAdapter(
                            child: _SectionHeader(letter: section.letter),
                          ),
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final friend = section.friends[index];
                                return _FriendRow(
                                  friend: friend,
                                  onTap: () => context.pushNamed(
                                    UIKitRouteNames.contactProfile,
                                    queryParameters: {
                                      UIKitRouteParams.accountId:
                                          friend.accountId,
                                    },
                                  ),
                                );
                              },
                              childCount: section.friends.length,
                            ),
                          ),
                        ],
                    ],
                  );
                  if (state.sections.isEmpty || state.indexLetters.isEmpty) {
                    return scrollView;
                  }
                  return Stack(
                    children: [
                      scrollView,
                      PositionedDirectional(
                        top: 8,
                        bottom: 8,
                        end: 6,
                        width: 24,
                        child: _IndexBar(
                          letters: state.indexLetters,
                          onLetter: (letter) => _scrollToLetter(
                            state,
                            letter,
                            leadingOffset: entryListHeight,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollView({
    required Widget entries,
    required List<Widget> slivers,
  }) {
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverToBoxAdapter(child: entries),
        ...slivers,
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.onAddFriend,
    required this.onSearch,
  });

  final VoidCallback onAddFriend;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    return Column(
      children: [
        SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 10, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    localizations.contacts,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ContactTheme.title,
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                ),
                GestureDetector(
                  key: const ValueKey('contacts-add-button'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onAddFriend,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: SvgPicture.asset(
                      'assets/icons/ic_contacts_add.svg',
                      package: 'contact_kit',
                      width: 24,
                      height: 24,
                      colorFilter: ColorFilter.mode(
                        ContactTheme.title,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
          child: _SearchBar(
            hint: localizations.searchContacts,
            onTap: onSearch,
          ),
        ),
      ],
    );
  }
}

class _EntryList extends StatelessWidget {
  const _EntryList({
    required this.unreadCount,
    required this.enableTeam,
    required this.onAddFriend,
    required this.onVerification,
    required this.onBlacklist,
    required this.onTeams,
  });

  final int unreadCount;
  final bool enableTeam;
  final VoidCallback onAddFriend;
  final VoidCallback onVerification;
  final VoidCallback onBlacklist;
  final VoidCallback onTeams;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        8,
        ContactListMetrics.entryListTopPadding,
        8,
        0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _EntryRow(
            icon: 'assets/icons/ic_contacts_new.svg',
            title: localizations.newContacts,
            onTap: onAddFriend,
          ),
          if (enableTeam)
            _EntryRow(
              icon: 'assets/icons/ic_contacts_group.svg',
              title: localizations.myGroups,
              onTap: onTeams,
            ),
          _EntryRow(
            icon: 'assets/icons/ic_contacts_notification.svg',
            title: localizations.notification,
            badge: unreadCount,
            onTap: onVerification,
          ),
          _EntryRow(
            icon: 'assets/icons/ic_contacts_block.svg',
            title: localizations.blacklist,
            onTap: onBlacklist,
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return Material(
      color: ContactTheme.searchBackground,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 15),
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/icons/ic_contacts_search.svg',
                  package: 'contact_kit',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    ContactTheme.searchHint,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ContactTheme.searchHint,
                      fontSize: 14,
                      height: 19 / 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.badge = 0,
  });

  final String icon;
  final String title;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: ContactListMetrics.entryRowHeight,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
          child: Row(
            children: [
              SvgPicture.asset(
                icon,
                package: 'contact_kit',
                width: 40,
                height: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
                    fontSize: 17,
                    fontWeight: FontWeight.w400,
                    height: 1.2,
                  ),
                ),
              ),
              if (badge > 0)
                Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  height: 18,
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: ContactTheme.unread,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badge > 99 ? '99+' : '$badge',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      color: ContactTheme.unreadForeground,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: ContactTheme.divider)),
        ),
        child: Text(
          letter,
          style: TextStyle(
            color: ContactTheme.secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            height: 15 / 12,
          ),
        ),
      ),
    );
  }
}

class _FriendRow extends StatelessWidget {
  const _FriendRow({required this.friend, required this.onTap});

  final FriendSummary friend;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: ContactListMetrics.friendRowHeight,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
          child: Row(
            children: [
              ContactAvatar(
                accountId: friend.accountId,
                title: friend.title,
                avatarUrl: friend.avatarUrl,
                showOnline: true,
                online: friend.online,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: ContactListMetrics.friendRowHeight,
                  alignment: AlignmentDirectional.centerStart,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: ContactTheme.divider),
                    ),
                  ),
                  child: Text(
                    friend.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ContactTheme.primaryText,
                      fontSize: 17,
                      fontWeight: FontWeight.w400,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IndexBar extends StatelessWidget {
  const _IndexBar({required this.letters, required this.onLetter});

  final List<String> letters;
  final ValueChanged<String> onLetter;

  static const _maxItemHeight = 15.0;

  void _handle(double dy, double itemHeight, double topOffset) {
    final index = ((dy - topOffset) / itemHeight).floor();
    if (index >= 0 && index < letters.length) {
      onLetter(letters[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (letters.isEmpty) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxHeight <= 0) {
          return const SizedBox.shrink();
        }
        final itemHeight = (constraints.maxHeight / letters.length).clamp(
          0.0,
          _maxItemHeight,
        );
        final fontSize = (itemHeight * 0.85).clamp(0.0, 11.0);
        final contentHeight = itemHeight * letters.length;
        final topOffset = (constraints.maxHeight - contentHeight) / 2;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) =>
              _handle(details.localPosition.dy, itemHeight, topOffset),
          onVerticalDragUpdate: (details) =>
              _handle(details.localPosition.dy, itemHeight, topOffset),
          child: Center(
            child: SizedBox(
              height: contentHeight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final letter in letters)
                    SizedBox(
                      height: itemHeight,
                      child: Center(
                        child: Text(
                          letter,
                          style: TextStyle(
                            color: ContactTheme.secondaryText,
                            fontSize: fontSize,
                            fontWeight: FontWeight.w500,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.localizations});

  final ContactKitLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.people_outline, size: 64, color: ContactTheme.offline),
          const SizedBox(height: 12),
          Text(
            localizations.noContacts,
            style: TextStyle(color: ContactTheme.primaryText, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            localizations.noContactsHint,
            style: TextStyle(color: ContactTheme.secondaryText, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 56, color: ContactTheme.offline),
          const SizedBox(height: 12),
          Text(localizations.loadFailed),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: Text(localizations.retry)),
        ],
      ),
    );
  }
}
