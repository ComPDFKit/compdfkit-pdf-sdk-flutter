// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:io';

import 'package:compdfkit_flutter/channel/cpdf_channel_contract.dart';
import 'package:compdfkit_flutter/channel/cpdf_method_spec.dart';
import 'package:compdfkit_flutter/configuration/cpdf_configuration.dart';
import 'package:compdfkit_flutter/document/cpdf_font_name.dart';
import 'package:compdfkit_flutter/signature/cpdf_certificate.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

export 'package:compdfkit_flutter/annotation/cpdf_annotation_state.dart';
export 'package:compdfkit_flutter/document/cpdf_extract_image_result.dart';
export 'package:compdfkit_flutter/document/cpdf_pdf_standard.dart';
export 'package:compdfkit_flutter/document/optimize/cpdf_color_space_convert_options.dart';
export 'package:compdfkit_flutter/document/optimize/cpdf_compress_algorithm.dart';
export 'package:compdfkit_flutter/document/optimize/cpdf_optimize_exception.dart';
export 'package:compdfkit_flutter/document/optimize/cpdf_optimize_flag.dart';
export 'package:compdfkit_flutter/document/optimize/cpdf_optimize_image_options.dart';
export 'package:compdfkit_flutter/document/optimize/cpdf_optimize_options.dart';
export 'package:compdfkit_flutter/document/optimize/cpdf_optimize_result.dart';
export 'package:compdfkit_flutter/signature/cpdf_certificate.dart';
export 'package:compdfkit_flutter/signature/cpdf_digital_signature.dart';
export 'package:compdfkit_flutter/signature/cpdf_signature_ltv.dart';
export 'package:compdfkit_flutter/signature/cpdf_signature_rules.dart';
export 'package:compdfkit_flutter/thumbnail/cpdf_page_thumbnail.dart';

export 'platform/cpdf_reader_platform.dart';

/// ComPDFKit plugin to load PDF and image documents on both platform iOS and Android.
///
/// {@category sdk-core}
class ComPDFKit {
  static const MethodChannel _methodChannel =
      MethodChannel('com.compdfkit.flutter.plugin');

  /// Please enter your ComPDFKit license to initialize the ComPDFKit SDK.<br/>
  /// This method is used for offline license authentication.
  /// In version **1.13.0**, we have introduced a brand-new online authentication licensing scheme.
  /// By default, the ComPDFKit SDK performs online authentication.
  /// If you are unsure about the type of your license, please contact the [ComPDFKit team.](https://www.compdf.com/support).
  ///
  /// **samples:**<br/>
  /// ```dart
  /// ComPDFKit.init('your compdfkit license')
  /// ```

  static Future<bool> init(String key) async {
    return await _methodChannel
        .invokeSpec(CPDFSdkMethods.initSdk, {CPDFChannelKeys.key: key});
  }

  /// Please enter your ComPDFKit license to initialize the ComPDFKit SDK.<br/>
  /// This method is used for online license authentication
  /// In version **1.13.0**, we have introduced a brand-new online authentication licensing scheme.
  /// By default, the ComPDFKit SDK performs online authentication.
  /// If you obtained your ComPDFKit License before the release of version 1.13.0, please use [ComPDFKit.init] <br/>
  /// If you are unsure about the type of your license, please contact the [ComPDFKit team.](https://www.compdf.com/support).
  ///
  /// **samples:**<br/>
  /// **online auth**
  /// ```dart
  /// ComPDFKit.initialize(androidOnlineLicense : 'your android platform compdfkit license', iosOnlineLicense: 'your ios platform compdfkit license')
  /// ```
  static Future<bool> initialize(
      {required String androidOnlineLicense,
      required String iosOnlineLicense}) async {
    return await _methodChannel.invokeSpec(CPDFSdkMethods.initSdkKeys, {
      CPDFChannelKeys.androidOnlineLicense: androidOnlineLicense,
      CPDFChannelKeys.iosOnlineLicense: iosOnlineLicense
    });
  }

  /// Initializes the ComPDFKit SDK using a specified license file path.
  ///
  /// **Since v2.4.3**, this method supports automatic detection of the license file type
  /// (online or offline) based on its contents and performs the appropriate verification.
  ///
  /// ### License File Placement
  /// - **Android:** Place the license file in the project's `assets` directory.
  /// - **iOS:** Place the license file in the Xcode project's main bundle.
  /// - Alternatively, copy the license file from Flutter assets to device storage at runtime.
  ///
  /// ### Usage Examples:
  /// ```dart
  /// // Android: Load from assets folder
  /// ComPDFKit.initWithPath('assets://compdfkit_license.xml');
  ///
  /// // iOS: Load from the main bundle
  /// ComPDFKit.initWithPath('compdfkit_license.xml');
  ///
  /// // Cross-platform: Copy from Flutter assets to local file path
  /// final licenseFile = await extractAsset(context, 'assets/license_key_flutter.xml');
  /// ComPDFKit.initWithPath(licenseFile.path);
  /// ```
  static Future<bool> initWithPath(String licenseFilePath) async {
    return await _methodChannel.invokeSpec(
        CPDFSdkMethods.initSdkWithPath, licenseFilePath);
  }

  /// Get the version code of the ComPDFKit SDK.
  static Future<String> getVersionCode() async {
    String versionCode =
        await _methodChannel.invokeSpec(CPDFSdkMethods.sdkVersionCode);
    return versionCode;
  }

  /// Get the version information of ComPDFKit SDK.
  static Future<String> getSDKBuildTag() async {
    String buildTag =
        await _methodChannel.invokeSpec(CPDFSdkMethods.sdkBuildTag);
    return buildTag;
  }

  /// Enter the local PDF file path, document password (if required),
  /// and configuration parameters, and display the PDF document in a new window.
  ///
  /// **for Samples:**
  /// ```dart
  /// ComPDFKit.openDocument(
  ///     'xxx/compdfkit.pdf',
  ///     password : '',
  ///     configuration:CPDFConfiguration())
  /// ```
  static void openDocument(String document,
      {String? password, CPDFConfiguration? configuration}) async {
    await _methodChannel
        .invokeSpec(CPDFSdkMethods.openDocument, <String, dynamic>{
      CPDFChannelKeys.document: document,
      CPDFChannelKeys.password: password,
      CPDFChannelKeys.configuration: configuration?.toJson()
    });
  }

  /// Retrieve the path of your operating system's temporary directory.
  /// Supports Android and iOS only for now.
  static Future<Directory> getTemporaryDirectory() async {
    final String? path =
        await _methodChannel.invokeSpec(CPDFSdkMethods.getTemporaryDirectory);
    if (path == null) {
      throw Exception('Unable to get temporary directory');
    }
    return Directory(path);
  }

  /// Delete annotated electronic signature file list data
  /// **for Samples:**
  /// ```dart
  /// ComPDFKit.removeSignFileList()
  /// ```
  static Future<bool> removeSignFileList() async {
    return await _methodChannel.invokeSpec(CPDFSdkMethods.removeSignFileList);
  }

  static Future<String?> pickFile() async {
    final String? filePath =
        await _methodChannel.invokeSpec(CPDFSdkMethods.pickFile);
    return filePath;
  }

  /// This method is supported only on the Android platform. It is used to create a URI for saving a file on the Android device.
  /// The file is saved in the `Downloads` directory by default, but you can specify a subdirectory within `Downloads` using the
  /// [childDirectoryName] parameter. If the [childDirectoryName] is not provided, the file will be saved directly in the `Downloads` directory.
  /// The [fileName] parameter is required to specify the name of the file (e.g., `test.pdf`).
  ///
  /// Example usage:
  /// ```dart
  /// String? uri = await ComPDFKit.createUri('test.pdf');
  /// ```
  ///
  /// - [fileName] (required) specifies the name of the file, for example `test.pdf`.
  /// - [childDirectoryName] (optional) specifies a subdirectory within the `Downloads` folder.
  /// - [mimeType] (optional) is the MIME type of the file, defaulting to `application/pdf`.
  static Future<String?> createUri(String fileName,
      {String? childDirectoryName, String mimeType = 'application/pdf'}) async {
    final String? uri =
        await _methodChannel.invokeSpec(CPDFSdkMethods.createUri, {
      CPDFChannelKeys.fileName: fileName,
      CPDFChannelKeys.childDirectoryName: childDirectoryName,
      CPDFChannelKeys.mimeType: mimeType
    });
    return uri;
  }

  /// Import font directory and configure whether to include system fonts.
  ///
  /// - Parameters:
  ///   - **dirPath**: The directory path where the font files are stored.
  ///     The imported fonts will be available for selection in text annotations and content editing, resolving issues with missing text in certain languages.
  ///   - **addSysFont**: Whether to include system fonts. Default is `true`, which will show system fonts in the font list.
  ///
  /// Note:
  /// This method must be called before [ComPDFKit.init] or [ComPDFKit.initialize], otherwise the settings will have no effect.
  ///
  /// Example:
  /// ```dart
  /// ComPDFKit.setImportFontDir('path/to/your/font', addSysFont: true);
  /// ComPDF
  static Future<bool> setImportFontDir(String dirPath,
      {bool addSysFont = true}) async {
    try {
      return await _methodChannel.invokeSpec(
          CPDFSdkMethods.setImportFontDirectory, {
        CPDFChannelKeys.dirPath: dirPath,
        CPDFChannelKeys.addSysFont: addSysFont
      });
    } catch (e) {
      debugPrint("setImportFontDir error: $e");
      return false;
    }
  }

  /// Updates the font directory and configures whether to include system fonts.
  /// This method is primarily used to dynamically update the font directory after initializing the SDK.
  ///
  /// - Parameters:
  ///   - **dirPath**: The directory path where the font files are stored.
  ///   - **addSysFont**: Whether to include system fonts. Default is `true`, which will show system fonts in the font list.
  ///
  /// Note:
  /// If you have loaded a document using [CPDFReaderWidget], and there are annotations or content edits that use fonts not imported,
  /// the text may not display correctly. After updating the font directory with this method, you need to reload the document
  /// to see the updated font list using the [CPDFReaderWidgetController.reloadPages2()] method.
  ///
  /// Example:
  /// ```dart
  /// ComPDFKit.updateImportFontDir('path/to/your/font', addSysFont: true);
  /// ```
  ///
  /// Returns:
  /// A [Future] that resolves to `true` if the font directory was successfully updated, or `false` if an error occurred.
  static Future<bool> updateImportFontDir(String dirPath,
      {bool addSysFont = true}) async {
    try {
      return await _methodChannel.invokeSpec(
          CPDFSdkMethods.updateImportFontDirectory, {
        CPDFChannelKeys.dirPath: dirPath,
        CPDFChannelKeys.addSysFont: addSysFont
      });
    } catch (e) {
      debugPrint("updateImportFontDir error: $e");
      return false;
    }
  }

  static Future<bool> createDocumentInstance(String id) async {
    return await _methodChannel.invokeSpec(
        CPDFSdkMethods.createDocumentPlugin, id);
  }

  static Future<bool> createDocument(String id) async {
    return await _methodChannel.invokeSpec(CPDFSdkMethods.createDocument, id);
  }

  /// Generates a PKCS#12 certificate at [request.outputPath].
  ///
  /// Returns `true` when the certificate file was created successfully.
  ///
  /// example:
  /// ```dart
  /// final directory = await ComPDFKit.getTemporaryDirectory();
  /// final created = await ComPDFKit.generatePkcs12Certificate(
  ///   CPDFCertificateRequest(
  ///     subject: const CPDFCertificateSubject(
  ///       commonName: 'ComPDF Flutter QA',
  ///       organization: 'PDF Technologies',
  ///     ),
  ///     password: 'certificate-password',
  ///     outputPath: '${directory.path}/qa-certificate.p12',
  ///   ),
  /// );
  /// ```
  static Future<bool> generatePkcs12Certificate(
      CPDFCertificateRequest request) async {
    return await _methodChannel.invokeSpec(
      CPDFSdkMethods.generatePkcs12Certificate,
      request.toJson(),
    );
  }

  /// Checks whether [password] opens the PKCS#12 certificate at [path].
  ///
  /// Call this before [loadPkcs12Certificate] to keep an invalid password in
  /// the current input flow instead of attempting to load certificate metadata.
  ///
  /// example:
  /// ```dart
  /// final isValid = await ComPDFKit.checkPkcs12CertificatePassword(
  ///   '/path/to/certificate.p12',
  ///   'certificate-password',
  /// );
  /// if (isValid) {
  ///   // The certificate can be loaded safely.
  /// }
  /// ```
  static Future<bool> checkPkcs12CertificatePassword(
      String path, String password) async {
    return await _methodChannel.invokeSpec(
      CPDFSdkMethods.checkPkcs12CertificatePassword,
      <String, String>{
        CPDFChannelKeys.path: path,
        CPDFChannelKeys.password: password
      },
    );
  }

  /// Loads certificate metadata from a PKCS#12 file.
  ///
  /// Returns `null` when the file cannot be loaded or its certificate is not
  /// valid. The returned [CPDFCertificateInfo.isTrusted] value reflects the
  /// application trust store.
  ///
  /// example:
  /// ```dart
  /// final certificate = await ComPDFKit.loadPkcs12Certificate(
  ///   '/path/to/certificate.p12',
  ///   'certificate-password',
  /// );
  /// if (certificate != null) {
  ///   print('Subject: ${certificate.subject}');
  ///   print('Trusted: ${certificate.isTrusted}');
  /// }
  /// ```
  static Future<CPDFCertificateInfo?> loadPkcs12Certificate(
      String path, String password) async {
    final result = await _methodChannel.invokeSpec(
      CPDFSdkMethods.loadPkcs12Certificate,
      <String, String>{
        CPDFChannelKeys.path: path,
        CPDFChannelKeys.password: password
      },
    );
    if (result is! Map) return null;
    return CPDFCertificateInfo.fromJson(Map<String, dynamic>.from(result));
  }

  /// Configures the application certificate trust directories.
  ///
  /// Custom certificate directories are currently unsupported. The SDK manages
  /// certificate storage inside the application sandbox and returns an
  /// unsupported-operation error on Android and iOS.
  ///
  /// example:
  /// ```dart
  /// final configured = await ComPDFKit.configureTrustedCertificateDirectories(
  ///   trustedDirectory: '/path/to/trusted-certificates',
  ///   exportDirectory: '/path/to/exported-certificates',
  /// );
  /// ```
  static Future<bool> configureTrustedCertificateDirectories({
    required String trustedDirectory,
    required String exportDirectory,
  }) async {
    return await _methodChannel.invokeSpec(
      CPDFSdkMethods.configureTrustedCertificateDirectories,
      <String, String>{
        CPDFChannelKeys.trustedDirectory: trustedDirectory,
        CPDFChannelKeys.exportDirectory: exportDirectory,
      },
    );
  }

  /// Adds a PKCS#12 certificate to the application trust store.
  ///
  /// Reload the certificate with [loadPkcs12Certificate] after this call to
  /// obtain the updated [CPDFCertificateInfo.isTrusted] state.
  ///
  /// example:
  /// ```dart
  /// final trusted = await ComPDFKit.addTrustedCertificate(
  ///   '/path/to/certificate.p12',
  ///   'certificate-password',
  /// );
  /// if (trusted) {
  ///   final certificate = await ComPDFKit.loadPkcs12Certificate(
  ///     '/path/to/certificate.p12',
  ///     'certificate-password',
  ///   );
  ///   print(certificate?.isTrusted);
  /// }
  /// ```
  static Future<bool> addTrustedCertificate(
      String path, String password) async {
    return await _methodChannel.invokeSpec(
      CPDFSdkMethods.addTrustedCertificate,
      <String, String>{
        CPDFChannelKeys.path: path,
        CPDFChannelKeys.password: password
      },
    );
  }

  /// Retrieve the list of available fonts in the ComPDFKit SDK.
  /// Each font is represented by a [CPDFFontName] object containing the family
  /// name, PostScript names, and style names.
  ///
  /// Example:
  /// ```dart
  /// List<CPDFFontName> fonts = await ComPDFKit.getFonts();
  /// ```
  static Future<List<CPDFFontName>> getFonts() async {
    try {
      final dynamic fontsJson =
          await _methodChannel.invokeSpec(CPDFSdkMethods.getFonts);
      if (fontsJson is List) {
        return fontsJson
            .whereType<Map>()
            .map<CPDFFontName>((fontMap) =>
                CPDFFontName.fromJson(Map<String, dynamic>.from(fontMap)))
            .toList();
      }
    } catch (e) {
      debugPrint('getFonts error: $e');
    }
    return <CPDFFontName>[];
  }
}
