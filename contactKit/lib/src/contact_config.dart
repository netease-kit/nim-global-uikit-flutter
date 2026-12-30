// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Host-overridable configuration for the contacts module.
class ContactKitConfig {
  /// Creates a contacts configuration.
  const ContactKitConfig({
    this.enableTeam = true,
    this.groupJoinApprovalEnabled = true,
    this.selectorDefaultLimit = 10,
  });

  /// Whether group features are available.
  final bool enableTeam;

  /// Whether group join verification is enabled.
  final bool groupJoinApprovalEnabled;

  /// The default selection limit when a caller does not provide one.
  final int selectorDefaultLimit;
}

/// Provides the contacts configuration. Hosts may override this provider.
final contactKitConfigProvider = Provider<ContactKitConfig>(
  (_) => const ContactKitConfig(),
);
