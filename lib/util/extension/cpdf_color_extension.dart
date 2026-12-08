// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:ui';

import 'package:flutter/material.dart';

/// extension [Color] class
/// toHex: Colors.white.toHex() => '#FFFFFFFF'
/// formHex: '#FFFFFF' => Colors.white
extension HexColor on Color {
  /// Returns the 32-bit ARGB integer value of this color, compatible with
  /// Flutter 3.22+ (before `Color.toARGB32` was introduced in Flutter 3.27).
  // ignore: deprecated_member_use
  int toCompatArgb32() => value;

  /// Colors.white.toHex() => '#FFFFFFFF'
  String toHex({bool leadingHashSign = true}) {
    final hex = toCompatArgb32().toRadixString(16).padLeft(8, '0');
    return '${leadingHashSign ? '#' : ''}$hex';
  }

  /// formHex: '#FFFFFF' => Colors.white
  static Color fromHex(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}
