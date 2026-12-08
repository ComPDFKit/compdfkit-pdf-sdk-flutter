// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'dart:io';

import 'package:compdfkit_flutter/channel/cpdf_channel_contract.dart';
import 'package:compdfkit_flutter/channel/cpdf_method_spec.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:compdfkit_flutter/document/cpdf_background.dart';
import 'package:compdfkit_flutter/document/cpdf_bookmark.dart';
import 'package:compdfkit_flutter/document/cpdf_bates.dart';
import 'package:compdfkit_flutter/document/cpdf_document_permission_info.dart';
import 'package:compdfkit_flutter/document/cpdf_header_footer.dart';
import 'package:compdfkit_flutter/document/cpdf_outline.dart';
import 'package:compdfkit_flutter/document/cpdf_watermark.dart';
import 'package:compdfkit_flutter/edit/cpdf_edit_area.dart';
import 'package:compdfkit_flutter/page/cpdf_page.dart';
import 'package:compdfkit_flutter/page/cpdf_page_coordinate_space.dart';
import 'package:compdfkit_flutter/page/cpdf_text_searcher.dart';
import 'package:compdfkit_flutter/util/extension/cpdf_color_extension.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../annotation/cpdf_annotation.dart';
import '../annotation/cpdf_annotation_reply.dart';
import '../annotation/cpdf_image_annotation.dart';
import '../annotation/cpdf_redact_annotation.dart';
import '../annotation/form/cpdf_signature_widget.dart';
import '../annotation/form/cpdf_widget.dart';
import '../compdfkit.dart';
import '../configuration/attributes/cpdf_editor_text_attr.dart';
import '../edit/cpdf_image_data.dart';
import '../util/cpdf_uuid_util.dart';
import 'cpdf_document_session.dart';
import 'cpdf_info.dart';

/// A class to handle PDF documents without using [CPDFReaderWidget]
///
/// example:
/// ```dart
/// var document = CPDFDocument();
/// document.open('pdf file path', 'password');
///
/// /// get pdf document info.
/// var info = await document.getInfo();
///
/// /// get pdf document file name.
/// var fileName = await document.getFileName();
/// ```
///
/// {@category document}
class CPDFDocument {
  late final MethodChannel _channel;

  bool _isValid = false;
  bool _isClosed = false;
  int _businessRevision = 0;
  bool _businessReady = false;
  bool _nativeSourceReady = false;
  int _pendingSourceOperations = 0;
  Future<void> _sourceOperations = Future<void>.value();
  final Map<CPDFDocumentSession, int> _businessSessions = {};

  /// Source generation used by business adapters; open, close and native reloads expire it.
  /// **Since:** 3.3.0
  int get businessRevision => _businessRevision;

  /// Whether the most recent source operation completed with a ready document.
  /// **Since:** 3.3.0
  bool get isBusinessReady => _businessReady;

  /// Tracks a session so source replacement cannot race its pending SDK calls.
  /// Source changes must be requested outside the registered session operation.
  /// **Since:** 3.3.0
  void registerBusinessSession(CPDFDocumentSession session, int revision) {
    _businessSessions[session] = revision;
  }

  Future<void> _drainBusinessSessions() async {
    await Future.wait(
        _businessSessions.keys.toList().map((session) => session.whenIdle));
    _businessSessions
        .removeWhere((session, revision) => revision < _businessRevision);
  }

  // Native reloads replace annotation/widget identities. Serialize them with
  // open/close and expire shared sessions before waiting for in-flight work.
  Future<T> _replaceBusinessSource<T>(Future<T> Function() action) async {
    final revision = ++_businessRevision;
    _businessReady = false;
    final hasPrevious = _pendingSourceOperations > 0;
    _pendingSourceOperations++;
    final previous = _sourceOperations;
    final finished = Completer<void>();
    _sourceOperations = finished.future;
    try {
      if (hasPrevious) {
        await previous;
      }
      if (_businessSessions.isNotEmpty) {
        await _drainBusinessSessions();
      }
      if (!_nativeSourceReady) {
        throw PlatformException(code: 'DOCUMENT_INVALID');
      }
      _nativeSourceReady = false;
      try {
        final result = await action();
        _nativeSourceReady = result != false;
        return result;
      } on PlatformException catch (error) {
        // A confirmed restore or a preflight rejection leaves a usable source.
        final details = error.details;
        _nativeSourceReady =
            (details is Map && details['document_restored'] == true) ||
                const {
                  'INVALID_OUTPUT_PATH',
                  'INVALID_OPTIMIZE_OPTIONS',
                  'OPTIMIZE_ALREADY_RUNNING',
                  'ENCRYPTED_DOCUMENT_NOT_CONVERTIBLE',
                  'UNSUPPORTED_PDF_STANDARD',
                }.contains(error.code);
        rethrow;
      }
    } finally {
      if (revision == _businessRevision) {
        _businessReady = _nativeSourceReady;
      }
      _pendingSourceOperations--;
      finished.complete();
    }
  }

  bool get isValid => _isValid;

  final Expando<_CPDFReplyIdentity> _replyIdentities =
      Expando<_CPDFReplyIdentity>('CPDFReplyIdentity');

  CPDFTextSearcher? _textSearcher;

  /// Creates a new PDF document without opening an existing file or using
  /// [CPDFReaderWidget].
  ///
  /// The returned document can be modified with APIs such as
  /// [insertBlankPage], [insertPageWithImagePath], and [saveAs].
  ///
  /// Since v2.6.8
  ///
  /// example:
  /// ```dart
  /// final document = await CPDFDocument.createDocument();
  /// await document.insertBlankPage(pageIndex: 0);
  /// await document.saveAs('/path/to/new_document.pdf');
  /// ```
  static Future<CPDFDocument> createDocument() async {
    final id = CpdfUuidUtil.generateShortUniqueId();
    final success = await ComPDFKit.createDocument(id);
    if (!success) {
      throw Exception('Failed to create document');
    }
    return CPDFDocument._(id, isValid: true);
  }

  /// Creates a document channel instance that can open an existing PDF file.
  ///
  /// Use [createDocument] when you want to create a new PDF document from
  /// scratch.
  static Future<CPDFDocument> createInstance() async {
    final id = CpdfUuidUtil.generateShortUniqueId();
    final success = await ComPDFKit.createDocumentInstance(id);
    if (!success) {
      throw Exception('Failed to create document instance');
    }
    return CPDFDocument._(id);
  }

  CPDFDocument._(String id, {bool isValid = false}) {
    _channel = MethodChannel('com.compdfkit.flutter.document_$id');
    _isValid = isValid;
    _businessReady = isValid;
    _nativeSourceReady = isValid;
  }

  CPDFDocument.withController(int viewId)
      : _channel = MethodChannel('com.compdfkit.flutter.document_$viewId'),
        _isValid = true,
        _businessReady = true,
        _nativeSourceReady = true;

  /// Opens a source and expires business sessions bound to the previous source.
  /// Source operations are serialized and wait for registered business work.
  /// A failed open leaves business adapters unavailable until a successful retry;
  /// the legacy [isValid] flag retains its existing native API semantics.
  /// Opening successfully does not itself prove owner authorization. Inspect
  /// [checkOwnerUnlocked] before relying on owner access. On iOS, a non-empty
  /// password also checks owner access for encrypted PDFs already readable with
  /// an empty user password. Read access alone does not imply owner access.
  Future<CPDFDocumentError> open(String filePath,
      {String password = ''}) async {
    final revision = ++_businessRevision;
    _businessReady = false;
    _pendingSourceOperations++;
    final previous = _sourceOperations;
    final finished = Completer<void>();
    _sourceOperations = finished.future;
    try {
      await previous;
      await _drainBusinessSessions();
      _nativeSourceReady = false;
      var error = await _channel.invokeSpec(CPDFDocumentMethods.openDocument, {
        CPDFChannelKeys.openFilePath: filePath,
        CPDFChannelKeys.password: password,
      });
      var type = CPDFDocumentError.values.where((e) => e.name == error).first;
      if (type == CPDFDocumentError.success) {
        _isValid = true;
        _isClosed = false;
      }
      _nativeSourceReady = type == CPDFDocumentError.success;
      if (revision == _businessRevision) {
        _businessReady = _nativeSourceReady;
      }
      return type;
    } on PlatformException {
      return CPDFDocumentError.unknown;
    } finally {
      _pendingSourceOperations--;
      finished.complete();
    }
  }

  /// Gets the file name of the PDF document.
  ///
  /// example:
  /// ```dart
  /// var fileName = await document.getFileName();
  /// ```
  Future<String> getFileName() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.getFileName);
  }

  /// Checks if the PDF document is encrypted.
  ///
  /// example:
  /// ```dart
  /// var isEncrypted = await document.isEncrypted();
  /// ```
  Future<bool> isEncrypted() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.isEncrypted);
  }

  /// Checks if the PDF document is an image document.
  /// This is a time-consuming operation that depends on the document size.
  ///
  /// example:
  /// ```dart
  /// var isImageDoc = await document.isImageDoc();
  /// ```
  Future<bool> isImageDoc() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.isImageDoc);
  }

  /// Gets the current document's permissions. There are three types of permissions:
  /// No restrictions: [CPDFDocumentPermissions.none]
  /// If the document has an open password and an owner password,
  /// using the open password will grant [CPDFDocumentPermissions.user] permissions,
  /// and using the owner password will grant [CPDFDocumentPermissions.owner] permissions.
  ///
  /// example:
  /// ```dart
  /// var permissions = await document.getPermissions();
  /// ```
  Future<CPDFDocumentPermissions> getPermissions() async {
    int permissionId = await _channel.invokeSpec(
      CPDFDocumentMethods.getPermissions,
    );
    return CPDFDocumentPermissions.values[permissionId];
  }

  /// Check if owner permissions are unlocked
  ///
  /// example:
  /// ```dart
  /// var isUnlocked = await document.checkOwnerUnlocked();
  /// ```
  Future<bool> checkOwnerUnlocked() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.checkOwnerUnlocked);
  }

  /// Whether the owner password is correct.
  ///
  /// example:
  /// ```dart
  /// var isCorrect = await document.checkOwnerPassword('password');
  /// ```
  Future<bool> checkOwnerPassword(String password) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.checkOwnerPassword, {
      CPDFChannelKeys.password: password,
    });
  }

  /// Check the document for modifications
  ///
  /// example:
  /// ```dart
  /// bool hasChange = await document.hasChange();
  /// ```
  Future<bool> hasChange() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.hasChange);
  }

  /// Imports annotations from the specified XFDF file into the current PDF document.
  ///
  /// **Parameters:**<br/>
  ///   xfdfFile - Path of the XFDF file to be imported.
  ///
  /// **example:**
  /// ```dart
  /// bool result = await document.importAnnotations(xxx.xfdf);
  /// ```
  ///
  /// **Returns:**
  ///   true if the import is successful; otherwise, false.
  Future<bool> importAnnotations(String xfdfFile) async {
    return await _channel.invokeSpec(
      CPDFDocumentMethods.importAnnotations,
      xfdfFile,
    );
  }

  /// Exports annotations from the current PDF document to an XFDF file.
  ///
  /// **example:**
  /// ```dart
  /// String xfdfPath = await document.exportAnnotations();
  /// ```
  ///
  /// Returns:
  ///   The path of the XFDF file if export is successful; an empty string if the export fails.
  Future<String> exportAnnotations() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.exportAnnotations);
  }

  /// Delete all comments in the current document
  ///
  /// example:
  /// ```dart
  /// bool result = await document.removeAllAnnotations();
  /// ```
  Future<bool> removeAllAnnotations() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.removeAllAnnotations);
  }

  /// Get the total number of pages in the current document
  ///
  /// example:
  /// ```dart
  /// int pageCount = await document.getPageCount();
  /// ```
  Future<int> getPageCount() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.getPageCount);
  }

  /// Save document
  /// - [saveIncremental] Whether to perform an incremental save. Default is true.Only supported on Android Platform.
  /// - [fontSubSet] Whether to embed the font subset when saving the PDF. This will affect how text appears in other PDF software. This is a time-consuming operation.
  ///
  ///
  /// example:
  /// ```dart
  /// bool result = await _controller.save(saveIncremental: true, fontSubSet: true);
  /// ```
  /// Return value: **true** if the save is successful,
  /// **false** if the save fails.
  Future<bool> save({
    bool saveIncremental = true,
    bool fontSubSet = true,
  }) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.save, {
      CPDFChannelKeys.saveIncremental: saveIncremental,
      CPDFChannelKeys.fontSubSet: fontSubSet,
    });
  }

  /// Saves the document to the specified directory.
  ///
  /// Example usage:
  /// ```dart
  /// await controller.document.saveAs('data/your_package_name/files/xxx.pdf')
  /// ```
  /// - [savePath] Specifies the path where the document should be saved.
  /// On Android, both file paths and URIs are supported. For example:
  ///   - File path: `/data/user/0/com.compdfkit.flutter.example/cache/temp/PDF_Document.pdf`
  ///   - URI: `content://media/external/file/1000045118`
  /// - [removeSecurity] Whether to remove the document's password.
  /// - [fontSubSet] Whether to embed the font subset when saving the PDF.
  /// This will affect how text appears in other PDF software. This is a time-consuming operation.
  Future<bool> saveAs(
    String savePath, {
    bool removeSecurity = false,
    bool fontSubSet = true,
  }) async {
    try {
      return await _channel.invokeSpec(CPDFDocumentMethods.saveAs, {
        CPDFChannelKeys.savePath: savePath,
        CPDFChannelKeys.removeSecurity: removeSecurity,
        CPDFChannelKeys.fontSubSet: fontSubSet,
      });
    } on PlatformException catch (e) {
      debugPrint(e.details);
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Writes pending edits to a separate native filesystem PDF without switching
  /// the open source, removing security, subsetting fonts or clearing dirty state.
  /// [savePath] must be an absolute file path different from the open source.
  /// Existing destination files may be overwritten. Content URIs are unsupported.
  /// Returns false when the native SDK rejects the copy; invalid paths throw
  /// [ArgumentError]. Use [save] to persist changes to the current source instead.
  /// **Since:** 3.3.0
  Future<bool> saveCopy(String savePath) async {
    if (savePath.trim().isEmpty ||
        !File(savePath).isAbsolute ||
        Uri.tryParse(savePath)?.hasScheme == true) {
      throw ArgumentError.value(
          savePath, 'savePath', 'Use an absolute file path.');
    }
    try {
      return await _channel.invokeSpec<bool>(CPDFDocumentMethods.saveAs, {
            CPDFChannelKeys.savePath: savePath,
            CPDFChannelKeys.removeSecurity: false,
            CPDFChannelKeys.fontSubSet: false,
            CPDFChannelKeys.preserveSource: true,
          }) ??
          false;
    } on PlatformException {
      return false;
    }
  }

  /// Invokes the system's print service to print the current document.
  ///
  /// example:
  /// ```dart
  /// await document.printDocument();
  /// ```
  Future<void> printDocument() async {
    await _channel.invokeSpec(CPDFDocumentMethods.print);
  }

  /// Remove the user password and owner permission password
  /// set in the document, and perform an incremental save.
  ///
  /// example:
  /// ```dart
  /// bool result = await document.removePassword();
  /// ```
  Future<bool> removePassword() async {
    try {
      return await _channel.invokeSpec(CPDFDocumentMethods.removePassword);
    } on PlatformException catch (e) {
      debugPrint(e.message);
      return false;
    }
  }

  /// This method sets the document password, including the user password for access restrictions
  /// and the owner password for granting permissions.
  ///
  /// - To enable permissions like printing or copying, the owner password must be set; otherwise,
  ///   the settings will not take effect.
  ///
  /// example:
  /// ```dart
  /// bool result = controller.document.setPassword(
  ///   userPassword : '1234',
  ///   ownerPassword : '4321',
  ///   allowsPrinting : false,
  ///   allowsCopying : false,
  ///   encryptAlgo = CPDFDocumentEncryptAlgo.rc4
  /// );
  /// ```
  Future<bool> setPassword({
    String? userPassword,
    String? ownerPassword,
    bool allowsPrinting = true,
    bool allowsCopying = true,
    CPDFDocumentEncryptAlgo encryptAlgo = CPDFDocumentEncryptAlgo.rc4,
  }) async {
    try {
      return await _channel.invokeSpec(CPDFDocumentMethods.setPassword, {
        CPDFChannelKeys.userPassword: userPassword,
        CPDFChannelKeys.ownerPassword: ownerPassword,
        CPDFChannelKeys.allowsPrinting: allowsPrinting,
        CPDFChannelKeys.allowsCopying: allowsCopying,
        CPDFChannelKeys.encryptAlgo: encryptAlgo.name,
      });
    } on PlatformException catch (e) {
      debugPrint(e.message);
      return false;
    }
  }

  /// Get the encryption algorithm of the current document
  ///
  /// example:
  /// ```dart
  /// CPDFDocumentEncryptAlgo encryptAlgo = await controller.document.getEncryptAlgo();
  /// ```
  Future<CPDFDocumentEncryptAlgo> getEncryptAlgo() async {
    String encryptAlgoStr = await _channel.invokeSpec(
      CPDFDocumentMethods.getEncryptAlgorithm,
    );
    return CPDFDocumentEncryptAlgo.values
        .where((e) => e.name == encryptAlgoStr)
        .first;
  }

  /// Gets the current document header and footer configuration.
  ///
  /// Returns `null` when no header or footer is applied.
  ///
  /// Since v3.2.0
  ///
  /// example:
  /// ```dart
  /// final headerFooter = await controller.document.getHeaderFooter();
  /// if (headerFooter != null) {
  ///   debugPrint('Header/footer pages: ${headerFooter.pages}');
  /// }
  /// ```
  Future<CPDFHeaderFooter?> getHeaderFooter() async {
    final result = await _channel.invokeSpec(
      CPDFDocumentMethods.getHeaderFooter,
    );
    if (result is! Map) {
      return null;
    }
    return CPDFHeaderFooter.fromJson(Map<String, dynamic>.from(result));
  }

  /// Replaces the document header and footer configuration.
  ///
  /// The change is kept in the document memory. Call [save] or [saveAs] to
  /// persist it to the file.
  ///
  /// Since v3.2.0
  ///
  /// example:
  /// ```dart
  /// final pageCount = await controller.document.getPageCount();
  /// final success = await controller.document.updateHeaderFooter(
  ///   CPDFHeaderFooter(
  ///     pages: List<int>.generate(pageCount, (index) => index),
  ///     margin: const EdgeInsets.all(36),
  ///     slots: const <CPDFHeaderFooterSlot>[
  ///       CPDFHeaderFooterSlot(
  ///         position: CPDFHeaderFooterPosition.headerLeft,
  ///         text: 'ComPDFKit',
  ///       ),
  ///       CPDFHeaderFooterSlot(
  ///         position: CPDFHeaderFooterPosition.footerCenter,
  ///         text: 'Page <<1>>',
  ///       ),
  ///     ],
  ///   ),
  /// );
  /// ```
  Future<bool> updateHeaderFooter(CPDFHeaderFooter headerFooter) async {
    final validationError = headerFooter.validate();
    if (validationError != null) {
      debugPrint('updateHeaderFooter error: $validationError');
      return false;
    }
    return await _channel.invokeSpec(
      CPDFDocumentMethods.updateHeaderFooter,
      headerFooter.toJson(),
    );
  }

  /// Clears all document header and footer content.
  ///
  /// The change is kept in the document memory. Call [save] or [saveAs] to
  /// persist it to the file.
  ///
  /// Since v3.2.0
  ///
  /// example:
  /// ```dart
  /// final success = await controller.document.clearHeaderFooter();
  /// ```
  Future<bool> clearHeaderFooter() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.clearHeaderFooter);
  }

  /// Reads the PDF standard conformance level declared by the document.
  ///
  /// A plain PDF returns [CPDFPdfStandardType.pdf].
  ///
  /// Since v3.2.0
  ///
  /// example:
  /// ```dart
  /// final type = await controller.document.getPdfStandardType();
  /// debugPrint('current standard: ${type.value}');
  /// ```
  Future<CPDFPdfStandardType> getPdfStandardType() async {
    try {
      final result = await _channel.invokeSpec(
        CPDFDocumentMethods.getPdfStandardType,
      );
      return CPDFPdfStandardType.fromValue(result as String?);
    } on PlatformException catch (e) {
      throw CPDFPdfStandardException(e.code, e.message ?? '');
    }
  }

  /// Converts the document to [type] and writes the result to [outputPath].
  ///
  /// The result is written to [outputPath] as a new file; the source file and
  /// the opened document end up unchanged. Unsaved changes held by the opened
  /// document, such as annotations or pending content edits in an attached
  /// reader, are included in the output.
  ///
  /// On Android the conversion runs on the opened document, which is then
  /// reloaded from its original source. On iOS a copy is converted and the
  /// opened document is never touched.
  ///
  /// * [outputPath] may be a file path or, on Android only, a content Uri from
  ///   [ComPDFKit.createUri]. A file path must be writable, its parent
  ///   directory must already exist, and it must differ from the current
  ///   document path. An existing file at [outputPath] is overwritten.
  /// * An encrypted document must be saved without its password first, via
  ///   [saveAs], otherwise a [CPDFPdfStandardException] with code
  ///   `ENCRYPTED_DOCUMENT_NOT_CONVERTIBLE` is thrown.
  /// * [fontSubset] controls whether font subsets are written into the output
  ///   file. It is the only setting the native entry point accepts: the ICC
  ///   output intent is supplied by the SDK itself, and no PDF/UA language or
  ///   title can be passed in.
  /// * iOS cannot convert to [CPDFPdfStandardType.pdfE2] or
  ///   [CPDFPdfStandardType.pdf] and throws a [CPDFPdfStandardException] with
  ///   code `UNSUPPORTED_PDF_STANDARD`.
  ///
  /// On Android this expires existing business sessions. Reacquire the session
  /// and annotation/widget snapshots after conversion or recovery.
  ///
  /// Since v3.2.0
  ///
  /// example:
  /// ```dart
  /// await controller.document.convertToPdfStandard(
  ///   '/path/to/contract-pdfa2b.pdf',
  ///   CPDFPdfStandardType.pdfA2b,
  /// );
  /// ```
  Future<bool> convertToPdfStandard(
    String outputPath,
    CPDFPdfStandardType type, {
    bool fontSubset = true,
  }) async {
    if (outputPath.trim().isEmpty) {
      throw const CPDFPdfStandardException(
        'INVALID_OUTPUT_PATH',
        'outputPath must not be empty.',
      );
    }
    try {
      Future<bool> convert() async {
        final result = await _channel
            .invokeSpec(CPDFDocumentMethods.convertToPdfStandard, {
          CPDFChannelKeys.outputPath: outputPath.trim(),
          CPDFChannelKeys.type: type.value,
          CPDFChannelKeys.fontSubset: fontSubset,
        });
        return result == true;
      }

      return defaultTargetPlatform == TargetPlatform.android
          ? await _replaceBusinessSource(convert)
          : await convert();
    } on PlatformException catch (e) {
      throw CPDFPdfStandardException(e.code, e.message ?? '');
    }
  }

  /// The listener currently receiving `on_optimize_progress` callbacks.
  void Function(int pageIndex)? _optimizeProgressListener;

  bool _optimizeCallHandlerInstalled = false;
  bool _optimizePending = false;
  bool _optimizeNativeStarted = false;
  bool _optimizeCancelledBeforeStart = false;

  /// Installs the native to Dart call handler the first time it is needed.
  ///
  /// The handler stays installed for the lifetime of the document, which is
  /// harmless because it ignores every method it does not know.
  void _ensureNativeCallHandler() {
    if (_optimizeCallHandlerInstalled) {
      return;
    }
    _optimizeCallHandlerInstalled = true;
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  Future<dynamic> _handleNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'on_optimize_progress':
        final listener = _optimizeProgressListener;
        if (listener == null) {
          break;
        }
        final arguments = call.arguments;
        final pageIndex = arguments is Map
            ? (arguments[CPDFChannelKeys.pageIndex] as num?)?.toInt()
            : null;
        if (pageIndex != null) {
          listener(pageIndex);
        }
        break;
      default:
        break;
    }
    return null;
  }

  /// Reads the optimization options currently held by the native document.
  ///
  /// The returned instance is a copy: mutating it does not change the native
  /// state. Pass the options you want to run with to [optimizeToFile]
  /// instead.
  ///
  /// Since v3.2.0
  ///
  /// example:
  /// ```dart
  /// final options = await document.getOptimizeOptions();
  /// debugPrint('image quality: ${options.imageQuality}');
  /// ```
  Future<CPDFOptimizeOptions> getOptimizeOptions() async {
    try {
      final result = await _channel.invokeSpec(
        CPDFDocumentMethods.getOptimizeOptions,
      );
      if (result is Map) {
        return CPDFOptimizeOptions.fromJson(result);
      }
      return const CPDFOptimizeOptions();
    } on PlatformException catch (e) {
      throw CPDFOptimizeException(e.code, e.message ?? '');
    }
  }

  /// Optimizes the document and writes the result to [outputPath], leaving the
  /// file the document was opened from untouched.
  ///
  /// * [outputPath] must be writable, its parent directory must exist, and it
  ///   must differ from the path of the current document.
  /// * When [options] is null the native side starts the run with the options
  ///   the document currently holds, read atomically with the start, so a
  ///   [cancelOptimize] issued right after this call is never lost and flag
  ///   bits unknown to this Dart layer are kept. A platform whose document
  ///   holds no readable options (iOS) uses the optimize contract defaults,
  ///   which are sent along for that purpose.
  /// * Explicit [options] are validated against the optimize contract before
  ///   the channel is touched. Out of range values throw with code
  ///   `INVALID_OPTIMIZE_OPTIONS`.
  /// * [fontSubset] embeds only the glyphs the document actually uses.
  /// * The native SDK leaves the opened document unusable once the copy is
  ///   written. This method reopens it from its original source before
  ///   returning, so a mounted reader keeps working. Unsaved changes are lost
  ///   in the process: call [save] first if they must be kept. If the reopen
  ///   fails the call throws with code `OPTIMIZE_RESTORE_FAILED`; the output
  ///   file is still valid, but the in memory document must be closed and
  ///   reopened rather than saved.
  /// * Call [cancelOptimize] to stop a run early. A cancelled run resolves
  ///   normally with [CPDFOptimizeResult.cancelled] set to `true`.
  /// * Only one optimization run per document may be in flight. A second call
  ///   throws with code `OPTIMIZE_ALREADY_RUNNING`.
  /// * The default flag set is lossy: it removes every bookmark and every
  ///   JavaScript action. See [CPDFOptimizeFlag.defaults].
  ///
  /// Since v3.2.0
  ///
  /// Platform differences:
  /// * iOS ignores [fontSubset]; the native SDK always writes without font
  ///   subsetting.
  /// * iOS allows one optimization run at a time across all documents, Android
  ///   one run per document. A second run fails with
  ///   `OPTIMIZE_ALREADY_RUNNING`.
  ///
  /// example:
  /// ```dart
  /// final result = await document.optimizeToFile(
  ///   '/path/to/optimized.pdf',
  ///   onProgress: (pageIndex) => debugPrint('page $pageIndex'),
  /// );
  /// ```
  Future<CPDFOptimizeResult> optimizeToFile(
    String outputPath, {
    CPDFOptimizeOptions? options,
    bool fontSubset = false,
    void Function(int pageIndex)? onProgress,
  }) async {
    // The trimmed value is both validated and forwarded, so the path the native
    // side resolves is exactly the one that passed this check.
    final trimmedOutputPath = outputPath.trim();
    if (trimmedOutputPath.isEmpty) {
      throw const CPDFOptimizeException(
        'INVALID_OUTPUT_PATH',
        'outputPath must not be empty.',
      );
    }
    // Explicit options are validated before anything is installed or sent.
    final explicitError = options?.validate();
    if (explicitError != null) {
      throw CPDFOptimizeException('INVALID_OPTIMIZE_OPTIONS', explicitError);
    }
    if (_optimizePending) {
      throw const CPDFOptimizeException(
        'OPTIMIZE_ALREADY_RUNNING',
        'Another optimize run is already pending on this document.',
      );
    }
    _optimizePending = true;
    _optimizeCancelledBeforeStart = false;
    try {
      return await _replaceBusinessSource(() async {
        if (_optimizeCancelledBeforeStart) {
          return const CPDFOptimizeResult(
            ok: false,
            cancelled: true,
            pagesProcessed: 0,
            stepsUs: 0,
            saveUs: 0,
          );
        }
        if (onProgress != null) {
          _ensureNativeCallHandler();
          _optimizeProgressListener = onProgress;
        }
        _optimizeNativeStarted = true;
        final result = await _channel
            .invokeSpec(CPDFDocumentMethods.optimizeDocumentToFile, {
          CPDFChannelKeys.outputPath: trimmedOutputPath,
          CPDFChannelKeys.fontSubset: fontSubset,
          if (options != null) CPDFChannelKeys.options: options.toJson(),
          if (options == null)
            CPDFChannelKeys.defaultOptions:
                const CPDFOptimizeOptions().toJson(),
        });
        if (result is Map) {
          return CPDFOptimizeResult.fromJson(result);
        }
        throw PlatformException(
          code: 'OPTIMIZE_FAILED',
          message: 'The native side returned no optimize result.',
        );
      });
    } on PlatformException catch (e) {
      throw CPDFOptimizeException(e.code, e.message ?? '');
    } finally {
      _optimizeProgressListener = null;
      _optimizeNativeStarted = false;
      _optimizePending = false;
    }
  }

  /// Requests cancellation of the optimization run currently in flight.
  ///
  /// Cancellation is cooperative: the native run stops at the next page
  /// boundary and the pending [optimizeToFile] future resolves
  /// with [CPDFOptimizeResult.cancelled] set to `true`. Calling it while no
  /// run is in flight does nothing.
  ///
  /// Since v3.2.0
  ///
  /// example:
  /// ```dart
  /// await document.cancelOptimize();
  /// ```
  Future<void> cancelOptimize() async {
    if (_optimizePending && !_optimizeNativeStarted) {
      _optimizeCancelledBeforeStart = true;
      return;
    }
    try {
      await _channel.invokeSpec(CPDFDocumentMethods.cancelOptimize);
    } on PlatformException catch (e) {
      throw CPDFOptimizeException(e.code, e.message ?? '');
    }
  }

  /// Gets the current Bates numbering configuration.
  ///
  /// Returns `null` when no Bates numbering is applied.
  ///
  /// example:
  /// ```dart
  /// final bates = await controller.document.getBates();
  /// if (bates != null) {
  ///   debugPrint('Bates pages: ${bates.pages}');
  /// }
  /// ```
  Future<CPDFBates?> getBates() async {
    final result = await _channel.invokeSpec(CPDFDocumentMethods.getBates);
    if (result is! Map) return null;
    return CPDFBates.fromJson(Map<String, dynamic>.from(result));
  }

  /// Replaces the document Bates numbering configuration.
  ///
  /// example:
  /// ```dart
  /// final pageCount = await controller.document.getPageCount();
  /// final success = await controller.document.updateBates(
  ///   CPDFBates(
  ///     pages: List<int>.generate(pageCount, (index) => index),
  ///     margin: const EdgeInsets.fromLTRB(36, 24, 36, 24),
  ///     pageOffset: 0,
  ///     slots: const <CPDFHeaderFooterSlot>[
  ///       CPDFHeaderFooterSlot(
  ///         position: CPDFHeaderFooterPosition.footerRight,
  ///         text: 'CASE-<<#5#1#>>',
  ///         fontSize: 12,
  ///       ),
  ///     ],
  ///   ),
  /// );
  /// ```
  Future<bool> updateBates(CPDFBates bates) async {
    final validationError = bates.validate();
    if (validationError != null) {
      debugPrint('updateBates error: $validationError');
      return false;
    }
    return await _channel.invokeSpec(
      CPDFDocumentMethods.updateBates,
      bates.toJson(),
    );
  }

  /// Clears all Bates numbering from the document.
  ///
  /// example:
  /// ```dart
  /// final success = await controller.document.clearBates();
  /// ```
  Future<bool> clearBates() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.clearBates);
  }

  /// Gets the current document background configuration.
  ///
  /// Returns `null` when the document has no background. Native SDKs do not
  /// expose the source image of an existing image background, so
  /// [CPDFBackground.imagePath] is `null` for values returned by this method.
  ///
  /// Since v3.2.0
  ///
  /// example:
  /// ```dart
  /// final background = await controller.document.getBackground();
  /// if (background != null) {
  ///   debugPrint('Background type: ${background.type}');
  ///   debugPrint('Background pages: ${background.pages}');
  /// }
  /// ```
  Future<CPDFBackground?> getBackground() async {
    // TODO: Android and iOS currently return empty pages.
    final result = await _channel.invokeSpec(CPDFDocumentMethods.getBackground);
    if (result is! Map) {
      return null;
    }
    return CPDFBackground.fromJson(Map<String, dynamic>.from(result));
  }

  /// Replaces the document background configuration.
  ///
  /// An image background requires a local [CPDFBackground.imagePath] because
  /// native SDKs cannot read the source image back from an existing document.
  /// Call [save] or [saveAs] to persist the change.
  ///
  /// Since v3.2.0
  ///
  /// example:
  /// ```dart
  /// final pageCount = await controller.document.getPageCount();
  /// final success = await controller.document.updateBackground(
  ///   CPDFBackground.color(
  ///     pages: List<int>.generate(pageCount, (index) => index),
  ///     color: Colors.amber,
  ///     opacity: 0.35,
  ///   ),
  /// );
  /// ```
  Future<bool> updateBackground(CPDFBackground background) async {
    final validationError = background.validateForUpdate();
    if (validationError != null) {
      debugPrint('updateBackground error: $validationError');
      return false;
    }
    return await _channel.invokeSpec(
      CPDFDocumentMethods.updateBackground,
      background.toJson(),
    );
  }

  /// Clears the document background.
  ///
  /// Call [save] or [saveAs] to persist the change.
  ///
  /// Since v3.2.0
  ///
  /// example:
  /// ```dart
  /// final success = await controller.document.clearBackground();
  /// ```
  Future<bool> clearBackground() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.clearBackground);
  }

  /// Create document watermarks, including text watermarks and image watermarks
  ///
  /// - Add Text Watermark Example:
  /// ```dart
  /// await controller.document.createWatermark(CPDFWatermark.text(
  ///             textContent: 'Flutter',
  ///             scale: 1.0,
  ///             fontSize: 50,
  ///             textColor: Colors.deepOrange,
  ///             pages: [0, 1, 2, 3,8,9]));
  /// ```
  ///
  /// - Add Image Watermark Example:
  /// ```dart
  /// File imageFile = await extractAsset(context, 'images/logo.png');
  /// await controller.document.createWatermark(CPDFWatermark.image(
  ///           imagePath: imageFile.path,
  ///           pages: [0, 1, 2, 3],
  ///           horizontalSpacing: 50,
  ///           verticalSpacing: 50,
  ///           horizontalAlignment: CPDFWatermarkHorizontalAlignment.center,
  ///           verticalAlignment: CPDFWatermarkVerticalAlignment.center,
  ///         ));
  /// ```
  Future<bool> createWatermark(CPDFWatermark watermark) async {
    final validationError = watermark.validateForCreate();
    if (validationError != null) {
      debugPrint('createWatermark error: $validationError');
      return false;
    }
    return await _channel.invokeSpec(
      CPDFDocumentMethods.createWatermark,
      watermark.toJson(),
    );
  }

  /// Gets the number of watermarks in the current document.
  ///
  /// **Returns:** The watermark count.
  ///
  /// Since v2.6.8
  ///
  /// example:
  /// ```dart
  /// final int count = await controller.document.getWatermarkCount();
  /// print('Watermark count: $count');
  /// ```
  Future<int> getWatermarkCount() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.getWatermarkCount) ??
        0;
  }

  /// Gets the watermark at [index].
  ///
  /// **Parameters:**<br/>
  ///   [index] - The watermark index.<br/>
  ///   [exportImage] - Whether to export image watermark bitmap to a cache file.
  ///
  /// **Returns:** The watermark, or **null** if [index] is out of range.
  ///
  /// Since v2.6.8
  ///
  /// example:
  /// ```dart
  /// final CPDFWatermark? watermark =
  ///     await controller.document.getWatermark(0, exportImage: true);
  ///
  /// if (watermark != null) {
  ///   print('Watermark type: ${watermark.type.name}');
  ///   print('Watermark pages: ${watermark.pages}');
  ///   print('Exported image path: ${watermark.imagePath}');
  /// }
  /// ```
  Future<CPDFWatermark?> getWatermark(
    int index, {
    bool exportImage = false,
  }) async {
    final result = await _channel.invokeSpec(CPDFDocumentMethods.getWatermark, {
      CPDFChannelKeys.index: index,
      CPDFChannelKeys.exportImage: exportImage,
    });
    _debugPrintWatermarkData('getWatermark result', result);
    if (result is! Map) {
      return null;
    }
    return CPDFWatermark.fromJson(Map<String, dynamic>.from(result));
  }

  /// Gets all watermarks in the current document.
  ///
  /// **Parameters:**<br/>
  ///   [exportImages] - Whether to export image watermark bitmaps to cache files.
  ///
  /// **Returns:** A list of watermarks.
  ///
  /// Since v2.6.8
  ///
  /// example:
  /// ```dart
  /// final List<CPDFWatermark> watermarks =
  ///     await controller.document.getWatermarks(exportImages: true);
  ///
  /// for (final CPDFWatermark watermark in watermarks) {
  ///   print('#${watermark.index}: ${watermark.type.name}');
  /// }
  /// ```
  Future<List<CPDFWatermark>> getWatermarks({bool exportImages = false}) async {
    final result = await _channel.invokeSpec(
      CPDFDocumentMethods.getWatermarks,
      {CPDFChannelKeys.exportImages: exportImages},
    );
    _debugPrintWatermarkData('getWatermarks result', result);
    if (result is! List) {
      return <CPDFWatermark>[];
    }
    return result.whereType<Map>().map((item) {
      return CPDFWatermark.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  /// Updates the watermark at [index].
  ///
  /// This method does not save the document. Call [save] or [saveAs] explicitly
  /// after updating watermarks.
  ///
  /// **Parameters:**<br/>
  ///   [index] - The watermark index.<br/>
  ///   [watermark] - The new watermark properties.
  ///
  /// **Returns:** **true** if the watermark is updated, **false** otherwise.
  ///
  /// Since v2.6.8
  ///
  /// example:
  /// ```dart
  /// final CPDFWatermark? watermark = await controller.document.getWatermark(0);
  ///
  /// if (watermark != null) {
  ///   final bool success = await controller.document.updateWatermark(
  ///     watermark.index,
  ///     watermark.copyWith(
  ///       textContent: 'Updated ComPDFKit',
  ///       textColor: Colors.blue,
  ///       opacity: 0.75,
  ///     ),
  ///   );
  ///   print('Update watermark result: $success');
  /// }
  /// ```
  Future<bool> updateWatermark(int index, CPDFWatermark watermark) async {
    final validationError = watermark.validateForUpdate();
    if (validationError != null) {
      debugPrint('updateWatermark error: $validationError');
      return false;
    }
    return await _channel.invokeSpec(CPDFDocumentMethods.updateWatermark, {
      ...watermark.toJson(),
      CPDFChannelKeys.index: index,
    });
  }

  /// Removes the watermark at [index].
  ///
  /// This method does not save the document. Call [save] or [saveAs] explicitly
  /// after removing watermarks.
  ///
  /// **Parameters:**<br/>
  ///   [index] - The watermark index.
  ///
  /// **Returns:** **true** if the watermark is removed, **false** otherwise.
  ///
  /// Since v2.6.8
  ///
  /// example:
  /// ```dart
  /// final bool success = await controller.document.removeWatermark(0);
  /// print('Remove watermark result: $success');
  /// ```
  Future<bool> removeWatermark(int index) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.removeWatermark, {
      CPDFChannelKeys.index: index,
    });
  }

  /// remove all watermark
  ///
  /// example:
  /// ```dart
  /// await controller.document.removeAllWatermarks();
  /// ```
  Future<void> removeAllWatermarks() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.removeAllWatermarks);
  }

  void _debugPrintWatermarkData(String label, Object? data) {
    final formattedData = const JsonEncoder.withIndent('  ').convert(data);
    debugPrint('$label:\n$formattedData');
  }

  /// Closes the native document after registered business work has settled.
  /// Invalidates business sessions immediately, including late async results.
  Future<void> close() async {
    if (_isClosed && _pendingSourceOperations == 0) {
      return;
    }
    _businessRevision++;
    _businessReady = false;
    _pendingSourceOperations++;
    final previous = _sourceOperations;
    final finished = Completer<void>();
    _sourceOperations = finished.future;
    try {
      await previous;
      await _drainBusinessSessions();
      if (!_isClosed) {
        await _channel.invokeSpec(CPDFDocumentMethods.close);
      }
    } finally {
      _isValid = false;
      _isClosed = true;
      _nativeSourceReady = false;
      _pendingSourceOperations--;
      finished.complete();
      _optimizeProgressListener = null;
      if (_optimizeCallHandlerInstalled) {
        _channel.setMethodCallHandler(null);
        _optimizeCallHandlerInstalled = false;
      }
    }
  }

  /// Imports the form data from the specified XFDF file into the current PDF document.<br>
  /// [xfdfFile] The path or URI of the XFDF file to import.
  ///
  /// example:
  /// ```dart
  /// bool importResult = await controller.document.importWidgets('data/your_package_name/files/xxx.xfdf');
  /// // or use Uri on the Android Platform.
  /// const xfdfFile = 'content://media/external/file/1000045118';
  /// const importResult = await controller.document.importWidgets(xfdfFile);
  /// ```
  ///
  Future<bool> importWidgets(String xfdfFile) async {
    return await _channel.invokeSpec(
      CPDFDocumentMethods.importWidgets,
      xfdfFile,
    );
  }

  /// exports the form data from the current PDF document to an XFDF file.
  ///
  /// example:
  /// ```dart
  /// const exportPath = await controller.document.exportWidgets();
  /// ```
  Future<String> exportWidgets() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.exportWidgets);
  }

  /// Flatten all pages of the current document.
  ///
  /// [savePath] is the path to save the flattened document. On Android, you can pass a Uri.
  ///
  /// [fontSubset] determines whether to include the font subset when saving.
  ///
  /// Example:
  /// ```dart
  /// final savePath = 'file:///storage/emulated/0/Download/flatten.pdf';
  /// // or use a Uri on Android:
  /// final savePath = await ComPDFKit.createUri('flatten_test.pdf', 'compdfkit', 'application/pdf');
  /// final fontSubset = true;
  /// final result = await controller.document.flattenAllPages(savePath, fontSubset);
  /// ```
  ///
  /// Returns `true` if the flattened document is saved successfully, otherwise `false`.
  Future<bool> flattenAllPages(String savePath, bool fontSubset) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.flattenAllPages, {
      CPDFChannelKeys.savePath: savePath,
      CPDFChannelKeys.fontSubset: fontSubset,
    });
  }

  /// Imports another PDF document and inserts it at a specified position in the current document.
  ///
  /// This method imports an external PDF document into the current document,
  /// allowing you to choose which pages to import and where to insert the document.
  ///
  /// Example:
  /// ```dart
  /// final filePath = '/data/user/0/com.compdfkit.flutter.example/cache/temp/PDF_Document.pdf';
  /// final pages = [0]; // The pages to import from the document
  /// final insertPosition = 0; // Insert at the beginning of the document
  /// final password = ''; // Password if the document is encrypted
  /// final result = await controller.document.importDocument(
  ///   filePath: filePath,
  ///   pages: pages,
  ///   insertPosition: insertPosition,
  ///   password: password,
  /// );
  /// ```
  ///
  /// [filePath] The path of the PDF document to import. Must be a valid, accessible path on the device.
  ///
  /// [pages] The pages to import from the document. If empty or not provided, the entire document will be imported.
  ///
  /// [insertPosition] The position at which to insert the imported document in the current document.
  /// If not specified, it defaults to -1 (append to the end).
  ///
  /// [password] The password for the document if it is encrypted. Use an empty string if not encrypted.
  ///
  /// Returns `true` if the document was successfully imported, `false` otherwise.
  ///
  /// Throws an error if the native method call fails.
  Future<bool> importDocument({
    required String filePath,
    List<int> pages = const [],
    int insertPosition = -1,
    String? password,
  }) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.importDocument, {
      CPDFChannelKeys.filePath: filePath,
      CPDFChannelKeys.pages: pages,
      CPDFChannelKeys.insertPosition: insertPosition,
      CPDFChannelKeys.password: password,
    });
  }

  /// Inserts a blank page at the specified index in the document.
  ///
  /// This method allows adding a blank page of a specified size at a specific index within the PDF document.
  /// It is useful for document editing scenarios where page insertion is needed.
  ///
  /// Parameters:
  /// - pageIndex: The index position where the blank page will be inserted. Must be a valid index within the document.
  /// - pageSize: The size of the blank page to insert. Defaults to A4 size if not specified.
  ///   Custom page sizes can be used by creating an instance of CPDFPageSize with custom dimensions.
  ///
  /// Returns:
  /// - A boolean value indicating the success or failure of the blank page insertion.
  ///   True if the insertion was successful, false otherwise.
  ///
  /// example:
  /// ```dart
  /// CPDFPageSize pageSize = CPDFPageSize.a4;
  /// // custom page size
  /// // CPDFPageSize.custom(500, 800);
  /// bool insertResult = await controller.document.insertBlankPage(pageIndex: 0, pageSize = pageSize);
  /// ```
  Future<bool> insertBlankPage({
    required int pageIndex,
    CPDFPageSize pageSize = CPDFPageSize.a4,
  }) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.insertBlankPage, {
      CPDFChannelKeys.pageIndex: pageIndex,
      CPDFChannelKeys.pageWidth: pageSize.width,
      CPDFChannelKeys.pageHeight: pageSize.height,
    });
  }

  /// Inserts a new PDF page at the specified index using an image from a file path.
  ///
  /// The image located at [imagePath] will be used to create a new page,
  /// which will be inserted at [pageIndex] in the current PDF document.
  ///
  /// [pageSize] specifies the size of the new page. Defaults to A4 size.
  ///
  /// example:
  /// ```dart
  /// bool result = await controller.document.insertPageWithImagePath(
  ///   pageIndex: 0,
  ///   imagePath: '/path/to/image.png',
  ///   pageSize: CPDFPageSize.a4,
  ///  );
  /// ```
  /// Returns `true` if the page is successfully inserted, otherwise `false`.
  /// Throws a [PlatformException] if the native platform reports an error.
  Future<bool> insertPageWithImagePath({
    required int pageIndex,
    required String imagePath,
    CPDFPageSize pageSize = CPDFPageSize.a4,
  }) async {
    return await _channel
        .invokeSpec(CPDFDocumentMethods.insertPageWithImagePath, {
      CPDFChannelKeys.pageIndex: pageIndex,
      CPDFChannelKeys.imagePath: imagePath,
      CPDFChannelKeys.pageWidth: pageSize.width,
      CPDFChannelKeys.pageHeight: pageSize.height,
    });
  }

  /// Copies a page in the current document and inserts the copy at the
  /// specified index.
  ///
  /// **Parameters:**<br/>
  ///   [pageIndex] - The zero-based index of the page to copy.<br/>
  ///   [insertIndex] - The zero-based index where the copied page will be
  ///   inserted. Use `-1` to append the copied page to the end of the document.
  ///
  /// **Returns:** `true` if the page is copied and inserted successfully,
  /// otherwise `false`.
  ///
  /// Since v2.6.8
  ///
  /// example:
  /// ```dart
  /// final result = await document.copyPage(pageIndex: 0, insertIndex: -1);
  /// ```
  Future<bool> copyPage({
    required int pageIndex,
    required int insertIndex,
  }) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.copyPage, {
      CPDFChannelKeys.pageIndex: pageIndex,
      CPDFChannelKeys.insertIndex: insertIndex,
    });
  }

  /// Splits the specified pages from the current document and saves them as a new document.
  ///
  /// This function extracts the given pages from the current PDF document and saves them as a
  /// new document at the provided save path.
  ///
  /// Parameters:
  /// - [savePath] The path where the new document will be saved.
  /// - [pages] The list of page indices to be extracted from the current document.
  ///
  /// example:
  /// ```dart
  /// var savePath = '/data/user/0/com.compdfkit.flutter.example/cache/temp/PDF_Document.pdf';
  /// // on Android, you can use ComPDFKit.createUri() to create a Uri
  /// var savePath = ComPDFKit.createUri('split_document.pdf');
  /// bool splitResult = await controller.document.splitDocumentPages(savePath, [0, 1, 2]);
  /// ```
  Future<bool> splitDocumentPages(String savePath, List<int> pages) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.splitDocumentPages, {
      CPDFChannelKeys.savePath: savePath,
      CPDFChannelKeys.pages: pages,
    });
  }

  /// Extracts images from the current PDF document into a directory.
  ///
  /// **Parameters:**<br/>
  ///   [directoryPath] - The directory where extracted images will be saved.
  ///   [pages] - Optional zero-based page indexes. If omitted or empty, images
  ///   from all pages will be extracted.
  ///
  /// **Returns:** An extraction result containing success state, image count,
  /// output directory, and image paths found in that directory after
  /// extraction.
  ///
  /// example:
  /// ```dart
  /// final tempDir = await ComPDFKit.getTemporaryDirectory();
  /// final outputDir = Directory('${tempDir.path}/extracted_images');
  /// if (!await outputDir.exists()) {
  ///   await outputDir.create(recursive: true);
  /// }
  ///
  /// final result = await document.extractImages(
  ///   directoryPath: outputDir.path,
  ///   pages: [0, 1],
  /// );
  ///
  /// if (result.success) {
  ///   debugPrint('Extracted image count: ${result.count}');
  ///   for (final imagePath in result.imagePaths) {
  ///     debugPrint('Extracted image: $imagePath');
  ///   }
  /// }
  /// ```
  ///
  /// The generated image format is determined by the PDF embedded image data
  /// and the native SDK. Extracted files may be JPEG, PNG, or another supported
  /// image format.
  ///
  /// Since v2.6.8
  Future<CPDFExtractImageResult> extractImages({
    required String directoryPath,
    List<int>? pages,
  }) async {
    final result =
        await _channel.invokeSpec(CPDFDocumentMethods.extractImages, {
      CPDFChannelKeys.directoryPath: directoryPath,
      if (pages != null) CPDFChannelKeys.pages: pages,
    });
    if (result is Map) {
      return CPDFExtractImageResult.fromJson(Map<String, dynamic>.from(result));
    }
    throw Exception(
      'extractImages failed: unexpected result type ${result.runtimeType}',
    );
  }

  /// Get the path of the current document.
  ///
  /// example:
  /// ```dart
  /// var path = await controller.document.getDocumentPath();
  /// ```
  Future<String> getDocumentPath() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.getDocumentPath);
  }

  /// Get the page object at the specified index.
  /// [pageIndex] The index of the page to retrieve.
  ///
  /// example
  /// ```dart
  /// CPDFPage page = controller.document.pageAtIndex(0);
  /// ```
  CPDFPage pageAtIndex(int pageIndex) {
    return CPDFPage(_channel, pageIndex);
  }

  /// Removes an annotation from the current page.
  ///
  /// example:
  /// ```dart
  /// bool result = document.removeAnnotation(annotation);
  /// ```
  Future<bool> removeAnnotation(CPDFAnnotation annotation) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.removeAnnotation, {
      CPDFChannelKeys.pageIndex: annotation.page,
      CPDFChannelKeys.uuid: annotation.uuid,
    });
  }

  /// Adds a plain reply to an annotation.
  ///
  /// **Parameters:**<br/>
  ///   [annotation] - The parent annotation to reply to.
  ///   [content] - The reply content.
  ///   [title] - The reply author or title.
  ///
  /// **Returns:** The created reply annotation, or null if creation fails.
  ///
  /// Example:
  /// ```dart
  /// final annotations = await document.pageAtIndex(0).getAnnotations();
  /// if (annotations.isNotEmpty) {
  ///   final reply = await document.addAnnotationReply(
  ///     annotations.first,
  ///     content: 'Please review this highlight.',
  ///     title: 'ComPDFKit',
  ///   );
  ///   debugPrint('Reply id: ${reply?.uuid}');
  /// }
  /// ```
  ///
  /// Since v2.6.8
  Future<CPDFReplyAnnotation?> addAnnotationReply(
    CPDFAnnotation annotation, {
    required String content,
    String title = '',
  }) async {
    final result =
        await _channel.invokeSpec(CPDFDocumentMethods.addAnnotationReply, {
      CPDFChannelKeys.pageIndex: annotation.page,
      CPDFChannelKeys.uuid: annotation.uuid,
      CPDFChannelKeys.content: content,
      CPDFChannelKeys.title: title,
    });
    if (result is Map) {
      return _replyFromJson(Map<String, dynamic>.from(result));
    }
    return null;
  }

  /// Gets all replies attached to an annotation.
  ///
  /// Returned reply objects include their [CPDFReplyAnnotation.content],
  /// [CPDFReplyAnnotation.markState], and [CPDFReplyAnnotation.reviewState].
  /// Native mark/review state replies are kept as implementation details and
  /// are not exposed through a separate reply type.
  ///
  /// Example:
  /// ```dart
  /// final annotations = await document.pageAtIndex(0).getAnnotations();
  /// if (annotations.isNotEmpty) {
  ///   final replies = await document.getAnnotationReplies(annotations.first);
  ///   debugPrint('Reply count: ${replies.length}');
  ///   if (replies.isNotEmpty) {
  ///     debugPrint('First reply content: ${replies.first.content}');
  ///     debugPrint('First reply mark state: ${replies.first.markState.name}');
  ///   }
  /// }
  /// ```
  ///
  /// Since v2.6.8
  Future<List<CPDFReplyAnnotation>> getAnnotationReplies(
    CPDFAnnotation annotation,
  ) async {
    final result =
        await _channel.invokeSpec(CPDFDocumentMethods.getAnnotationReplies, {
      CPDFChannelKeys.pageIndex: annotation.page,
      CPDFChannelKeys.uuid: annotation.uuid,
    });
    if (result is List) {
      return result
          .whereType<Map>()
          .map((item) => _replyFromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return [];
  }

  /// Updates a plain annotation reply.
  ///
  /// **Parameters:**<br/>
  ///   [reply] - The reply annotation to update.
  ///   [content] - The updated reply content.
  ///   [title] - Optional updated reply author or title.
  ///
  /// Example:
  /// ```dart
  /// final replies = await document.getAnnotationReplies(annotation);
  /// if (replies.isNotEmpty) {
  ///   await document.updateAnnotationReply(
  ///     replies.first,
  ///     content: 'Updated reply content.',
  ///   );
  /// }
  /// ```
  ///
  /// Since v2.6.8
  Future<bool> updateAnnotationReply(
    CPDFReplyAnnotation reply, {
    required String content,
    String? title,
  }) async {
    return await _channel
        .invokeSpec(CPDFDocumentMethods.updateAnnotationReply, {
      ..._annotationIdentityArgs(reply),
      CPDFChannelKeys.content: content,
      CPDFChannelKeys.title: title,
    });
  }

  /// Removes a plain annotation reply.
  ///
  /// Example:
  /// ```dart
  /// final replies = await document.getAnnotationReplies(annotation);
  /// if (replies.isNotEmpty) {
  ///   await document.removeAnnotationReply(replies.first);
  /// }
  /// ```
  ///
  /// Since v2.6.8
  Future<bool> removeAnnotationReply(CPDFReplyAnnotation reply) async {
    return await _channel.invokeSpec(
      CPDFDocumentMethods.removeAnnotationReply,
      {..._annotationIdentityArgs(reply)},
    );
  }

  /// Removes all plain replies attached to an annotation.
  ///
  /// Mark and review state replies are preserved.
  ///
  /// Example:
  /// ```dart
  /// final annotations = await document.pageAtIndex(0).getAnnotations();
  /// if (annotations.isNotEmpty) {
  ///   await document.removeAllAnnotationReplies(annotations.first);
  /// }
  /// ```
  ///
  /// Since v2.6.8
  Future<bool> removeAllAnnotationReplies(CPDFAnnotation annotation) async {
    return await _channel
        .invokeSpec(CPDFDocumentMethods.removeAllAnnotationReplies, {
      CPDFChannelKeys.pageIndex: annotation.page,
      CPDFChannelKeys.uuid: annotation.uuid,
    });
  }

  /// Sets the mark state of an annotation or annotation reply.
  ///
  /// Example:
  /// ```dart
  /// final annotation = (await document.pageAtIndex(0).getAnnotations()).first;
  /// await document.setAnnotationMarkState(
  ///   annotation,
  ///   CPDFAnnotationMarkState.marked,
  /// );
  ///
  /// final replies = await document.getAnnotationReplies(annotation);
  /// if (replies.isNotEmpty) {
  ///   await document.setAnnotationMarkState(
  ///     replies.first,
  ///     CPDFAnnotationMarkState.unmarked,
  ///   );
  /// }
  /// ```
  ///
  /// Since v2.6.8
  Future<bool> setAnnotationMarkState(
    CPDFAnnotation annotation,
    CPDFAnnotationMarkState state,
  ) async {
    return await _channel
        .invokeSpec(CPDFDocumentMethods.setAnnotationMarkState, {
      ..._annotationIdentityArgs(annotation),
      CPDFChannelKeys.markState: state.name,
    });
  }

  /// Gets the mark state of an annotation or annotation reply.
  ///
  /// Example:
  /// ```dart
  /// final annotation = (await document.pageAtIndex(0).getAnnotations()).first;
  /// final state = await document.getAnnotationMarkState(annotation);
  /// debugPrint('Mark state: $state');
  ///
  /// final replies = await document.getAnnotationReplies(annotation);
  /// if (replies.isNotEmpty) {
  ///   final replyState = await document.getAnnotationMarkState(replies.first);
  ///   debugPrint('Reply mark state: $replyState');
  /// }
  /// ```
  ///
  /// Since v2.6.8
  Future<CPDFAnnotationMarkState> getAnnotationMarkState(
    CPDFAnnotation annotation,
  ) async {
    final result = await _channel.invokeSpec(
      CPDFDocumentMethods.getAnnotationMarkState,
      {..._annotationIdentityArgs(annotation)},
    );
    return CPDFAnnotationMarkState.fromString(result as String?);
  }

  /// Sets the review state of an annotation or annotation reply.
  ///
  /// Example:
  /// ```dart
  /// final annotation = (await document.pageAtIndex(0).getAnnotations()).first;
  /// await document.setAnnotationReviewState(
  ///   annotation,
  ///   CPDFAnnotationReviewState.accepted,
  /// );
  ///
  /// final replies = await document.getAnnotationReplies(annotation);
  /// if (replies.isNotEmpty) {
  ///   await document.setAnnotationReviewState(
  ///     replies.first,
  ///     CPDFAnnotationReviewState.completed,
  ///   );
  /// }
  /// ```
  ///
  /// Since v2.6.8
  Future<bool> setAnnotationReviewState(
    CPDFAnnotation annotation,
    CPDFAnnotationReviewState state,
  ) async {
    return await _channel
        .invokeSpec(CPDFDocumentMethods.setAnnotationReviewState, {
      ..._annotationIdentityArgs(annotation),
      CPDFChannelKeys.reviewState: state.name,
    });
  }

  /// Gets the review state of an annotation or annotation reply.
  ///
  /// Example:
  /// ```dart
  /// final annotation = (await document.pageAtIndex(0).getAnnotations()).first;
  /// final state = await document.getAnnotationReviewState(annotation);
  /// debugPrint('Review state: $state');
  ///
  /// final replies = await document.getAnnotationReplies(annotation);
  /// if (replies.isNotEmpty) {
  ///   final replyState = await document.getAnnotationReviewState(replies.first);
  ///   debugPrint('Reply review state: $replyState');
  /// }
  /// ```
  ///
  /// Since v2.6.8
  Future<CPDFAnnotationReviewState> getAnnotationReviewState(
    CPDFAnnotation annotation,
  ) async {
    final result = await _channel.invokeSpec(
      CPDFDocumentMethods.getAnnotationReviewState,
      {..._annotationIdentityArgs(annotation)},
    );
    return CPDFAnnotationReviewState.fromString(result as String?);
  }

  Map<String, dynamic> _annotationIdentityArgs(CPDFAnnotation annotation) {
    final args = <String, dynamic>{
      CPDFChannelKeys.pageIndex: annotation.page,
      CPDFChannelKeys.uuid: annotation.uuid,
    };
    if (annotation is CPDFReplyAnnotation) {
      final identity = _replyIdentities[annotation];
      args.addAll({
        CPDFChannelKeys.nativeId: identity?.nativeId,
        CPDFChannelKeys.replyKey: identity?.replyKey,
        CPDFChannelKeys.parentUuid: identity?.parentUuid,
      });
    }
    return args;
  }

  CPDFReplyAnnotation _replyFromJson(Map<String, dynamic> json) {
    final reply = CPDFReplyAnnotation.fromJson(json);
    _replyIdentities[reply] = _CPDFReplyIdentity(
      nativeId: _stringOrNull(json['nativeId'] ?? json['native_id']),
      replyKey: _stringOrNull(json['replyKey'] ?? json['reply_key']),
      parentUuid: _stringOrNull(json['parentUuid'] ?? json['parent_uuid']),
    );
    return reply;
  }

  String? _stringOrNull(Object? value) {
    return value is String && value.isNotEmpty ? value : null;
  }

  /// Removes a widget from the current page.
  ///
  /// example:
  /// ```dart
  /// bool result = document.removeWidget(widget);
  /// ```
  Future<bool> removeWidget(CPDFWidget widget) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.removeWidget, {
      CPDFChannelKeys.pageIndex: widget.page,
      CPDFChannelKeys.uuid: widget.uuid,
    });
  }

  /// Gets the outline data of the current document.
  ///
  /// example:
  /// ```dart
  /// CPDFOutline outline = await document.getOutlineRoot();
  /// ```
  Future<CPDFOutline?> getOutlineRoot() async {
    final result = await _channel.invokeSpec(
      CPDFDocumentMethods.getOutlineRoot,
    );
    if (result is Map) {
      final outlineMap = Map<String, dynamic>.from(result);
      return CPDFOutline.fromJson(outlineMap);
    } else {
      return null;
    }
  }

  /// Creates a new outline root for the current document.
  /// example:
  /// ```dart
  /// CPDFOutline? outline = await document.newOutlineRoot();
  /// ```
  Future<CPDFOutline?> newOutlineRoot() async {
    final result = await _channel.invokeSpec(
      CPDFDocumentMethods.newOutlineRoot,
    );
    if (result is Map) {
      final outlineMap = Map<String, dynamic>.from(result);
      return CPDFOutline.fromJson(outlineMap);
    } else {
      return null;
    }
  }

  /// Adds an outline to the current document.
  /// Parameters:
  /// - [parentUuid] The UUID of the parent outline under which the new outline will be added.
  /// - [insertIndex] The index at which to insert the new outline under the parent. Default is -1 (append to the end).
  /// - [title] The title of the new outline.
  /// - [pageIndex] The index of the page that the outline will point to.
  /// example:
  /// ```dart
  /// bool result = await document.addOutline(
  ///   parentUuid: parentOutline.uuid,
  ///   insertIndex: 0,
  ///   title: 'New Outline',
  ///   pageIndex: 0
  /// );
  /// ```
  Future<bool> addOutline({
    required String parentUuid,
    int insertIndex = -1,
    required String title,
    required int pageIndex,
  }) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.addOutline, {
      CPDFChannelKeys.parentUuid: parentUuid,
      CPDFChannelKeys.insertIndex: insertIndex,
      CPDFChannelKeys.title: title,
      CPDFChannelKeys.pageIndex: pageIndex,
    });
  }

  /// Removes an outline from the current document by its UUID.
  /// Parameters:
  /// - [uuid] The UUID of the outline to be removed.
  /// example:
  /// ```dart
  /// bool result = await document.removeOutline(outline.uuid);
  /// ```
  Future<bool> removeOutline(String uuid) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.removeOutline, uuid);
  }

  /// Updates an existing outline in the current document.
  /// Parameters:
  /// - [uuid] The UUID of the outline to be updated.
  /// - [title] The new title for the outline.
  /// - [pageIndex] The new page index that the outline will point to.
  /// example:
  /// ```dart
  /// bool result = await document.updateOutline(
  ///   uuid: outline.uuid,
  ///   title: 'Updated Title',
  ///   pageIndex: 1
  /// );
  /// ```
  Future<bool> updateOutline({
    required String uuid,
    required title,
    required pageIndex,
  }) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.updateOutline, {
      CPDFChannelKeys.uuid: uuid,
      CPDFChannelKeys.title: title,
      CPDFChannelKeys.pageIndex: pageIndex,
    });
  }

  /// Moves the specified outline to a new parent outline at the given insert position.
  ///
  /// This method repositions an existing outline within the document's outline tree.
  /// It changes the parent of the outline and inserts it at the specified index
  /// under the new parent.
  ///
  /// Parameters:
  /// - `outline`: The outline node to be moved.
  /// - `newParent`: The target parent outline under which the node will be placed.
  /// - `insertIndex`: The position at which to insert the outline under `newParent`.
  ///   Use `-1` to append the outline to the end.
  ///
  /// Example:
  /// ```dart
  /// bool result = await document.moveOutline(
  ///  outline: outlineToMove,
  ///  newParent: targetParentOutline,
  ///  insertIndex: 0,
  ///  );
  /// ```
  ///
  /// Returns:
  /// - `true` if the operation succeeds; otherwise, `false`.
  Future<bool> moveOutline({
    required CPDFOutline outline,
    required CPDFOutline newParent,
    int insertIndex = -1,
  }) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.moveToOutline, {
      CPDFChannelKeys.newParentUuid: newParent.uuid,
      CPDFChannelKeys.uuid: outline.uuid,
      CPDFChannelKeys.insertIndex: insertIndex,
    });
  }

  /// Gets the bookmarks of the current document.
  /// example:
  /// ```dart
  /// List<CPDFBookmark> bookmarks = await document.getBookmarks();
  /// ```
  Future<List<CPDFBookmark>> getBookmarks() async {
    final bookmarks = await _channel.invokeSpec(
      CPDFDocumentMethods.getBookmarks,
    );
    if (bookmarks is! List) return [];
    return bookmarks
        .whereType<Map>()
        .map((item) {
          try {
            final map = Map<String, dynamic>.from(item);
            return CPDFBookmark.fromJson(map);
          } catch (e, stack) {
            debugPrint('CPDFBookmark parse error: $e\n$stack');
            return null;
          }
        })
        .whereType<CPDFBookmark>()
        .toList();
  }

  /// remove a bookmark by its page index.
  ///
  /// Parameters:
  /// - [pageIndex] The index of the page for which the bookmark should be removed.
  /// example:
  /// ```dart
  /// bool result = await document.removeBookmark(0);
  /// ```
  Future<bool> removeBookmark(int pageIndex) async {
    return await _channel.invokeSpec(
      CPDFDocumentMethods.removeBookmark,
      pageIndex,
    );
  }

  /// Checks if a bookmark exists for the specified page index.
  ///
  /// Parameters:
  /// - [pageIndex] The index of the page to check for a bookmark.
  /// example:
  /// ```dart
  /// bool hasBookmark = await document.hasBookmark(0);
  /// ```
  Future<bool> hasBookmark(int pageIndex) async {
    return await _channel.invokeSpec(
      CPDFDocumentMethods.hasBookmark,
      pageIndex,
    );
  }

  /// Adds a bookmark with the specified title and page index.
  /// Parameters:
  /// - [title] The title of the bookmark.
  /// - [pageIndex] The index of the page to which the bookmark should point.
  /// example:
  /// ```dart
  /// bool result = await document.addBookmark(title: 'My Bookmark', pageIndex: 0);
  /// ```
  Future<bool> addBookmark({
    required String title,
    required int pageIndex,
  }) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.addBookmark, {
      CPDFChannelKeys.title: title,
      CPDFChannelKeys.pageIndex: pageIndex,
    });
  }

  /// Updates an existing bookmark with the specified title and page index.
  /// Parameters:
  /// - [bookmark] The bookmark object containing the updated title and page index.
  /// example:
  /// ```dart
  /// List<CPDFBookmark> bookmarks = await document.getBookmarks();
  /// if (bookmarks.isNotEmpty) {
  ///   CPDFBookmark bookmark = bookmarks.first;
  ///   bookmark.setTitle('Updated Title');
  ///   bool result = await document.updateBookmark(bookmark);
  /// }
  /// ```
  Future<bool> updateBookmark(CPDFBookmark bookmark) async {
    return await _channel.invokeSpec(
      CPDFDocumentMethods.updateBookmark,
      bookmark.toJson(),
    );
  }

  /// Removes pages at the specified indexes from the document.
  /// This method allows you to delete multiple pages from the PDF document
  /// by providing a list of page indexes.
  /// Parameters:
  /// - [pageIndexes] A list of integers representing the indexes of the pages to be removed.
  /// example:
  /// ```dart
  /// List<int> pagesToRemove = [0, 1, 2]; // Pages to remove
  /// bool result = await document.removePages(pagesToRemove);
  /// ```
  Future<bool> removePages(List<int> pageIndexes) async {
    if (pageIndexes.isEmpty) return false;
    return await _channel.invokeSpec(
      CPDFDocumentMethods.removePages,
      pageIndexes,
    );
  }

  /// Moves a page from one index to another within the document.
  /// Parameters:
  /// - [fromIndex] The index of the page to move.
  /// - [toIndex] The index to which the page should be moved.
  /// example:
  /// ```dart
  /// bool result = await document.movePage(fromIndex: 0, toIndex: 1);
  /// ```
  Future<bool> movePage({required int fromIndex, required int toIndex}) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.movePage, {
      CPDFChannelKeys.fromIndex: fromIndex,
      CPDFChannelKeys.toIndex: toIndex,
    });
  }

  /// Gets the document information, such as title, author, subject, keywords, creation date, modification date, and producer.
  /// This method retrieves metadata about the PDF document.
  /// example:
  /// ```dart
  /// CPDFInfo info = await document.getInfo();
  /// ```
  Future<CPDFInfo> getInfo() async {
    final result = await _channel.invokeSpec(
      CPDFDocumentMethods.getDocumentInfo,
    );
    if (result is Map) {
      final infoMap = Map<String, dynamic>.from(result);
      return CPDFInfo.fromJson(infoMap);
    } else {
      return CPDFInfo.empty();
    }
  }

  /// Gets major version string of document.
  /// example:
  /// ```dart
  /// int majorVersion = await document.getMajorVersion();
  /// ```
  Future<int> getMajorVersion() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.getMajorVersion);
  }

  /// Gets minor version string of document.
  /// example:
  /// ```dart
  /// int minorVersion = await document.getMinorVersion();
  /// ```
  Future<int> getMinorVersion() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.getMinorVersion);
  }

  /// Gets permission information of document,
  /// including whether printing, copying, and modifying are allowed.
  /// example:
  /// ```dart
  /// CPDFDocumentPermissionInfo permissionsInfo = await document.getPermissionsInfo();
  /// ```
  Future<CPDFDocumentPermissionInfo> getPermissionsInfo() async {
    final result = await _channel.invokeSpec(
      CPDFDocumentMethods.getPermissionsInfo,
    );
    if (result is Map) {
      final infoMap = Map<String, dynamic>.from(result);
      return CPDFDocumentPermissionInfo.fromJson(infoMap);
    } else {
      return CPDFDocumentPermissionInfo.empty();
    }
  }

  Future<bool> isLocked() async {
    return await _channel.invokeSpec(CPDFDocumentMethods.isLocked);
  }

  /// Gets the text searcher for the document.
  /// This method returns an instance of [CPDFTextSearcher] that can be used to perform text searches
  /// within the PDF document.
  /// example:
  /// ```dart
  /// final searcher = document.getTextSearcher();
  /// ```
  CPDFTextSearcher getTextSearcher() {
    return _textSearcher ??= CPDFTextSearcher(
      int.parse(_channel.name.split('_').last),
    );
  }

  /// Renders a specific page of the document as an image.
  /// Parameters:
  /// - [pageIndex] The index of the page to render.
  /// - [width] The width of the rendered image in pixels.
  /// - [height] The height of the rendered image in pixels.
  /// - [backgroundColor] The background color to use when rendering the page. Default is white.  only Android Platform
  /// - [drawAnnot] Whether to draw annotations on the rendered page. Default is true. only Android Platform
  /// - [drawForm] Whether to draw form fields on the rendered page. Default is true. only Android Platform
  /// - [compression] The compression format for the rendered image. Default is PNG. only Android Platform
  /// - [jpegQuality] JPEG encoding quality from 1 to 100. Default is 85. Only
  ///   used when [compression] is [CPDFPageCompression.jpeg]; PNG ignores it.
  ///   Since 3.3.0.
  /// example:
  /// ```dart
  /// var pageIndex = 0; // The index of the page to render
  /// Size size = await document.getPageSize(pageIndex);
  /// Uint8List imageData = await document.renderPage(pageIndex: pageIndex, width: size.width, height: size.height);
  /// ```
  Future<Uint8List> renderPage({
    required int pageIndex,
    required int width,
    required int height,
    Color backgroundColor = Colors.white,
    bool drawAnnot = true,
    bool drawForm = true,
    CPDFPageCompression compression = CPDFPageCompression.png,
    int jpegQuality = 85,
  }) async {
    if (jpegQuality < 1 || jpegQuality > 100) {
      throw ArgumentError.value(
          jpegQuality, 'jpegQuality', 'Must be between 1 and 100.');
    }
    final result = await _channel.invokeSpec(CPDFDocumentMethods.renderPage, {
      CPDFChannelKeys.pageIndex: pageIndex,
      CPDFChannelKeys.width: width,
      CPDFChannelKeys.height: height,
      CPDFChannelKeys.backgroundColor: backgroundColor.toHex(),
      CPDFChannelKeys.drawAnnot: drawAnnot,
      CPDFChannelKeys.drawForm: drawForm,
      CPDFChannelKeys.compression: compression.name,
      CPDFChannelKeys.jpegQuality: jpegQuality,
    });
    if (result is Uint8List) {
      return result;
    } else if (result is Map && result.containsKey('error')) {
      throw Exception('renderPage failed: ${result['error']}');
    } else {
      throw Exception(
        'renderPage failed: unexpected result type ${result.runtimeType}',
      );
    }
  }

  /// Renders the current appearance of an annotation to image bytes.
  ///
  /// This API renders the annotation appearance from the PDF page. It does not
  /// return the original source asset for annotations backed by external content.
  ///
  /// Parameters:
  /// - [annotation] The target annotation.
  /// - [options] Rendering options that control output resolution and compression.
  ///
  /// example:
  /// ```dart
  /// final annotations = await document.pageAtIndex(0).getAnnotations();
  /// final annotation = annotations.first;
  /// final imageBytes = await document.renderAnnotationAppearance(
  ///   annotation,
  ///   options: const CPDFAnnotationRenderOptions(scale: 4.0),
  /// );
  /// ```
  Future<Uint8List> renderAnnotationAppearance(
    CPDFAnnotation annotation, {
    CPDFAnnotationRenderOptions options = const CPDFAnnotationRenderOptions(),
  }) async {
    options.validate();
    final result = await _channel
        .invokeSpec(CPDFDocumentMethods.renderAnnotationAppearance, {
      CPDFChannelKeys.pageIndex: annotation.page,
      CPDFChannelKeys.uuid: annotation.uuid,
      CPDFChannelKeys.options: options.toJson(),
    });
    if (result is Uint8List) {
      return result;
    } else if (result is Map && result.containsKey('error')) {
      throw Exception('renderAnnotationAppearance failed: ${result['error']}');
    } else {
      throw Exception(
        'renderAnnotationAppearance failed: unexpected result type ${result.runtimeType}',
      );
    }
  }

  /// Gets the size of the specified page in the document.
  /// This method retrieves the dimensions of a page at the given index.
  /// Parameters:
  /// - [pageIndex] The index of the page for which the size is requested.
  /// example:
  /// ```dart
  /// Size pageSize = await document.getPageSize(0);
  /// ```
  Future<Size> getPageSize(int pageIndex) async {
    final result = await _channel.invokeSpec<Map>(
      CPDFDocumentMethods.getPageSize,
      {CPDFChannelKeys.pageIndex: pageIndex},
    );

    if (result == null || result['width'] == null || result['height'] == null) {
      throw Exception('Invalid page size result');
    }

    return Size(
      (result['width'] as num).toDouble(),
      (result['height'] as num).toDouble(),
    );
  }

  /// Reads the effective CropBox and clockwise rotation for [pageIndex].
  /// Native Android/iOS only. Coordinates are unscaled PDF page units.
  /// Throws [ArgumentError] for negative pages, [FormatException] for malformed
  /// native metrics, or [PlatformException] for unavailable/failed native APIs.
  /// Use the returned mapping for rotated visible-page points and rectangles.
  /// **Since:** 3.3.0
  Future<CPDFPageCoordinateSpace> getPageCoordinateSpace(int pageIndex) async {
    if (pageIndex < 0) {
      throw ArgumentError.value(pageIndex, 'pageIndex');
    }
    final result = await _channel.invokeSpec(
      CPDFDocumentMethods.getPageCoordinateSpace,
      pageIndex,
    );
    if (result is! Map) {
      throw const FormatException('Invalid page coordinate space.');
    }
    return CPDFPageCoordinateSpace.fromJson(Map<String, dynamic>.from(result));
  }

  /// Updates an annotation on the document.
  ///
  /// **example:**
  /// ```dart
  /// CPDFPage page = controller.document.pageAtIndex(pageIndex);
  /// List<CPDFAnnotation> annotations = await page.getAnnotations();
  /// bool result = await document.updateAnnotation(annotations[0]);
  /// ```
  /// When [contentsOnly] is true, sends only the contents to the native SDK;
  /// author, geometry and style setters are not replayed from the snapshot.
  /// Native appearance bounds may still follow SDK behavior. Shared document
  /// sessions use this mode after checking permissions and handle identity.
  /// The default preserves the legacy full-property update contract.
  /// Contents-only mode rejects invalid locators with [ArgumentError]; missing
  /// native objects raise [PlatformException], and rejected setters return false.
  /// **Since (contentsOnly):** 3.3.0
  Future<bool> updateAnnotation(CPDFAnnotation annotation,
      {bool contentsOnly = false}) async {
    if (contentsOnly && (annotation.page < 0 || annotation.uuid.isEmpty)) {
      throw ArgumentError('A valid page and annotation identity are required.');
    }
    return await _channel.invokeSpec(CPDFDocumentMethods.updateAnnotation, {
      CPDFChannelKeys.pageIndex: annotation.page,
      CPDFChannelKeys.uuid: annotation.uuid,
      CPDFChannelKeys.data:
          contentsOnly ? {'content': annotation.content} : annotation.toJson(),
      if (contentsOnly) CPDFChannelKeys.contentsOnly: true,
    });
  }

  /// Permanently applies a single redaction annotation.
  ///
  /// The annotation must have been read from [CPDFPage.getAnnotations] so its
  /// native [CPDFAnnotation.uuid] can be resolved. A successfully applied
  /// annotation is removed and the supplied object must not be reused.
  ///
  /// Throws [ArgumentError] when the annotation does not identify a native
  /// redaction. Native application failures are reported as [PlatformException].
  Future<void> applyRedaction(CPDFRedactAnnotation annotation) async {
    // TODO: Applying redactions on iOS has a known issue.
    if (annotation.uuid.isEmpty) {
      throw ArgumentError.value(
        annotation.uuid,
        'annotation.uuid',
        'A native redaction UUID is required.',
      );
    }
    if (annotation.page < 0) {
      throw ArgumentError.value(
        annotation.page,
        'annotation.page',
        'The page index must not be negative.',
      );
    }
    await _channel.invokeSpec<void>(CPDFDocumentMethods.applyRedaction, {
      CPDFChannelKeys.pageIndex: annotation.page,
      CPDFChannelKeys.uuid: annotation.uuid,
    });
  }

  /// Permanently applies every redaction annotation in the document.
  Future<void> applyRedactions() async {
    await _channel.invokeSpec<void>(CPDFDocumentMethods.applyRedactions);
  }

  /// Returns the digital signatures currently embedded in the document.
  ///
  /// This method reads signature metadata without changing the document.
  ///
  /// example:
  /// ```dart
  /// final document = await CPDFDocument.createInstance();
  /// await document.open('/path/to/signed.pdf');
  /// final signatures = await document.getDigitalSignatures();
  /// for (final signature in signatures) {
  ///   print(signature.fieldName);
  /// }
  /// ```
  Future<List<CPDFDigitalSignatureInfo>> getDigitalSignatures() async {
    final rawList = await _channel.invokeSpec(
      CPDFDocumentMethods.getDigitalSignatures,
    );
    if (rawList is! List) return <CPDFDigitalSignatureInfo>[];
    return rawList
        .whereType<Map>()
        .map(
          (item) => CPDFDigitalSignatureInfo.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  /// Verifies one digital signature by its native document index.
  ///
  /// Pass [CPDFDigitalSignatureInfo.signatureIndex] returned by
  /// [getDigitalSignatures], rather than the item's position in that list.
  ///
  /// example:
  /// ```dart
  /// final signatures = await document.getDigitalSignatures();
  /// if (signatures.isEmpty) return;
  /// final result = await document.verifyDigitalSignature(
  ///   signatures.first.signatureIndex,
  /// );
  /// print(result.signatureValid);
  /// ```
  Future<CPDFDigitalSignatureVerificationResult> verifyDigitalSignature(
    int signatureIndex,
  ) async {
    if (signatureIndex < 0) {
      throw RangeError.value(signatureIndex, 'signatureIndex');
    }
    final rawResult = await _channel.invokeSpec<Map<Object?, Object?>>(
      CPDFDocumentMethods.verifyDigitalSignature,
      <String, dynamic>{CPDFChannelKeys.signatureIndex: signatureIndex},
    );
    if (rawResult == null) {
      throw StateError('Digital signature verification returned no result.');
    }
    return CPDFDigitalSignatureVerificationResult.fromJson(
      Map<String, dynamic>.from(rawResult),
    );
  }

  /// Writes a digital signature to [outputPath] using [widget] and [config].
  ///
  /// The source document is not overwritten. The widget must come from this
  /// document's [CPDFPage.getWidgets] result so its native UUID can be resolved.
  ///
  /// example:
  /// ```dart
  /// // signatureWidget came from the current document or the reader callback.
  /// final success = await document.writeSignature(
  ///   signatureWidget,
  ///   '/path/to/signed.pdf',
  ///   CPDFDigitalSignatureConfig(
  ///     certificatePath: certificatePath,
  ///     password: password,
  ///     reason: 'Approved',
  ///   ),
  /// );
  /// ```
  Future<bool> writeSignature(
    CPDFSignatureWidget widget,
    String outputPath,
    CPDFDigitalSignatureConfig config,
  ) async {
    final violations = CPDFSignatureRules.checkWriteSignature(
      widgetUuid: widget.uuid,
      widgetPage: widget.page,
      outputPath: outputPath,
      config: config,
    );
    if (violations.isNotEmpty) {
      throw violations.first.toArgumentError();
    }
    final result =
        await _channel.invokeSpec<bool>(CPDFDocumentMethods.writeSignature, {
      CPDFChannelKeys.pageIndex: widget.page,
      CPDFChannelKeys.uuid: widget.uuid,
      CPDFChannelKeys.outputPath: outputPath,
      CPDFChannelKeys.config: config.toJson(),
    });
    return result ?? false;
  }

  /// Returns the long-term validation (LTV) material in this document.
  ///
  /// The result describes the DSS / VRI dictionaries and is a document-level
  /// check: it does not establish certificate trust or prove that every
  /// signature meets PAdES-LT. No network access is required.
  ///
  /// example:
  /// ```dart
  /// final readiness = await document.getLtvReadiness();
  /// print('LTV ready: ${readiness.ltvReady}');
  /// print('Missing: ${readiness.missingMaterials}');
  /// ```
  ///
  /// Since 3.2.0.
  Future<CPDFLtvReadiness> getLtvReadiness() async {
    final rawResult = await _channel.invokeSpec<Map<Object?, Object?>>(
      CPDFDocumentMethods.getLtvReadiness,
    );
    if (rawResult == null) {
      throw StateError('LTV readiness assessment returned no result.');
    }
    return CPDFLtvReadiness.fromJson(Map<String, dynamic>.from(rawResult));
  }

  /// Adds LTV material to the signed document and writes it to [outputPath].
  ///
  /// The native SDK reads the document's saved file, collects the signer
  /// certificate chain and OCSP / CRL evidence over the network, and appends
  /// them as an incremental update. The current document is not modified or
  /// reloaded. When [CPDFSignatureLtvOptions.appendDocumentTimestamp] is true,
  /// a document timestamp is appended to a second copy at
  /// [CPDFSignatureLtvOptions.timestampOutputPath].
  ///
  /// A native run that cannot complete, for example because the certificate
  /// chain is untrusted or a responder is unreachable, returns a result whose
  /// [CPDFSignatureLtvResult.success] is false and whose
  /// [CPDFSignatureLtvResult.errors] explain why. Invalid arguments throw
  /// [ArgumentError]; an unusable document throws [PlatformException].
  ///
  /// example:
  /// ```dart
  /// final result = await document.addSignatureLtv(
  ///   '/path/to/signed_ltv.pdf',
  ///   const CPDFSignatureLtvOptions(
  ///     trustedCertificatePath: '/path/to/root.pem',
  ///   ),
  /// );
  /// if (result.success) {
  ///   await document.open(result.finalPath);
  /// }
  /// ```
  ///
  /// Since 3.2.0.
  Future<CPDFSignatureLtvResult> addSignatureLtv(
    String outputPath,
    CPDFSignatureLtvOptions options,
  ) async {
    final violations =
        CPDFSignatureRules.checkLtv(outputPath: outputPath, options: options);
    if (violations.isNotEmpty) {
      throw violations.first.toArgumentError();
    }
    final rawResult = await _channel.invokeSpec<Map<Object?, Object?>>(
      CPDFDocumentMethods.addSignatureLtv,
      <String, dynamic>{
        CPDFChannelKeys.outputPath: outputPath,
        CPDFChannelKeys.options: options.toJson(),
      },
    );
    if (rawResult == null) {
      throw StateError('Adding LTV material returned no result.');
    }
    return CPDFSignatureLtvResult.fromJson(
      Map<String, dynamic>.from(rawResult),
    );
  }

  /// Updates a widget on the document.
  ///
  /// **example:**
  /// ```dart
  /// CPDFPage page = document.pageAtIndex(pageIndex);
  /// List<CPDFWidget> widgets = await page.getWidgets();
  /// CPDFTextWidget widget = widgets[0] as CPDFTextWidget;
  /// widget.title = 'TextFields---ComPDFKit';
  /// widget.fillColor = Colors.green;
  /// widget.borderColor = Colors.red;
  /// widget.borderWidth = 10;
  /// widget.text = 'Updated Text';
  /// widget.fontColor = Colors.blue;
  /// widget.fontSize = 20.0;
  /// widget.alignment = CPDFAlignment.center;
  /// widget.isMultiline = true;
  /// widget.familyName = 'Dancing Script';
  /// widget.styleName = 'Regular';
  ///
  /// bool result = await document.updateWidget(widget);
  /// ```
  /// With [valueOnly], sends only the typed field value. Native handlers do not
  /// replay fonts, colors, bounds or choice options. Supports text, checkbox,
  /// radio and single-choice widgets. Invalid identities/types/indices throw
  /// [ArgumentError]; native rejection returns false. The caller remains
  /// responsible for document permissions and application validation.
  /// **Since (valueOnly):** 3.3.0
  Future<bool> updateWidget(CPDFWidget widget, {bool valueOnly = false}) async {
    // isRequired is read-only: it is reported by native, never written back.
    final json = widget.toWritableJson();
    Map<String, dynamic> data = json;
    if (valueOnly) {
      if (widget.page < 0 || widget.uuid.isEmpty) {
        throw ArgumentError('A valid field page and identity are required.');
      }
      data = switch (widget.type) {
        CPDFFormType.textField => {'text': json['text']},
        CPDFFormType.checkBox || CPDFFormType.radioButton => {
            'isChecked': json['isChecked']
          },
        CPDFFormType.comboBox || CPDFFormType.listBox => {
            'selectItemAtIndex': json['selectItemAtIndex']
          },
        _ => throw ArgumentError('This field has no supported editable value.'),
      };
      if (data.values.single == null ||
          (data.containsKey('selectItemAtIndex') &&
              (data.values.single is! int ||
                  (data.values.single as int) < 0))) {
        throw ArgumentError('Invalid field value.');
      }
    }
    return await _channel.invokeSpec(CPDFDocumentMethods.updateWidget, {
      CPDFChannelKeys.pageIndex: widget.page,
      CPDFChannelKeys.uuid: widget.uuid,
      CPDFChannelKeys.data: data,
      if (valueOnly) CPDFChannelKeys.valueOnly: true,
    });
  }

  /// Adds an image signature to a signature form widget.
  ///
  /// Android supports both file paths and URI paths, such as
  /// `content://media/external/images/media/123`.
  ///
  /// **example:**
  /// ```dart
  /// final result = await document.addSignatureImage(
  ///   signatureWidget,
  ///   '/path/to/signature.png',
  /// );
  /// ```
  Future<bool> addSignatureImage(
    CPDFSignatureWidget signatureWidget,
    String imagePath,
  ) async {
    return await _channel
        .invokeSpec(CPDFDocumentMethods.addWidgetImageSignature, {
      CPDFChannelKeys.pageIndex: signatureWidget.page,
      CPDFChannelKeys.uuid: signatureWidget.uuid,
      CPDFChannelKeys.imagePath: imagePath,
    });
  }

  /// Removes an edit area from the document.
  ///
  /// **example:**
  /// ```dart
  /// controller.addEventListener(CPDFEvent.editorSelectionSelected, (event){
  ///   if(event is CPDFEditTextArea || event is CPDFEditImageArea || event is CPDFEditPathArea){
  ///     document.removeEditArea(event);
  ///   }
  /// });
  ///
  /// document.removeEditArea(editArea);
  /// ```
  Future<bool> removeEditArea(CPDFEditArea editArea) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.removeEditArea, {
      CPDFChannelKeys.pageIndex: editArea.page,
      CPDFChannelKeys.uuid: editArea.uuid,
      CPDFChannelKeys.type: editArea.type.name,
    });
  }

  /// Adds annotations to the document.
  ///
  /// **example:**
  /// ```dart
  /// List<CPDFAnnotation> annotations = [
  ///     CPDFNoteAnnotation(
  ///           page: 1,
  ///           title: 'ComPDFKit-Flutter',
  ///           content: 'This is Note Annotation',
  ///           uuid: 'note-annotation-1',
  ///           rect: const CPDFRectF(left: 260, top: 700, right: 300, bottom: 740),
  ///           color: Colors.green,
  ///           alpha: 128)];
  /// await document.addAnnotations(annotations);
  /// ```
  Future<bool> addAnnotations(List<CPDFAnnotation> annotations) async {
    List<Map<String, dynamic>> annotationsData = await Future.wait(
      annotations.map(_serializeAnnotation),
    );
    return await _channel.invokeSpec(CPDFDocumentMethods.addAnnotations, {
      CPDFChannelKeys.annotations: annotationsData,
    });
  }

  Future<Map<String, dynamic>> _serializeAnnotation(
    CPDFAnnotation annotation,
  ) async {
    if (annotation is CPDFImageAnnotation) {
      return _serializeImageAnnotation(annotation);
    }
    return annotation.toJson();
  }

  Future<Map<String, dynamic>> _serializeImageAnnotation(
    CPDFImageAnnotation annotation,
  ) async {
    final data = annotation.toJson();
    final normalizedImageData = await _normalizeAnnotationImageData(annotation);
    if (normalizedImageData != null) {
      data['imageData'] = normalizedImageData;
      if (normalizedImageData['type'] == CPDFImageType.base64.name) {
        data['image'] = normalizedImageData['data'];
      } else {
        data.remove('image');
      }
    }
    return data;
  }

  Future<Map<String, dynamic>?> _normalizeAnnotationImageData(
    CPDFImageAnnotation annotation,
  ) async {
    if (annotation.imageData != null) {
      return _normalizeImageData(annotation.imageData!);
    }
    return null;
  }

  Future<Map<String, dynamic>> _normalizeImageData(
    CPDFImageData imageData,
  ) async {
    switch (imageData.type) {
      case CPDFImageType.filePath:
        final bytes = await File(imageData.data).readAsBytes();
        return {'type': CPDFImageType.base64.name, 'data': base64Encode(bytes)};
      case CPDFImageType.base64:
        return {
          'type': CPDFImageType.base64.name,
          'data': _stripDataUriPrefix(imageData.data),
        };
      case CPDFImageType.asset:
        final byteData = await rootBundle.load(imageData.data);
        return {
          'type': CPDFImageType.base64.name,
          'data': base64Encode(byteData.buffer.asUint8List()),
        };
      case CPDFImageType.uri:
        if (defaultTargetPlatform == TargetPlatform.android) {
          return imageData.toJson();
        }

        final uri = Uri.tryParse(imageData.data);
        if (uri != null && uri.scheme == 'file') {
          final bytes = await File.fromUri(uri).readAsBytes();
          return {
            'type': CPDFImageType.base64.name,
            'data': base64Encode(bytes),
          };
        }

        return imageData.toJson();
    }
  }

  String _stripDataUriPrefix(String value) {
    final trimmed = value.trim();
    if (!trimmed.startsWith('data:')) {
      return trimmed;
    }

    final commaIndex = trimmed.indexOf(',');
    if (commaIndex <= 0) {
      return trimmed;
    }

    final metadata = trimmed.substring(0, commaIndex).toLowerCase();
    if (!metadata.contains(';base64')) {
      return trimmed;
    }

    return trimmed.substring(commaIndex + 1).trim();
  }

  /// Adds widgets to the document.
  ///
  /// **example:**
  /// ```dart
  /// List<CPDFWidget> widgets = [CPDFTextWidget(
  ///     title: CPDFWidgetUtil.createFieldName(CPDFFormType.textField),
  ///     page: 0,
  ///     rect: const CPDFRectF(left: 40, top: 799, right: 320, bottom: 701),
  ///     borderColor: Colors.lightGreen,
  ///     fillColor: Colors.white,
  ///     borderWidth: 2,
  ///     text: 'This text field is created using the Flutter API.',
  ///     familyName: 'Times',
  ///     styleName: 'Bold')];
  ///
  /// bool result = await document.addWidgets(widgets);
  /// ```
  Future<bool> addWidgets(List<CPDFWidget> widgets) async {
    List<Map<String, dynamic>> widgetsData =
        widgets.map((e) => e.toWritableJson()).toList();
    return await _channel.invokeSpec(CPDFDocumentMethods.addWidgets, {
      CPDFChannelKeys.widgets: widgetsData,
    });
  }

  /// Inserts a new text area on the specified page.
  ///
  /// This method creates a new text box within the page's coordinate system
  /// and writes the given text content into it. The coordinate origin (0, 0)
  /// is located at the bottom-left corner of the page.
  ///
  /// ---
  /// **Parameters:**
  ///
  /// - [pageIndex]: The index of the target page where the text will be inserted,
  ///                starting from 0.
  /// - [content]: The text content to be inserted.
  /// - [offset]: The position of the text area’s bottom-left corner in PDF
  ///             page coordinates (unit: point).
  /// - [maxWidth]: The maximum width of the text area. Text will automatically
  ///               wrap when exceeding this width.
  ///               If `null`, the width is not constrained.
  /// - [attr]: Text attributes, such as font size, color, alignment, etc.
  ///           Defaults to the standard `CPDFEditorTextAttr` configuration.
  ///
  /// ---
  /// **Returns:**
  /// - `true` if the text area is successfully created.
  /// - `false` if the operation fails.
  ///
  /// ---
  /// **Platform Requirements:**
  /// - This method is only supported on Android.
  ///   Calling it on other platforms will throw an `UnsupportedError`.
  ///
  /// ---
  /// **Example:**
  /// ```dart
  /// bool result = await document.createNewTextArea(
  ///       pageIndex: 0,
  ///       content: 'ComPDFKit insert text This is Test create text Area ...',
  ///       offset: const Offset(50, 800),
  ///       maxWidth: 300,
  ///       attr: const CPDFEditorTextAttr(
  ///         fontSize: 18,
  ///         fontColor: Colors.red,
  ///         alignment: CPDFAlignment.left,
  ///       ),
  /// );
  /// ```
  Future<bool> createNewTextArea({
    required int pageIndex,
    required String content,
    required Offset offset,
    double? maxWidth,
    CPDFEditorTextAttr attr = const CPDFEditorTextAttr(),
  }) async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError(
        'createNewTextArea() is only supported on Android platform.',
      );
    }
    return await _channel.invokeSpec(CPDFDocumentMethods.createNewTextArea, {
      CPDFChannelKeys.pageIndex: pageIndex,
      CPDFChannelKeys.content: content,
      CPDFChannelKeys.x: offset.dx,
      CPDFChannelKeys.y: offset.dy,
      CPDFChannelKeys.maxWidth: maxWidth,
      CPDFChannelKeys.attr: attr.toJson(),
    });
  }

  /// Inserts a new image area on the specified page.
  ///
  /// This method creates a new image box within the page's coordinate system.
  /// The coordinate origin (0, 0) is located at the bottom-left corner of the page.
  ///
  /// ---
  /// **Parameters:**
  ///
  /// - [pageIndex]: The index of the target page where the image will be inserted,
  ///                starting from 0.
  /// - [imageData]: The image data to be inserted. Supports multiple formats:
  ///   - File path: `CPDFImageData.fromPath('/path/to/image.png')`
  ///   - Base64: `CPDFImageData.fromBase64('iVBORw0KGgo...')`
  ///   - Asset: `CPDFImageData.fromAsset('assets/images/logo.png')`
  ///   - Uri (Android): `CPDFImageData.fromUri('content://...')`
  /// - [offset]: The position of the image area's bottom-left corner in PDF
  ///             page coordinates (unit: point).
  /// - [width]: The width of the image area. Height is calculated automatically
  ///            based on aspect ratio. If `null`, uses original image width.
  ///
  /// ---
  /// **Returns:**
  /// - `true` if the image area is successfully created.
  /// - `false` if the operation fails.
  ///
  /// ---
  /// **Example:**
  /// ```dart
  /// // From file path
  /// bool result1 = await document.createNewImageArea(
  ///   pageIndex: 0,
  ///   imageData: CPDFImageData.fromPath('/path/to/image.png'),
  ///   offset: const Offset(50, 700),
  ///   width: 200,
  /// );
  ///
  /// // From base64
  /// bool result2 = await document.createNewImageArea(
  ///   pageIndex: 1,
  ///   imageData: CPDFImageData.fromBase64('iVBORw0KGgoAAAANSUhEUgAAAAUA...'),
  ///   offset: const Offset(100, 600),
  ///   width: 150,
  /// );
  ///
  /// // From asset
  /// bool result3 = await document.createNewImageArea(
  ///   pageIndex: 2,
  ///   imageData: CPDFImageData.fromAsset('logo.png'),
  ///   offset: const Offset(200, 500),
  ///   width: null, // Use original width
  /// );
  /// ```
  Future<bool> createNewImageArea({
    required int pageIndex,
    required CPDFImageData imageData,
    required Offset offset,
    double width = 200,
  }) async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError(
        'createNewTextArea() is only supported on Android platform.',
      );
    }
    try {
      return await _channel.invokeSpec(CPDFDocumentMethods.createNewImageArea, {
        CPDFChannelKeys.pageIndex: pageIndex,
        CPDFChannelKeys.imageData: imageData.toJson(),
        CPDFChannelKeys.x: offset.dx,
        CPDFChannelKeys.y: offset.dy,
        CPDFChannelKeys.width: width,
      });
    } on PlatformException catch (e) {
      debugPrint('Error creating image area: ${e.message}');
      return false;
    }
  }
}

class _CPDFReplyIdentity {
  const _CPDFReplyIdentity({this.nativeId, this.replyKey, this.parentUuid});

  final String? nativeId;

  final String? replyKey;

  final String? parentUuid;
}
