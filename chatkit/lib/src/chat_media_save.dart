// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:io';

import 'package:chatcore/chatcore.dart';
import 'package:path_provider/path_provider.dart';

/// Saves an image/video attachment to the app documents directory.
Future<bool> saveChatMediaAttachment(
  ChatAttachment attachment, {
  required bool video,
}) async {
  try {
    final directory = await getApplicationDocumentsDirectory();
    final name = _mediaFileName(attachment, video);
    final target = File(
      '${directory.path}${Platform.pathSeparator}$name',
    );
    final localPath = attachment.localPath;
    if (localPath != null && localPath.isNotEmpty) {
      final source = File(localPath);
      if (await source.exists()) {
        await source.copy(target.path);
        return true;
      }
    }
    final url = attachment.url;
    if (url != null && url.isNotEmpty) {
      final client = HttpClient();
      try {
        final request = await client.getUrl(Uri.parse(url));
        final response = await request.close();
        if (response.statusCode < 200 || response.statusCode >= 300) {
          return false;
        }
        final bytes = await response.fold<List<int>>(
          <int>[],
          (previous, chunk) => previous..addAll(chunk),
        );
        await target.writeAsBytes(bytes, flush: true);
        return true;
      } finally {
        client.close(force: true);
      }
    }
  } catch (_) {
    // Fall through to the failure result.
  }
  return false;
}

String _mediaFileName(ChatAttachment attachment, bool video) {
  final fallback = video ? 'video.mp4' : 'image.jpg';
  String? candidate = attachment.fileName?.trim();
  if (candidate == null || candidate.isEmpty) {
    final url = attachment.url;
    if (url != null && url.isNotEmpty) {
      try {
        final segment = Uri.parse(url).pathSegments.last;
        if (segment.isNotEmpty) {
          candidate = segment;
        }
      } catch (_) {
        // Use the fallback name.
      }
    }
  }
  final cleaned = (candidate == null || candidate.isEmpty
          ? fallback
          : candidate.split(RegExp(r'[\\/]')).last)
      .replaceAll(RegExp(r'[<>:"|?*]'), '_');
  if (cleaned.isEmpty) {
    return fallback;
  }
  if (!cleaned.contains('.')) {
    return video ? '$cleaned.mp4' : '$cleaned.jpg';
  }
  return cleaned;
}
