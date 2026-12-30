// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The 20pt circular selector used by multi-select message lists.
///
/// Figma `OverSea/Selector` (`23990-68`): unselected is a 1px `#C6CAD0` ring,
/// selected is the brand-blue disc with a white check. Both states are the
/// SVG slices exported from Figma so the stroke and check geometry match.
class ChatSelector extends StatelessWidget {
  const ChatSelector({
    super.key,
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 20,
          height: 20,
          child: SvgPicture.asset(
            selected
                ? 'assets/icons/chat_selector_selected.svg'
                : 'assets/icons/chat_selector_unselected.svg',
            package: 'chatkit',
            width: 20,
            height: 20,
          ),
        ),
      ),
    );
  }
}
