// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../contact_theme.dart';

/// The blurred hero background used by the profile-style pages.
///
/// Figma node `24053-19599` stacks three layers inside a 402×364pt frame:
/// a `#F0F2F5` base, a white-to-transparent gradient and a 676×520pt image
/// placed at `(-8, -78)` with a 6pt blur. The group application page
/// (`24087-14315`) reuses the same background. Dark mode stays on the flat
/// panel.
class ContactProfileBackground extends StatelessWidget {
  const ContactProfileBackground({super.key, this.imageKey});

  /// Optional key applied to the background image, used by page tests.
  final Key? imageKey;

  static const double _designWidth = 402;
  static const double _height = 364;
  static const double _imageLeft = -8;
  static const double _imageTop = -78;
  static const double _imageWidth = 676;
  static const double _imageHeight = 520;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        height: _height,
        child: ColoredBox(
          color: ContactTheme.panelBackground,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = constraints.maxWidth / _designWidth;
              return ClipRect(
                child: Stack(
                  children: [
                    Positioned(
                      left: -112 * scale,
                      top: -118 * scale,
                      width: 625 * scale,
                      height: 481 * scale,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              ContactTheme.profileGradientTop,
                              ContactTheme.profileGradientTop,
                              ContactTheme.profileGradientFade,
                              ContactTheme.profileGradientFade,
                            ],
                            stops: const [0, 0.70, 0.97, 1],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: _imageLeft * scale,
                      top: _imageTop * scale,
                      width: _imageWidth * scale,
                      height: _imageHeight * scale,
                      child: ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(
                          sigmaX: 6,
                          sigmaY: 6,
                        ),
                        child: Image.asset(
                          'assets/backgrounds/friend_profile_background.png',
                          key: imageKey,
                          package: 'contact_kit',
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
