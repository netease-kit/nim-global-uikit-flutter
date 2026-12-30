// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../contact_theme.dart';
import 'glass_controls.dart';

/// The 60pt navigation bar used by the contacts search pages.
///
/// It shows a centered 17pt semibold title with a 44pt glass back button on
/// the leading side, matching Figma `24087-15376` and `23551-15638`.
class ContactSearchHeader extends StatelessWidget {
  const ContactSearchHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.backButtonKey,
  });

  final String title;
  final VoidCallback onBack;
  final Key? backButtonKey;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: ContactTheme.primaryText,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
          PositionedDirectional(
            start: 20,
            child: ContactGlassCircleButton(
              key: backButtonKey,
              icon: 'assets/icons/ic_profile_back.svg',
              onPressed: onBack,
              semanticLabel:
                  MaterialLocalizations.of(context).backButtonTooltip,
            ),
          ),
        ],
      ),
    );
  }
}

/// The 40pt pill search field shared by the contacts search pages.
class ContactSearchField extends StatelessWidget {
  const ContactSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.showClear,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    this.fieldKey,
    this.clearKey,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final String hint;
  final bool showClear;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final Key? fieldKey;
  final Key? clearKey;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: ContactTheme.searchBackground,
        borderRadius: BorderRadius.circular(20),
      ),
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
            child: TextField(
              key: fieldKey,
              controller: controller,
              autofocus: autofocus,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: TextStyle(
                color: ContactTheme.primaryText,
                fontSize: 15,
                height: 1.5,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(
                  color: ContactTheme.searchPlaceholder,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (showClear)
            GestureDetector(
              key: clearKey,
              behavior: HitTestBehavior.opaque,
              onTap: onClear,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Icon(
                  Icons.cancel,
                  size: 16,
                  color: ContactTheme.searchPlaceholder,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
