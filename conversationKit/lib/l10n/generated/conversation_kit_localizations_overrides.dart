// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';

import 'conversation_kit_localizations.dart';

/// A localized string overlay for the generated ConversationKitLocalizations resource.
///
/// Only zero-argument getters are overridden. Parameterized messages keep the
/// generated plural/placeholder behavior and are forwarded to the base locale.
class ConversationKitLocalizationsOverride
    extends ConversationKitLocalizations {
  ConversationKitLocalizationsOverride(this._base, this.overrides)
      : super(_base.localeName);

  final ConversationKitLocalizations _base;
  final Map<String, String> overrides;

  String _text(String key, String fallback) => overrides[key] ?? fallback;

  @override
  String get conversations => _text('conversations', _base.conversations);

  @override
  String get openChat => _text('openChat', _base.openChat);

  @override
  String get chatTitle => _text('chatTitle', _base.chatTitle);

  @override
  String get searchMessage => _text('searchMessage', _base.searchMessage);

  @override
  String get friends => _text('friends', _base.friends);

  @override
  String get addFriend => _text('addFriend', _base.addFriend);

  @override
  String get joinGroup => _text('joinGroup', _base.joinGroup);

  @override
  String get discussionGroup => _text('discussionGroup', _base.discussionGroup);

  @override
  String get advancedGroup => _text('advancedGroup', _base.advancedGroup);

  @override
  String get pin => _text('pin', _base.pin);

  @override
  String get unpin => _text('unpin', _base.unpin);

  @override
  String get mute => _text('mute', _base.mute);

  @override
  String get unmute => _text('unmute', _base.unmute);

  @override
  String get deleteConversation =>
      _text('deleteConversation', _base.deleteConversation);

  @override
  String get cancel => _text('cancel', _base.cancel);

  @override
  String get delete => _text('delete', _base.delete);

  @override
  String get deleteConversationTitle =>
      _text('deleteConversationTitle', _base.deleteConversationTitle);

  @override
  String get deleteConversationMessage =>
      _text('deleteConversationMessage', _base.deleteConversationMessage);

  @override
  String get deleteChatTitle => _text('deleteChatTitle', _base.deleteChatTitle);

  @override
  String get mentionedMe => _text('mentionedMe', _base.mentionedMe);

  @override
  String get messageImage => _text('messageImage', _base.messageImage);

  @override
  String get messageAudio => _text('messageAudio', _base.messageAudio);

  @override
  String get messageVideo => _text('messageVideo', _base.messageVideo);

  @override
  String get messageFile => _text('messageFile', _base.messageFile);

  @override
  String get messageCall => _text('messageCall', _base.messageCall);

  @override
  String get messageVoiceCall =>
      _text('messageVoiceCall', _base.messageVoiceCall);

  @override
  String get messageVideoCall =>
      _text('messageVideoCall', _base.messageVideoCall);

  @override
  String get messageNotification =>
      _text('messageNotification', _base.messageNotification);

  @override
  String get messageTip => _text('messageTip', _base.messageTip);

  @override
  String get messageLocation => _text('messageLocation', _base.messageLocation);

  @override
  String get messageCustom => _text('messageCustom', _base.messageCustom);

  @override
  String get messageRevoked => _text('messageRevoked', _base.messageRevoked);

  @override
  String get messageUnsupported =>
      _text('messageUnsupported', _base.messageUnsupported);

  @override
  String get emptyConversations =>
      _text('emptyConversations', _base.emptyConversations);

  @override
  String get emptyConversationsHint =>
      _text('emptyConversationsHint', _base.emptyConversationsHint);

  @override
  String get loadFailed => _text('loadFailed', _base.loadFailed);

  @override
  String get retry => _text('retry', _base.retry);

  @override
  String get networkUnavailable =>
      _text('networkUnavailable', _base.networkUnavailable);

  @override
  String get pinFailed => _text('pinFailed', _base.pinFailed);

  @override
  String get muteFailed => _text('muteFailed', _base.muteFailed);

  @override
  String get deleteFailed => _text('deleteFailed', _base.deleteFailed);

  @override
  String get loading => _text('loading', _base.loading);

  @override
  String get searchNotAvailable =>
      _text('searchNotAvailable', _base.searchNotAvailable);

  @override
  String deleteChatMessage(String title) => _base.deleteChatMessage(title);
}

/// Delegate that wraps the generated locale with host-provided string values.
///
/// Put this delegate before ConversationKitLocalizations.delegate in MaterialApp.localizationsDelegates.
class ConversationKitLocalizationsOverrideDelegate
    extends LocalizationsDelegate<ConversationKitLocalizations> {
  const ConversationKitLocalizationsOverrideDelegate(
      [this.overrides = const <String, String>{}]);

  final Map<String, String> overrides;

  @override
  bool isSupported(Locale locale) =>
      ConversationKitLocalizations.delegate.isSupported(locale);

  @override
  Future<ConversationKitLocalizations> load(Locale locale) async {
    final base = await ConversationKitLocalizations.delegate.load(locale);
    return ConversationKitLocalizationsOverride(base, overrides);
  }

  @override
  bool shouldReload(
          covariant ConversationKitLocalizationsOverrideDelegate old) =>
      old.overrides != overrides;
}
