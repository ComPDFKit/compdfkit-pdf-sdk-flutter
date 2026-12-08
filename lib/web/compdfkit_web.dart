// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

/// Web-specific SDK initialization.
class ComPDFKitWeb {
  ComPDFKitWeb._();

  /// The WebViewer runtime baseline targeted by this plugin.
  /// This is not a detected version of the application's installed runtime;
  /// the bridge verifies the deployed runtime against this version and
  /// reports [CPDFWebViewerErrorCode.versionMismatch] on drift.
  static const String version = '3.0.0';

  static String? _license;

  /// Stores the Web license in memory for subsequent viewer creation.
  ///
  /// Applications should supply this value using runtime configuration or
  /// `--dart-define`; do not commit production licenses to source control.
  ///
  /// Example: `await ComPDFKitWeb.initialize(webLicense);`
  static Future<bool> initialize(String license) async {
    if (license.trim().isEmpty) {
      throw ArgumentError.value(
        license,
        'license',
        'Web license cannot be empty',
      );
    }
    _license = license;
    return true;
  }

  /// Returns the initialized license or throws an actionable error.
  ///
  /// Example: `final license = ComPDFKitWeb.requireLicense();`
  static String requireLicense() {
    final license = _license;
    if (license == null || license.isEmpty) {
      throw StateError(
        'ComPDFKitWeb is not initialized. Call ComPDFKitWeb.initialize() '
        'before creating CPDFReaderWidget, or pass a license to the widget.',
      );
    }
    return license;
  }
}
