// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage.dart';
import 'capabilities.dart';
import 'chat_content_repository.dart';
import 'draft_store.dart';
import 'favorite_repository.dart';
import 'message_repository.dart';
import 'message_search_repository.dart';
import 'pin_repository.dart';
import 'read_receipt_repository.dart';
import 'speech_to_text_service.dart';
import 'translation_service.dart';
import 'team_member_repository.dart';
import 'typing_service.dart';

/// Whether newly sent messages enable read receipts.
///
/// Defaults to true. Hosts (including the demo's "Message read receipts"
/// switch) can override this provider to match the domestic client, where
/// changing the setting controls the `readReceiptEnabled` flag on new sends.
final chatReadReceiptEnabledProvider = Provider<bool>((ref) => true);

final chatMessageRepositoryProvider = Provider<ChatMessageRepository>(
  (ref) {
    final repository = NimChatMessageRepository(
      readReceiptEnabled: () => ref.read(chatReadReceiptEnabledProvider),
    );
    ref.onDispose(repository.dispose);
    return repository;
  },
);

final pinRepositoryProvider = Provider<PinRepository>(
  (ref) {
    final repository = NimPinRepository();
    ref.onDispose(repository.dispose);
    return repository;
  },
);

final chatContentRepositoryProvider = Provider<ChatContentRepository>(
  (ref) => NimChatContentRepository(),
);

final favoriteRepositoryProvider = Provider<FavoriteRepository>(
  (ref) => NimFavoriteRepository(),
);

final messageSearchRepositoryProvider = Provider<MessageSearchRepository>(
  (ref) => NimMessageSearchRepository(),
);

final chatReadReceiptRepositoryProvider = Provider<ChatReadReceiptRepository>(
  (ref) => NimChatReadReceiptRepository(),
);

final chatTypingServiceProvider = Provider<ChatTypingService>(
  (ref) => NimChatTypingService(),
);

final chatTranslationServiceProvider = Provider<ChatTranslationService>(
  (ref) => NimChatTranslationService(),
);

final chatSpeechToTextServiceProvider = Provider<ChatSpeechToTextService>(
  (ref) => NimChatSpeechToTextService(),
);

final chatTeamMemberRepositoryProvider = Provider<ChatTeamMemberRepository>(
  (ref) => NimChatTeamMemberRepository(),
);

final chatDraftStoreProvider = Provider<ChatDraftStore>(
  (ref) => KeyValueChatDraftStore(ref.watch(keyValueStoreProvider)),
);

final chatCallCapabilityProvider = Provider<ChatCallCapability?>((ref) => null);

final stickerCapabilityProvider = Provider<StickerCapability?>((ref) => null);

/// Optional host-provided media and permission implementation.
final chatMediaCapabilityProvider =
    Provider<ChatMediaCapability?>((ref) => null);

/// Optional host-provided push policy.
final chatPushCapabilityProvider = Provider<ChatPushCapability?>((ref) => null);
