// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// A translucent bar whose backdrop blur samples whatever scrolls behind it.
///
/// Both the navigation bar and the composer bar use one: the gradient paints
/// the "frost" while [BackdropFilter] blurs the message list underneath.
class GlassBar extends StatelessWidget {
  const GlassBar({
    super.key,
    required this.colors,
    required this.stops,
    required this.sigma,
    this.child,
    this.opaqueAtBottom = false,
  });

  final List<Color> colors;
  final List<double> stops;
  final double sigma;
  final Widget? child;

  /// Bottom bars fade from opaque at the bottom edge upwards; top bars are the
  /// other way round.
  final bool opaqueAtBottom;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin:
                  opaqueAtBottom ? Alignment.bottomCenter : Alignment.topCenter,
              end:
                  opaqueAtBottom ? Alignment.topCenter : Alignment.bottomCenter,
              colors: colors,
              stops: stops,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
