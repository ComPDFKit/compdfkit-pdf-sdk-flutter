// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/foundation.dart';

/// Initializes the browser Demo without invoking a native SDK.
///
/// Roboto is declared in pubspec.yaml so Flutter loads it locally during engine
/// initialization, before this application initializer can run. PDF fonts are
/// configured separately by the WebViewer host.
Future<void> initializePlatformSdk() async {
  debugPrint('GlobalInitializer: Web SDK initializes with the WebViewer page');
}
