// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

/// NIM conversation identifiers are `type|scope|targetId`, for example
/// `p2p|1|account_123` or `team|1|team_456`. Some tests and older call sites
/// use a colon form (`p2p:account_123`), so both separators are accepted.
///
/// Anything that needs the peer account id or the team id must go through
/// [conversationTargetId]; treating the whole identifier as the target
/// silently breaks profile lookups (no name, no avatar).
String conversationTargetId(String conversationId) {
  final segments = conversationId.split(RegExp(r'[|:]'));
  if (segments.length >= 3 && segments[2].isNotEmpty) return segments[2];
  if (segments.length == 2 && segments[1].isNotEmpty) return segments[1];
  return conversationId;
}

/// Whether [conversationId] is a group conversation.
///
/// [conversationType] wins when the route supplied it; otherwise the leading
/// segment of the identifier decides.
bool conversationIsTeam(String conversationId, String? conversationType) {
  if (conversationType != null && conversationType.isNotEmpty) {
    return conversationType == 'team' || conversationType == 'superTeam';
  }
  final head = conversationId.split(RegExp(r'[|:]')).first;
  return head == 'team' || head == 'superTeam';
}
