// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'contact_theme.dart';

/// The Figma `23645-13836` default group avatars bundled with contactKit.
const List<String> groupAvatarPresets = <String>[
  'assets/group_avatars/preset_lightning.png',
  'assets/group_avatars/preset_smile.png',
  'assets/group_avatars/preset_chat.png',
  'assets/group_avatars/preset_building.png',
  'assets/group_avatars/preset_bulb.png',
  'assets/group_avatars/preset_shield.png',
  'assets/group_avatars/preset_rocket.png',
  'assets/group_avatars/preset_diamond.png',
];

/// A group avatar chosen on the device before the team is created.
class GroupAvatarSelection {
  const GroupAvatarSelection.preset(this.presetAsset) : filePath = null;

  const GroupAvatarSelection.file(this.filePath) : presetAsset = null;

  final String? presetAsset;
  final String? filePath;
}

/// Resolves a bundled preset avatar asset into a file the upload service can
/// read. Overridable in tests.
typedef GroupAvatarAssetResolver = Future<String> Function(String assetPath);

final groupAvatarAssetResolverProvider =
    Provider<GroupAvatarAssetResolver>((_) => resolveGroupAvatarAssetFile);

/// Copies a bundled default avatar to the temporary directory.
Future<String> resolveGroupAvatarAssetFile(String assetPath) async {
  ByteData data;
  try {
    // Assets of a path dependency are exposed under its package prefix.
    data = await rootBundle.load('packages/contact_kit/$assetPath');
  } catch (_) {
    data = await rootBundle.load(assetPath);
  }
  final directory = await getTemporaryDirectory();
  final name = assetPath.split('/').last;
  final file = File('${directory.path}/contact_group_avatar_$name');
  await file.writeAsBytes(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    flush: true,
  );
  return file.path;
}

/// Picks one of the bundled default avatars for a group without an avatar.
String randomGroupAvatarPreset([Random? random]) {
  final source = random ?? Random();
  return groupAvatarPresets[source.nextInt(groupAvatarPresets.length)];
}

/// Renders a circular preview of a locally chosen group avatar.
class GroupAvatarImage extends StatelessWidget {
  const GroupAvatarImage({
    super.key,
    required this.selection,
    this.size = 40,
    this.placeholder,
  });

  final GroupAvatarSelection selection;
  final double size;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final preset = selection.presetAsset;
    final filePath = selection.filePath;
    Widget child;
    if (preset != null) {
      child = Image.asset(
        preset,
        package: 'contact_kit',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _fallback(),
      );
    } else if (filePath != null) {
      child = Image.file(
        File(filePath),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _fallback(),
      );
    } else {
      child = _fallback();
    }
    return ClipOval(
      child: SizedBox(width: size, height: size, child: child),
    );
  }

  Widget _fallback() {
    return placeholder ??
        ColoredBox(
          color: ContactTheme.searchBackground,
          child: Center(
            child: Icon(
              Icons.camera_alt_outlined,
              size: 20,
              color: ContactTheme.secondaryText,
            ),
          ),
        );
  }
}
