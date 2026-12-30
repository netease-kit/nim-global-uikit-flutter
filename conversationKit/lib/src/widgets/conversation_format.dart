// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/generated/conversation_kit_localizations.dart';

/// Resolves the localized summary text for [preview].
String conversationPreviewText(
  BuildContext context,
  ConversationMessagePreview preview,
) {
  final localizations = ConversationKitLocalizations.of(context)!;
  switch (preview.kind) {
    case MessagePreviewKind.text:
      return preview.text ?? '';
    case MessagePreviewKind.image:
      return localizations.messageImage;
    case MessagePreviewKind.audio:
      return localizations.messageAudio;
    case MessagePreviewKind.video:
      return localizations.messageVideo;
    case MessagePreviewKind.file:
      return localizations.messageFile;
    case MessagePreviewKind.call:
      switch (preview.callKind) {
        case CallPreviewKind.voice:
          return localizations.messageVoiceCall;
        case CallPreviewKind.video:
          return localizations.messageVideoCall;
        case null:
          return localizations.messageCall;
      }
    case MessagePreviewKind.notification:
      return localizations.messageNotification;
    case MessagePreviewKind.tip:
      return localizations.messageTip;
    case MessagePreviewKind.location:
      return localizations.messageLocation;
    case MessagePreviewKind.custom:
      final text = preview.text?.trim();
      return text == null || text.isEmpty
          ? localizations.messageUnsupported
          : text;
    case MessagePreviewKind.revoked:
      return localizations.messageRevoked;
    case MessagePreviewKind.empty:
      return '';
  }
}

/// Formats [time] for the conversation list.
String conversationTimeText(BuildContext context, DateTime time) {
  final now = DateTime.now();
  final locale = Localizations.localeOf(context).toLanguageTag();
  String pattern;
  if (time.year == now.year && time.month == now.month && time.day == now.day) {
    pattern = 'HH:mm';
  } else if (time.year == now.year) {
    pattern = 'MM/dd';
  } else {
    pattern = 'yyyy/MM/dd';
  }
  try {
    return DateFormat(pattern, locale).format(time);
  } catch (_) {
    return DateFormat(pattern).format(time);
  }
}
