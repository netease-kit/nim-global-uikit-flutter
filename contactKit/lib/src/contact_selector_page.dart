// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lpinyin/lpinyin.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'contact_config.dart';
import 'contact_theme.dart';
import 'selector_providers.dart';
import 'widgets/contact_avatar.dart';
import 'widgets/glass_controls.dart';
import 'widgets/search_controls.dart';

export 'package:chatcore/chatcore.dart' show ContactSelectorPresentation;

enum _SelectionKind { friend, team, conversation }

class _Selectable {
  const _Selectable({
    required this.id,
    required this.title,
    required this.avatarUrl,
    required this.kind,
    this.conversationId,
  });

  final String id;
  final String title;
  final String? avatarUrl;
  final _SelectionKind kind;
  final String? conversationId;

  String get key => '${kind.name}:$id';
}

/// A reusable contact selector for multiple, single and forward scenarios.
class ContactSelectorPage extends ConsumerStatefulWidget {
  const ContactSelectorPage({
    super.key,
    required this.request,
    this.onConfirm,
    this.presentation = ContactSelectorPresentation.standard,
  });

  final ContactSelectorRequest request;
  final Future<void> Function(ContactSelectionResult result)? onConfirm;
  final ContactSelectorPresentation presentation;

  @override
  ConsumerState<ContactSelectorPage> createState() =>
      _ContactSelectorPageState();
}

class _ContactSelectorPageState extends ConsumerState<ContactSelectorPage> {
  final _searchController = TextEditingController();
  final _commentController = TextEditingController();
  final _selected = <_Selectable>[];
  String _query = '';
  int _tabIndex = 0;
  bool _showSelectedList = false;

  ContactSelectorRequest get _request => widget.request;
  bool get _isGroupMember =>
      widget.presentation == ContactSelectorPresentation.groupMember ||
      widget.presentation == ContactSelectorPresentation.groupMemberAdd;

  @override
  void dispose() {
    _searchController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    final config = ref.watch(contactKitConfigProvider);
    final isForward = _request.mode == ContactSelectorMode.forward;
    final tabs = _request.tabs == ContactSelectorTabs.forward
        ? <String>[
            localizations.recentChatsTab,
            localizations.friendsTab,
            if (config.enableTeam) localizations.myGroupsTab,
          ]
        : <String>[localizations.friendsTab];

    return DefaultTabController(
      length: tabs.length,
      child: isForward
          ? _buildForwardBottomSheet(context, localizations, tabs)
          : _isGroupMember
              ? _buildGroupMemberPage(localizations)
              : _buildFullPage(context, localizations, tabs),
    );
  }

  Widget _buildFullPage(
    BuildContext context,
    ContactKitLocalizations localizations,
    List<String> tabs,
  ) {
    return Scaffold(
      backgroundColor: ContactTheme.pageBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ContactSearchHeader(
              title: localizations.selectorTitle,
              onBack: _goBack,
              backButtonKey: const ValueKey('selector-back'),
            ),
            Expanded(
              child: _buildSelectorBody(
                localizations,
                tabs,
                modal: false,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    Navigator.of(context).maybePop();
  }

  Widget _buildGroupMemberPage(ContactKitLocalizations localizations) {
    final isAddMode =
        widget.presentation == ContactSelectorPresentation.groupMemberAdd;
    final title = isAddMode
        ? localizations.addMemberTitle(_selected.length)
        : _selected.isEmpty
            ? localizations.selectMembersTitle
            : localizations.selectedMembersTitle(_selected.length);
    return Scaffold(
      backgroundColor: ContactTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: ContactTheme.pageBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 60,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Row(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: ContactGlassCircleButton(
                key: const ValueKey('group-selector-back'),
                icon: 'assets/icons/ic_profile_back.svg',
                semanticLabel:
                    MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 26 / 17,
                  ),
                ),
              ),
            ),
            if (isAddMode)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: ContactGlassPillButton(
                  key: const ValueKey('group-selector-done'),
                  label: localizations.done,
                  onPressed: _confirm,
                ),
              )
            else
              const SizedBox(width: 56),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildSearchField(localizations, modal: false),
          if (_selected.isNotEmpty) _buildGroupSelectedStrip(),
          Expanded(child: _buildGroupedFriendsList(localizations)),
          if (!isAddMode) _buildGroupCreateButton(localizations),
        ],
      ),
    );
  }

  Widget _buildGroupSelectedStrip() {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Expanded(
              child: ListView.separated(
                key: const ValueKey('group-selected-strip'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(vertical: 6),
                itemCount: _selected.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = _selected[index];
                  return KeyedSubtree(
                    key: ValueKey('group-selected-${item.key}'),
                    child: ContactAvatar(
                      accountId: item.id,
                      title: item.title,
                      avatarUrl: item.avatarUrl,
                      size: 44,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 4),
            InkWell(
              key: const ValueKey('group-selected-chevron'),
              onTap: _showSelectedMembersSheet,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: SvgPicture.asset(
                  'assets/icons/ic_profile_chevron.svg',
                  package: 'contact_kit',
                  width: 6,
                  height: 12,
                  colorFilter: ColorFilter.mode(
                    ContactTheme.rowChevron,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupedFriendsList(ContactKitLocalizations localizations) {
    final friends = ref.watch(selectorFriendsProvider);
    return friends.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _error(localizations),
      data: (items) {
        final filtered = _friendSelectables(items);
        if (filtered.isEmpty) {
          return Center(
            child: Text(
              localizations.noSelectableContacts,
              style: TextStyle(color: ContactTheme.secondaryText),
            ),
          );
        }
        final groups = <String, List<_Selectable>>{};
        for (final item in filtered) {
          groups.putIfAbsent(_letterFor(item.title), () => []).add(item);
        }
        final letters = groups.keys.toList()
          ..sort((a, b) {
            if (a == '#') return 1;
            if (b == '#') return -1;
            return a.compareTo(b);
          });
        for (final list in groups.values) {
          list.sort((a, b) => a.title.compareTo(b.title));
        }
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            for (final letter in letters) ...[
              _buildGroupSectionHeader(letter),
              for (final item in groups[letter]!) _buildGroupMemberRow(item),
            ],
          ],
        );
      },
    );
  }

  Widget _buildGroupSectionHeader(String letter) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: ContactTheme.divider)),
        ),
        child: Text(
          letter,
          style: TextStyle(
            color: ContactTheme.rowValue,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            height: 16 / 12,
          ),
        ),
      ),
    );
  }

  Widget _buildGroupMemberRow(_Selectable item) {
    final selected = _selected.any((value) => value.key == item.key);
    return InkWell(
      key: ValueKey('group-member-${item.key}'),
      onTap: () => _toggle(item),
      child: SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              _SelectionIndicator(selected: selected),
              const SizedBox(width: 12),
              ContactAvatar(
                accountId: item.id,
                title: item.title,
                avatarUrl: item.avatarUrl,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 64,
                  alignment: AlignmentDirectional.centerStart,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: ContactTheme.divider),
                    ),
                  ),
                  child: _buildSelectableName(item),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectableName(_Selectable item) {
    final style = TextStyle(
      color: ContactTheme.primaryText,
      fontSize: 15,
      height: 22 / 15,
    );
    final query = _query;
    if (query.isEmpty) {
      return Text(
        item.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }
    final matches = RegExp(
      RegExp.escape(query),
      caseSensitive: false,
    ).allMatches(item.title);
    final spans = <TextSpan>[];
    var start = 0;
    for (final match in matches) {
      if (match.start > start) {
        spans.add(
          TextSpan(text: item.title.substring(start, match.start)),
        );
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: TextStyle(color: ContactTheme.brand),
        ),
      );
      start = match.end;
    }
    if (start < item.title.length) {
      spans.add(TextSpan(text: item.title.substring(start)));
    }
    return Text.rich(
      TextSpan(children: spans),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }

  Widget _buildGroupCreateButton(ContactKitLocalizations localizations) {
    final enabled = _selected.isNotEmpty;
    final disabledColor = ContactTheme.disabledBrand;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: SizedBox(
        height: 40,
        width: double.infinity,
        child: FilledButton(
          key: const ValueKey('group-selector-create'),
          onPressed: enabled ? _confirm : null,
          style: FilledButton.styleFrom(
            backgroundColor: ContactTheme.brand,
            disabledBackgroundColor: disabledColor,
            foregroundColor: ContactTheme.brandForeground,
            disabledForegroundColor: ContactTheme.brandForeground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            minimumSize: const Size(0, 40),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            textStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
          child: Text(localizations.createGroupChat),
        ),
      ),
    );
  }

  String _letterFor(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      return '#';
    }
    final short = PinyinHelper.getShortPinyin(trimmed).toUpperCase();
    if (short.isEmpty) {
      return '#';
    }
    final first = short[0];
    return RegExp(r'[A-Z]').hasMatch(first) ? first : '#';
  }

  Future<void> _showSelectedMembersSheet() async {
    if (_selected.isEmpty) {
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: ContactTheme.pageBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final localizations = ContactKitLocalizations.of(context)!;
            return SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${localizations.selectedLabel} ${_selected.length}',
                            style: TextStyle(
                              color: ContactTheme.primaryText,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          key: const ValueKey('group-selected-list-done'),
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          style: TextButton.styleFrom(
                            foregroundColor: ContactTheme.brand,
                          ),
                          child: Text(localizations.done),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: ContactTheme.divider),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _selected.length,
                      separatorBuilder: (context, index) =>
                          Divider(height: 1, color: ContactTheme.divider),
                      itemBuilder: (context, index) {
                        final item = _selected[index];
                        return SizedBox(
                          key: ValueKey('group-selected-list-item-${item.key}'),
                          height: 56,
                          child: Row(
                            children: [
                              ContactAvatar(
                                accountId: item.id,
                                title: item.title,
                                avatarUrl: item.avatarUrl,
                                size: 32,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: ContactTheme.primaryText,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              IconButton(
                                key: ValueKey(
                                  'group-selected-list-remove-${item.key}',
                                ),
                                onPressed: () {
                                  _removeSelected(item);
                                  if (_selected.isEmpty) {
                                    Navigator.of(sheetContext).pop();
                                  } else {
                                    setSheetState(() {});
                                  }
                                },
                                icon: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: ContactTheme.secondaryText,
                                ),
                                tooltip: MaterialLocalizations.of(context)
                                    .deleteButtonTooltip,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildForwardBottomSheet(
    BuildContext context,
    ContactKitLocalizations localizations,
    List<String> tabs,
  ) {
    final mediaQuery = MediaQuery.of(context);
    final size = mediaQuery.size;
    final bottomInset = mediaQuery.viewInsets.bottom;
    final availableHeight = math.max(0.0, size.height - bottomInset);
    final desiredHeight = availableHeight * 0.84;
    final minimumHeight = math.min(360.0, availableHeight);
    final sheetHeight = math.min(
      availableHeight,
      math.max(minimumHeight, desiredHeight),
    );
    final width = math.min(560.0, size.width);

    return Material(
      // Transparency keeps the area above the sheet from absorbing taps so the
      // route barrier still dismisses the selector when tapping outside.
      type: MaterialType.transparency,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: width,
            height: sheetHeight,
            child: Material(
              key: const ValueKey('forward-bottom-sheet'),
              color: UIKitPalette.card,
              elevation: 20,
              shadowColor: Colors.black.withValues(alpha: 0.2),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
              child: _showSelectedList
                  ? SafeArea(
                      top: false,
                      child: _buildForwardSelectedList(localizations),
                    )
                  : _buildSelectorBody(
                      localizations,
                      tabs,
                      modal: true,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorBody(
    ContactKitLocalizations localizations,
    List<String> tabs, {
    required bool modal,
  }) {
    final isForward = _request.mode == ContactSelectorMode.forward;
    final hasModalSelection = modal && isForward && _selected.isNotEmpty;
    return Padding(
      padding:
          modal ? const EdgeInsets.fromLTRB(16, 12, 16, 12) : EdgeInsets.zero,
      child: Column(
        children: [
          _buildSearchField(localizations, modal: modal),
          if (hasModalSelection) _buildForwardSelectedSummary(),
          if (modal && isForward && tabs.length > 1) _buildModalTabs(tabs),
          if (!modal && _selected.isNotEmpty) _selectedStrip(modal: modal),
          Expanded(child: _buildList(tabs, modal: modal)),
          if (hasModalSelection) _buildCommentField(localizations),
          if (_request.mode != ContactSelectorMode.single)
            _buildConfirmButton(localizations, modal: modal),
        ],
      ),
    );
  }

  Widget _buildSearchField(
    ContactKitLocalizations localizations, {
    required bool modal,
  }) {
    final isGroupMember = _isGroupMember;
    final field = SizedBox(
      height: 40,
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _query = value),
        style: TextStyle(
          color: ContactTheme.primaryText,
          fontSize: isGroupMember ? 15 : 14,
        ),
        decoration: InputDecoration(
          hintText: isGroupMember
              ? localizations.searchTitle
              : localizations.searchHint,
          hintStyle: TextStyle(
            color: isGroupMember
                ? ContactTheme.searchPlaceholder
                : ContactTheme.searchHint,
            fontSize: isGroupMember ? 15 : 14,
          ),
          prefixIcon: Icon(
            Icons.search,
            size: isGroupMember ? 22 : 18,
            color: isGroupMember
                ? ContactTheme.rowChevron
                : ContactTheme.secondaryText,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 42,
            minHeight: 40,
          ),
          isDense: true,
          filled: true,
          fillColor: ContactTheme.searchBackground,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: ContactTheme.brand, width: 1),
          ),
        ),
      ),
    );
    return modal
        ? field
        : Padding(
            padding: isGroupMember
                ? const EdgeInsets.fromLTRB(12, 12, 12, 0)
                : const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: field,
          );
  }

  Widget _buildModalTabs(List<String> tabs) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: SizedBox(
        height: 36,
        child: Row(
          children: [
            for (var index = 0; index < tabs.length; index++)
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _tabIndex = index),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: _tabIndex == index
                              ? ContactTheme.primaryText
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        tabs[index],
                        style: TextStyle(
                          color: _tabIndex == index
                              ? ContactTheme.primaryText
                              : ContactTheme.secondaryText,
                          fontSize: 13,
                          fontWeight: _tabIndex == index
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _selectedStrip({required bool modal}) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: modal ? 0 : 20),
        itemCount: _selected.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = _selected[index];
          return Container(
            key: ValueKey('selector-selected-${item.key}'),
            padding: const EdgeInsetsDirectional.only(start: 12, end: 6),
            decoration: BoxDecoration(
              color: ContactTheme.searchBackground,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  key: ValueKey('selector-selected-remove-${item.key}'),
                  onTap: () => setState(() => _selected.removeAt(index)),
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.close,
                      size: 16,
                      color: ContactTheme.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildForwardSelectedSummary() {
    return SizedBox(
      key: const ValueKey('forward-selected-summary'),
      height: 52,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            FocusScope.of(context).unfocus();
            setState(() => _showSelectedList = true);
          },
          child: Row(
            children: [
              Expanded(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  itemCount: _selected.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final item = _selected[index];
                    return KeyedSubtree(
                      key: ValueKey('forward-selected-${item.key}'),
                      child: ContactAvatar(
                        accountId: item.id,
                        title: item.title,
                        avatarUrl: item.avatarUrl,
                        size: 40,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right,
                key: const ValueKey('forward-selected-chevron'),
                size: 24,
                color: ContactTheme.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForwardSelectedList(ContactKitLocalizations localizations) {
    return Column(
      children: [
        SizedBox(
          height: 52,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: IconButton(
                  key: const ValueKey('forward-selected-list-back'),
                  onPressed: () => setState(() => _showSelectedList = false),
                  icon: Icon(
                    Icons.chevron_left,
                    size: 18,
                    color: ContactTheme.primaryText,
                  ),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 32,
                    height: 32,
                  ),
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                    backgroundColor: ContactTheme.searchBackground,
                    shape: const CircleBorder(),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '${localizations.selectedLabel} ${_selected.length}',
                    style: TextStyle(
                      color: ContactTheme.primaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextButton(
                  key: const ValueKey('forward-selected-list-done'),
                  onPressed: () => setState(() => _showSelectedList = false),
                  style: TextButton.styleFrom(
                    foregroundColor: ContactTheme.brand,
                    backgroundColor: ContactTheme.brand.withValues(alpha: 0.08),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(localizations.done),
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: ContactTheme.divider),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _selected.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              color: ContactTheme.divider,
            ),
            itemBuilder: (context, index) {
              final item = _selected[index];
              return SizedBox(
                key: ValueKey('forward-selected-list-item-${item.key}'),
                height: 56,
                child: Row(
                  children: [
                    ContactAvatar(
                      accountId: item.id,
                      title: item.title,
                      avatarUrl: item.avatarUrl,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ContactTheme.primaryText,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    IconButton(
                      key: ValueKey('forward-selected-list-remove-${item.key}'),
                      onPressed: () => _removeSelected(item),
                      icon: Icon(
                        Icons.close,
                        size: 18,
                        color: ContactTheme.secondaryText,
                      ),
                      tooltip:
                          MaterialLocalizations.of(context).deleteButtonTooltip,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCommentField(ContactKitLocalizations localizations) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
        height: 40,
        child: TextField(
          controller: _commentController,
          minLines: 1,
          maxLines: 1,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
          style: TextStyle(
            color: ContactTheme.primaryText,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: localizations.writeMessage,
            hintStyle: TextStyle(
              color: ContactTheme.secondaryText,
              fontSize: 14,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            border: UnderlineInputBorder(
              borderSide: BorderSide(color: ContactTheme.divider),
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: ContactTheme.divider),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: ContactTheme.brand, width: 1),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmButton(
    ContactKitLocalizations localizations, {
    required bool modal,
  }) {
    final enabled = _selected.isNotEmpty;
    final disabledColor = ContactTheme.disabledBrand;
    return SafeArea(
      top: false,
      child: Padding(
        padding: modal
            ? const EdgeInsets.only(top: 10)
            : const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: SizedBox(
          height: 40,
          width: double.infinity,
          child: FilledButton(
            onPressed: enabled ? _confirm : null,
            style: FilledButton.styleFrom(
              backgroundColor: ContactTheme.brand,
              disabledBackgroundColor: disabledColor,
              foregroundColor: ContactTheme.brandForeground,
              disabledForegroundColor: ContactTheme.brandForeground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              textStyle: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
            child: Text(
              modal
                  ? localizations.send
                  : '${localizations.confirmSelection} '
                      '(${_selected.length}/${_request.maxSelection})',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList(List<String> tabs, {required bool modal}) {
    final localizations = ContactKitLocalizations.of(context)!;
    if (_request.tabs == ContactSelectorTabs.friends) {
      return _friendsList(localizations, modal: modal);
    }
    return switch (_tabIndex % tabs.length) {
      0 => _recentList(localizations, modal: modal),
      1 => _friendsList(localizations, modal: modal),
      _ => _teamsList(localizations, modal: modal),
    };
  }

  Widget _friendsList(
    ContactKitLocalizations localizations, {
    required bool modal,
  }) {
    final friends = ref.watch(selectorFriendsProvider);
    return friends.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _error(localizations),
      data: (items) {
        return _list(_friendSelectables(items), localizations, modal: modal);
      },
    );
  }

  List<_Selectable> _friendSelectables(List<FriendSummary> items) {
    return items
        .where(
          (item) =>
              !_request.excludedAccountIds.contains(item.accountId) &&
              (_query.isEmpty ||
                  item.title.toLowerCase().contains(_query.toLowerCase())),
        )
        .map(
          (item) => _Selectable(
            id: item.accountId,
            title: item.title,
            avatarUrl: item.avatarUrl,
            kind: _SelectionKind.friend,
          ),
        )
        .toList(growable: false);
  }

  Widget _teamsList(
    ContactKitLocalizations localizations, {
    required bool modal,
  }) {
    final teams = ref.watch(selectorTeamsProvider);
    return teams.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _error(localizations),
      data: (items) {
        final filtered = items
            .where(
              (item) =>
                  _query.isEmpty ||
                  item.name.toLowerCase().contains(_query.toLowerCase()),
            )
            .map(
              (item) => _Selectable(
                id: item.teamId,
                title: item.name,
                avatarUrl: item.avatarUrl,
                kind: _SelectionKind.team,
              ),
            )
            .toList(growable: false);
        return _list(filtered, localizations, modal: modal);
      },
    );
  }

  Widget _recentList(
    ContactKitLocalizations localizations, {
    required bool modal,
  }) {
    final recent = ref.watch(selectorRecentProvider);
    return recent.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _error(localizations),
      data: (items) {
        final filtered = items
            .where(
              (item) =>
                  _query.isEmpty ||
                  item.title.toLowerCase().contains(_query.toLowerCase()),
            )
            .map(
              (item) => _Selectable(
                id: item.conversationId,
                title: item.title,
                avatarUrl: item.avatarUrl,
                kind: _SelectionKind.conversation,
                conversationId: item.conversationId,
              ),
            )
            .toList(growable: false);
        return _list(filtered, localizations, modal: modal);
      },
    );
  }

  Widget _list(
    List<_Selectable> items,
    ContactKitLocalizations localizations, {
    required bool modal,
  }) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          localizations.noSelectableContacts,
          style: TextStyle(color: ContactTheme.secondaryText),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final selected = _selected.any((value) => value.key == item.key);
        return InkWell(
          key: ValueKey('selector-item-${item.key}'),
          onTap: () => _toggle(item),
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: modal ? 0 : 20,
              ),
              child: Row(
                children: [
                  KeyedSubtree(
                    key: ValueKey('selector-indicator-${item.key}'),
                    child: _SelectionIndicator(selected: selected),
                  ),
                  const SizedBox(width: 12),
                  ContactAvatar(
                    accountId: item.id,
                    title: item.title,
                    avatarUrl: item.avatarUrl,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 64,
                      alignment: AlignmentDirectional.centerStart,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: ContactTheme.divider),
                        ),
                      ),
                      child: _buildSelectableName(item),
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

  Widget _error(ContactKitLocalizations localizations) {
    return Center(
      child: Text(
        localizations.loadFailed,
        style: TextStyle(color: ContactTheme.secondaryText),
      ),
    );
  }

  Future<void> _toggle(_Selectable item) async {
    final localizations = ContactKitLocalizations.of(context)!;
    if (_selected.any((value) => value.key == item.key)) {
      _removeSelected(item);
      return;
    }
    if (_request.mode == ContactSelectorMode.single) {
      if (!_connected()) {
        _showMessage(localizations.networkUnavailable);
        return;
      }
      await _complete([item]);
      return;
    }
    if (_selected.length >= _request.maxSelection) {
      _showMessage(localizations.maxSelectionReached);
      return;
    }
    setState(() => _selected.add(item));
  }

  void _removeSelected(_Selectable item) {
    setState(() {
      _selected.removeWhere((value) => value.key == item.key);
      if (_selected.isEmpty) {
        _commentController.clear();
        _showSelectedList = false;
      }
    });
  }

  Future<void> _confirm() async {
    if (!_connected()) {
      _showMessage(ContactKitLocalizations.of(context)!.networkUnavailable);
      return;
    }
    await _complete(List<_Selectable>.of(_selected));
  }

  Future<void> _complete(List<_Selectable> items) async {
    final result = await _buildResult(items);
    if (!mounted) {
      return;
    }
    if (widget.onConfirm != null) {
      await widget.onConfirm!(result);
      return;
    }
    context.pop<ContactSelectionResult>(result);
  }

  Future<ContactSelectionResult> _buildResult(List<_Selectable> items) async {
    if (_request.mode == ContactSelectorMode.forward) {
      final conversationIds = <String>[];
      for (final item in items) {
        if (item.conversationId != null) {
          conversationIds.add(item.conversationId!);
          continue;
        }
        final service = ref.read(conversationIdServiceProvider);
        final id = item.kind == _SelectionKind.team
            ? await service.teamConversationId(item.id)
            : await service.p2pConversationId(item.id);
        if (id != null) {
          conversationIds.add(id);
        }
      }
      final comment = _commentController.text.trim();
      return ContactSelectionResult(
        conversationIds: conversationIds,
        comment: comment.isEmpty ? null : comment,
      );
    }
    return ContactSelectionResult(
      accountIds: items.map((item) => item.id).toList(growable: false),
      selectedContacts: items
          .map(
            (item) => ContactSelectionEntry(
              accountId: item.id,
              title: item.title,
              avatarUrl: item.avatarUrl,
            ),
          )
          .toList(growable: false),
    );
  }

  bool _connected() => ref.read(connectionStatusProvider);

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? ContactTheme.brand : Colors.transparent,
        border: selected
            ? null
            : Border.all(color: ContactTheme.checkboxBorder, width: 1),
      ),
      child: selected
          ? Icon(
              Icons.check,
              size: 14,
              color: ContactTheme.brandForeground,
            )
          : null,
    );
  }
}
