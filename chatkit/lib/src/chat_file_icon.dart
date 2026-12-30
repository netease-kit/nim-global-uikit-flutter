// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Returns the bundled Figma file-type icon for [fileName].
String chatFileIconAsset(String? fileName) {
  final cleaned = (fileName ?? '').split(RegExp(r'[\\/]')).last;
  final dot = cleaned.lastIndexOf('.');
  final ext = dot >= 0 ? cleaned.substring(dot + 1).toLowerCase() : '';
  switch (ext) {
    case 'pdf':
      return 'assets/icons/chat_file_pdf.svg';
    case 'doc':
    case 'docx':
    case 'dox':
    case 'rtf':
      return 'assets/icons/chat_file_word.svg';
    case 'xls':
    case 'xlsx':
    case 'csv':
      return 'assets/icons/chat_file_xls.svg';
    case 'ppt':
    case 'pptx':
      return 'assets/icons/chat_file_ppt.svg';
    case 'txt':
    case 'text':
    case 'md':
      return 'assets/icons/chat_file_text.svg';
    default:
      return 'assets/icons/chat_file_all.svg';
  }
}

/// Multicolor file-type icon from the Figma component set `24531-14977`.
class ChatFileTypeIcon extends StatelessWidget {
  const ChatFileTypeIcon({
    super.key,
    required this.fileName,
    this.size = 40,
  });

  final String? fileName;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      chatFileIconAsset(fileName),
      package: 'chatkit',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
