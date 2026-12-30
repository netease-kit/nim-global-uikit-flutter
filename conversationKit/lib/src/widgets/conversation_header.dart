// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../l10n/generated/conversation_kit_localizations.dart';
import 'conversation_plus_menu.dart';
import 'conversation_theme.dart';

/// The brand, search entry and top-right menu of the conversation page.
class ConversationHeader extends StatefulWidget {
  /// Creates a conversation header.
  const ConversationHeader({
    super.key,
    required this.onSearch,
    required this.onMenuAction,
  });

  /// Called when the search entry is tapped.
  final VoidCallback onSearch;

  /// Called when a menu action is selected.
  final ValueChanged<ConversationMenuAction> onMenuAction;

  @override
  State<ConversationHeader> createState() => _ConversationHeaderState();
}

class _ConversationHeaderState extends State<ConversationHeader> {
  final _plusKey = GlobalKey();

  Future<void> _openMenu() async {
    final anchor = _plusKey.currentContext?.findRenderObject();
    if (anchor is! RenderBox) {
      return;
    }
    final action = await showConversationPlusMenu(
      context,
      anchor: anchor,
    );
    if (!mounted || action == null) {
      return;
    }
    widget.onMenuAction(action);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ConversationKitLocalizations.of(context)!;
    return Column(
      children: [
        SizedBox(
          height: ConversationTheme.headerHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                // Figma: 48pt brand mark, 12pt before the title.
                SvgPicture.asset(
                  'assets/icons/ic_im.svg',
                  package: 'conversation_kit',
                  width: 48,
                  height: 48,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    localizations.chatTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ConversationTheme.headerTitle,
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      height: 40 / 32,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                _buildPlusButton(),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: _SearchEntry(
            hint: localizations.searchMessage,
            onTap: widget.onSearch,
          ),
        ),
      ],
    );
  }

  Widget _buildPlusButton() {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).showMenuTooltip,
      child: InkResponse(
        key: _plusKey,
        onTap: _openMenu,
        radius: 20,
        containedInkWell: true,
        highlightShape: BoxShape.circle,
        child: SizedBox(
          key: const ValueKey('conversationPlusButton'),
          width: 40,
          height: 40,
          child: Center(
            child: SvgPicture.asset(
              'assets/icons/ic_plus.svg',
              package: 'conversation_kit',
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                ConversationTheme.headerIcon,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The read-only search entry. Figma: 40pt tall, 20pt radius, `#F0F2F5`.
class _SearchEntry extends StatelessWidget {
  const _SearchEntry({required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ConversationTheme.searchBackground,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/icons/ic_search.svg',
                  package: 'conversation_kit',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    ConversationTheme.searchIcon,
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
                      color: ConversationTheme.searchHint,
                      fontSize: 13,
                      height: 1.3,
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
