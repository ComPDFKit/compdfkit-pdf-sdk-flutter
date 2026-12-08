// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';

/// Visual tokens used exclusively by the browser example experience.
abstract final class WebExampleDesign {
  static const Color background = Color(0xFFF6F8FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color panelBackground = Color(0xFFF8FAFC);
  static const Color surfaceMuted = Color(0xFFF3F6FA);
  static const Color workspace = Color(0xFFE7ECF2);
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderDark = Color(0xFFD5DCE5);
  static const Color text = Color(0xFF172033);
  static const Color textMuted = Color(0xFF66758A);
  static const Color primary = Color(0xFF335CFF);
  static const Color primarySoft = Color(0xFFEAF2FF);
  static const Color tealSoft = Color(0xFFE6F7F5);
  static const Color amberSoft = Color(0xFFFFF4DC);

  static const double desktopContentWidth = 1440;
  static const double categoryContentWidth = 1200;
  static const double workspaceBreakpoint = 1080;
  static const double workspacePanelWidth = 328;
  static const double workspaceMinimumViewerHeight = 680;
}
