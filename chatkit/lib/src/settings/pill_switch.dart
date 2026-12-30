// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

import '../chat_theme.dart';

/// 46x28 track with a 23pt thumb, matching the Figma switch.
///
/// Shared by the single chat and group settings pages. While [busy] the switch
/// refuses taps so an optimistic write cannot be toggled twice.
class PillSwitch extends StatelessWidget {
  const PillSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.busy = false,
    this.compact = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool busy;

  /// Group settings use the 44x24 Figma switch; the single chat page keeps the
  /// original 46x28 so its own frame does not shift.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: busy ? null : () => onChanged(!value),
        child: Opacity(
          opacity: busy ? .6 : 1,
          child: SizedBox(
            width: compact ? 44 : 46,
            height: compact ? 24 : 28,
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  decoration: BoxDecoration(
                    color: value
                        ? ChatTheme.primary
                        : compact
                            ? ChatTheme.groupSwitchTrackOff
                            : ChatTheme.switchTrackOff,
                    borderRadius: BorderRadius.circular(compact ? 12 : 14),
                    border: compact && !value
                        ? Border.all(color: ChatTheme.groupSwitchBorder)
                        : null,
                  ),
                ),
                AnimatedAlign(
                  duration: const Duration(milliseconds: 160),
                  alignment:
                      value ? Alignment.centerRight : Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 2 : 2.5,
                    ),
                    child: Container(
                      width: compact ? 20 : 23,
                      height: compact ? 20 : 23,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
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
