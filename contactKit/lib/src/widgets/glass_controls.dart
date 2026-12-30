// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../contact_theme.dart';

/// The 44pt circular glass button used by the Figma navigation bars.
class ContactGlassCircleButton extends StatelessWidget {
  const ContactGlassCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.size = 44,
    this.iconSize = 24,
  });

  /// Asset path under `assets/icons/`.
  final String icon;

  final VoidCallback? onPressed;
  final String? semanticLabel;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ContactTheme.glassButtonBackground,
            border: Border.all(
              color: ContactTheme.glassButtonBorder,
              width: 0.55,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x05000000),
                offset: Offset(0, 8.8),
                blurRadius: 16.5,
              ),
            ],
          ),
          child: ClipOval(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: Center(
                  child: SvgPicture.asset(
                    icon,
                    package: 'contact_kit',
                    width: iconSize,
                    height: iconSize,
                    colorFilter: ColorFilter.mode(
                      ContactTheme.primaryText,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The pill shaped glass action used for `Done` in the Figma headers.
class ContactGlassPillButton extends StatelessWidget {
  const ContactGlassPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.width = 72,
    this.height = 44,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final double width;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ContactTheme.glassButtonBackground,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: ContactTheme.glassButtonBorder,
              width: 0.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x05000000),
                offset: Offset(0, 8),
                blurRadius: 15,
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(26),
              onTap: enabled ? onPressed : null,
              child: Center(
                child: busy
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: UIKitPalette.brand,
                        ),
                      )
                    : Text(
                        label,
                        style: TextStyle(
                          color: enabled
                              ? ContactTheme.brand
                              : ContactTheme.secondaryText,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          height: 26 / 17,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
