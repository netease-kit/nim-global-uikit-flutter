// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';

/// The UI state of the conversation list.
class ConversationListState {
  /// Creates a conversation list state.
  const ConversationListState({
    required this.items,
    required this.nextOffset,
    required this.finished,
    this.loadingMore = false,
    this.error,
  });

  /// The sorted conversations currently loaded.
  final List<ConversationSummary> items;

  /// The offset to use for the next page.
  final int nextOffset;

  /// Whether the repository has no more conversations.
  final bool finished;

  /// Whether a next-page request is in flight.
  final bool loadingMore;

  /// The last page-load error, if any.
  final Object? error;

  /// Returns a copy with the provided fields replaced.
  ConversationListState copyWith({
    List<ConversationSummary>? items,
    int? nextOffset,
    bool? finished,
    bool? loadingMore,
    Object? error,
    bool clearError = false,
  }) {
    return ConversationListState(
      items: items ?? this.items,
      nextOffset: nextOffset ?? this.nextOffset,
      finished: finished ?? this.finished,
      loadingMore: loadingMore ?? this.loadingMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
