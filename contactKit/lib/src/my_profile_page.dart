// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'contact_theme.dart';

/// A placeholder for the current user's profile page.
class MyProfilePage extends StatelessWidget {
  const MyProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(localizations.myProfileTitle)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_outline,
              size: 56,
              color: ContactTheme.offline,
            ),
            const SizedBox(height: 12),
            Text(
              localizations.myProfilePlaceholder,
              style: TextStyle(color: ContactTheme.secondaryText),
            ),
          ],
        ),
      ),
    );
  }
}
