// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:io';

import 'package:compdfkit_flutter/compdfkit_native.dart';
import 'package:compdfkit_flutter/util/cpdf_file_util.dart';
import 'package:flutter/foundation.dart';

import '../constants/asset_paths.dart';
import '../utils/file_util.dart';

/// Initializes Android/iOS-only SDK resources.
Future<void> initializePlatformSdk() async {
  final fontDir = await extractAssetFolder('extraFonts/');
  await ComPDFKit.setImportFontDir(fontDir, addSysFont: true);
  debugPrint('GlobalInitializer: Font directory initialized');

  final File licenseFile = await CPDFFileUtil.extractAsset(
    AppAssets.licenseKeyFlutter,
    shouldOverwrite: false,
  );
  final initResult = await ComPDFKit.initWithPath(licenseFile.path);
  debugPrint('GlobalInitializer: SDK init result: $initResult');
}
