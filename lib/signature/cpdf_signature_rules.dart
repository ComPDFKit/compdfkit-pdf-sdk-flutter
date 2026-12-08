// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/signature/cpdf_digital_signature.dart';
import 'package:compdfkit_flutter/signature/cpdf_signature_ltv.dart';

/// `PlatformException.code` values returned by the native signature,
/// certificate, timestamp and LTV handlers.
///
/// The Android constants in `CPDFConstants.SignatureErrorCode` and the iOS
/// constants in `CPDFConstants` must match these values exactly.
///
/// example:
/// ```dart
/// try {
///   await document.writeSignature(widget, outputPath, config);
/// } on PlatformException catch (e) {
///   if (e.code == CPDFSignatureErrorCode.signatureTimestampFailed) {
///     // The TSA could not be reached or rejected the request.
///   }
/// }
/// ```
///
/// Since 3.3.0.
class CPDFSignatureErrorCode {
  const CPDFSignatureErrorCode._();

  static const String invalidDocument = 'invalid_document';
  static const String ownerPermissionRequired = 'owner_permission_required';
  static const String certificateNotFound = 'certificate_not_found';
  static const String invalidCertificatePassword =
      'invalid_certificate_password';
  static const String certificateNotTrusted = 'certificate_not_trusted';
  static const String signatureWidgetNotFound = 'signature_widget_not_found';
  static const String signatureVerificationFailed =
      'signature_verification_failed';
  static const String signatureTimestampFailed = 'signature_timestamp_failed';
  static const String ltvReadinessFailed = 'ltv_readiness_failed';
  static const String ltvOutputInvalid = 'ltv_output_invalid';

  /// Returned by `ComPDFKit.generatePkcs12Certificate` for an incomplete
  /// request.
  static const String invalidCertificateRequest = 'INVALID_CERTIFICATE_REQUEST';

  /// Returned by `ComPDFKit.configureTrustedCertificateDirectories`.
  static const String unsupportedCertificateDirectoryConfiguration =
      'UNSUPPORTED_CERTIFICATE_DIRECTORY_CONFIGURATION';

  /// Every known code.
  static const List<String> values = <String>[
    invalidDocument,
    ownerPermissionRequired,
    certificateNotFound,
    invalidCertificatePassword,
    certificateNotTrusted,
    signatureWidgetNotFound,
    signatureVerificationFailed,
    signatureTimestampFailed,
    ltvReadinessFailed,
    ltvOutputInvalid,
    invalidCertificateRequest,
    unsupportedCertificateDirectoryConfiguration,
  ];
}

/// An RFC 3161 timestamp authority (TSA).
///
/// The native SDK contacts the TSA; Flutter only forwards [url]. Implement
/// this to supply the TSA from app configuration, or with a fake in tests so
/// no real service is contacted.
///
/// example:
/// ```dart
/// final CPDFTimestampServer tsa = CPDFTimestampServer.defaultServer;
/// final config = CPDFDigitalSignatureConfig(
///   certificatePath: certificatePath,
///   password: password,
///   timestampServerUrl: tsa.url,
/// );
/// ```
///
/// Since 3.3.0.
abstract class CPDFTimestampServer {
  const CPDFTimestampServer();

  /// A TSA at a fixed [url].
  const factory CPDFTimestampServer.url(String url) = _CPDFUrlTimestampServer;

  /// The public TSA used by the examples.
  static const CPDFTimestampServer defaultServer =
      CPDFTimestampServer.url('http://timestamp.digicert.com');

  /// The TSA URL, using `http` or `https`.
  String get url;
}

class _CPDFUrlTimestampServer extends CPDFTimestampServer {
  const _CPDFUrlTimestampServer(this.url);

  @override
  final String url;
}

/// One broken signature rule.
///
/// Since 3.3.0.
class CPDFSignatureRuleViolation {
  const CPDFSignatureRuleViolation({
    required this.name,
    required this.value,
    required this.message,
  });

  /// The argument that broke the rule, such as `config.timestampServerUrl`.
  final String name;

  /// The rejected value.
  final Object? value;
  final String message;

  /// The [ArgumentError] thrown for this violation.
  ArgumentError toArgumentError() => ArgumentError.value(value, name, message);

  @override
  String toString() => '$name: $message';
}

/// The argument rules applied before signature and LTV requests reach native
/// code. [CPDFDocument.writeSignature] and [CPDFDocument.addSignatureLtv]
/// throw [CPDFSignatureRuleViolation.toArgumentError] for the first violation.
///
/// Since 3.3.0.
class CPDFSignatureRules {
  const CPDFSignatureRules._();

  /// Whether [value] is an absolute `http` or `https` URL with a host.
  static bool isTimestampServerUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  /// Checks a write-signature request. Returns every violation, in order.
  static List<CPDFSignatureRuleViolation> checkWriteSignature({
    required String widgetUuid,
    required int widgetPage,
    required String outputPath,
    required CPDFDigitalSignatureConfig config,
  }) {
    final timestampServerUrl = config.timestampServerUrl;
    return <CPDFSignatureRuleViolation>[
      if (widgetUuid.isEmpty)
        CPDFSignatureRuleViolation(
          name: 'widget.uuid',
          value: widgetUuid,
          message: 'A native signature widget UUID is required.',
        ),
      if (widgetPage < 0)
        CPDFSignatureRuleViolation(
          name: 'widget.page',
          value: widgetPage,
          message: 'The page index must not be negative.',
        ),
      if (outputPath.isEmpty)
        CPDFSignatureRuleViolation(
          name: 'outputPath',
          value: outputPath,
          message: 'An output path is required.',
        ),
      ...checkCertificate(
        certificatePath: config.certificatePath,
        password: config.password,
        prefix: 'config.',
      ),
      if (timestampServerUrl != null &&
          !isTimestampServerUrl(timestampServerUrl))
        CPDFSignatureRuleViolation(
          name: 'config.timestampServerUrl',
          value: timestampServerUrl,
          message: 'The timestamp server URL must be an http or https URL.',
        ),
    ];
  }

  /// Checks a signing certificate path and password.
  static List<CPDFSignatureRuleViolation> checkCertificate({
    required String certificatePath,
    required String password,
    String prefix = '',
  }) {
    return <CPDFSignatureRuleViolation>[
      if (certificatePath.isEmpty)
        CPDFSignatureRuleViolation(
          name: '${prefix}certificatePath',
          value: certificatePath,
          message: 'A certificate path is required.',
        ),
      if (password.isEmpty)
        CPDFSignatureRuleViolation(
          name: '${prefix}password',
          value: password,
          message: 'A certificate password is required.',
        ),
    ];
  }

  /// Checks an add-LTV request. Returns every violation, in order.
  ///
  /// A document timestamp ([CPDFSignatureLtvOptions.appendDocumentTimestamp])
  /// requires an `http`/`https` TSA URL and a timestamp output path different
  /// from [outputPath].
  static List<CPDFSignatureRuleViolation> checkLtv({
    required String outputPath,
    required CPDFSignatureLtvOptions options,
  }) {
    final timestampServerUrl = options.timestampServerUrl;
    final timestampOutputPath = options.timestampOutputPath;
    return <CPDFSignatureRuleViolation>[
      if (outputPath.isEmpty)
        CPDFSignatureRuleViolation(
          name: 'outputPath',
          value: outputPath,
          message: 'An output path is required.',
        ),
      if (options.trustedCertificatePath.isEmpty)
        CPDFSignatureRuleViolation(
          name: 'options.trustedCertificatePath',
          value: options.trustedCertificatePath,
          message: 'A trusted certificate path is required.',
        ),
      if (options.appendDocumentTimestamp) ...[
        if (timestampServerUrl == null ||
            !isTimestampServerUrl(timestampServerUrl))
          CPDFSignatureRuleViolation(
            name: 'options.timestampServerUrl',
            value: timestampServerUrl,
            message: 'An http or https timestamp server URL is required.',
          ),
        if (timestampOutputPath == null ||
            timestampOutputPath.isEmpty ||
            timestampOutputPath == outputPath)
          CPDFSignatureRuleViolation(
            name: 'options.timestampOutputPath',
            value: timestampOutputPath,
            message:
                'A timestamp output path different from outputPath is required.',
          ),
      ],
    ];
  }
}
