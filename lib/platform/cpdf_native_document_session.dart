// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Offset;

import '../annotation/cpdf_annotation.dart';
import '../annotation/cpdf_annotation_state.dart';
import '../annotation/cpdf_annotation_registry.dart';
import '../annotation/cpdf_annotation_reply.dart';
import '../annotation/cpdf_note_annotation.dart';
import '../annotation/cpdf_line_annotation.dart';
import '../annotation/cpdf_freetext_annotation.dart';
import '../annotation/cpdf_unknown_annotation.dart';
import '../annotation/form/cpdf_widget_registry.dart';
import '../annotation/form/cpdf_unknown_widget.dart';
import '../document/cpdf_document.dart';
import '../configuration/cpdf_options.dart';
import '../document/cpdf_document_session.dart';
import '../document/cpdf_outline.dart';
import '../page/cpdf_page_coordinate_space.dart';
import '../util/extension/cpdf_color_extension.dart';
import 'cpdf_reader_platform.dart';

/// Adapts the existing Android/iOS document channel without changing its API.
/// Common annotation and form rectangles use a top-left origin. Native PDF coordinates
/// are converted using CropBox bounds and page rotation at creation and query boundaries.
/// SDK-normalized outer bounds are returned rather than an input echo.
/// **Since:** 3.3.0
final class CPDFNativeDocumentSessionBackend
    extends CPDFDocumentSessionBackend {
  /// Binds [document] and its current source generation to a reader platform.
  /// [isCurrent] must track the owning reader lifecycle; source replacement
  /// independently invalidates this adapter. This does not open a document.
  CPDFNativeDocumentSessionBackend(
    this.document, {
    required this.platform,
    required bool Function() isCurrent,
  })  : _isCurrent = isCurrent,
        _revision = document.businessRevision;

  /// Existing native document channel owned by the reader or standalone source.
  /// Closing or reopening this source expires the bound business generation.
  final CPDFDocument document;
  final bool Function() _isCurrent;
  final int _revision;

  @override
  void attachSession(CPDFDocumentSession session) =>
      document.registerBusinessSession(session, _revision);
  @override
  final CPDFReaderPlatform platform;

  @override
  bool get isCurrent =>
      _isCurrent() &&
      document.isValid &&
      document.isBusinessReady &&
      document.businessRevision == _revision;
  @override
  Set<CPDFDocumentOperation> get operations => const {
        CPDFDocumentOperation.hasChanges,
        CPDFDocumentOperation.exportPdf,
        CPDFDocumentOperation.save,
        CPDFDocumentOperation.saveAs,
        CPDFDocumentOperation.readAnnotations,
        CPDFDocumentOperation.createNote,
        CPDFDocumentOperation.createFreeText,
        CPDFDocumentOperation.createSquare,
        CPDFDocumentOperation.createCircle,
        CPDFDocumentOperation.updateAnnotationContent,
        CPDFDocumentOperation.updateShapeStyle,
        CPDFDocumentOperation.deleteAnnotation,
        CPDFDocumentOperation.exportAnnotationXfdf,
        CPDFDocumentOperation.importAnnotationXfdf,
        CPDFDocumentOperation.exportFormXfdf,
        CPDFDocumentOperation.importFormXfdf,
        CPDFDocumentOperation.readOutlines,
        CPDFDocumentOperation.readForms,
        CPDFDocumentOperation.updateFormValue,
        CPDFDocumentOperation.readReplies,
        CPDFDocumentOperation.createReply,
        CPDFDocumentOperation.updateReply,
        CPDFDocumentOperation.deleteReply,
        CPDFDocumentOperation.readAnnotationReviewState,
        CPDFDocumentOperation.updateAnnotationReviewState,
        CPDFDocumentOperation.readAnnotationMarkState,
        CPDFDocumentOperation.updateAnnotationMarkState,
      };

  void _requireSuccess(bool success, String operation) {
    if (!success) {
      throw StateError('Native SDK rejected $operation.');
    }
  }

  /// Checks the current native document grant before any shared data write.
  /// Owner/unrestricted grants take precedence over stored PDF permission flags.
  /// User grants require the relevant annotation or form-entry flag.
  Future<void> _checkWrite({bool forms = false}) async {
    final status = await document.getPermissions();
    if (status == CPDFDocumentPermissions.none ||
        status == CPDFDocumentPermissions.owner ||
        await document.checkOwnerUnlocked()) {
      return;
    }
    final info = await document.getPermissionsInfo();
    final allowed =
        info.allowsCommenting || (forms && info.allowsFormFieldEntry);
    if (!allowed) {
      throw CPDFReaderException(
          code: 'permission_denied',
          message: forms
              ? 'The document does not allow form changes.'
              : 'The document does not allow annotation changes.',
          stage: 'document',
          platform: platform);
    }
  }

  Future<void> _checkPage(int page) async {
    if (page < 0 || page >= await document.getPageCount()) {
      throw ArgumentError.value(page, 'pageIndex', 'Page out of range.');
    }
  }

  @override
  Future<bool> hasChanges() => document.hasChange();
  @override
  Future<void> save() async => _requireSuccess(await document.save(), 'save');
  @override
  Future<void> saveAs(String path) async =>
      _requireSuccess(await document.saveCopy(path), 'saveAs');

  @override
  Future<Uint8List> exportPdf() async {
    final directory = await Directory.systemTemp.createTemp('cpdf-export-');
    try {
      final file = File('${directory.path}/document.pdf');
      // Keep security; this operation must never turn export into decryption.
      await saveAs(file.path);
      return await file.readAsBytes();
    } finally {
      await directory.delete(recursive: true);
    }
  }

  List<List<double>>? _mapLinePoints(
      List<List<double>>? points, CPDFPageCoordinateSpace space) {
    if (points == null) {
      return null;
    }
    if (points.any((point) =>
        point.length != 2 || point.any((value) => !value.isFinite))) {
      throw const FormatException('Invalid line endpoint coordinates.');
    }
    return points.map((point) {
      final value = Offset(point[0], point[1]);
      final mapped = space.toViewPoint(value);
      return <double>[mapped.dx, mapped.dy];
    }).toList();
  }

  @override
  Future<List<CPDFDocumentAnnotation>> getAnnotations(int pageIndex) async {
    await _checkPage(pageIndex);
    final values = await document.pageAtIndex(pageIndex).getAnnotations();
    final space = (platform == CPDFReaderPlatform.ios ||
            platform == CPDFReaderPlatform.android)
        ? await document.getPageCoordinateSpace(pageIndex)
        : null;
    return values.map((value) {
      final rawType =
          value is CPDFUnknownAnnotation ? value.rawType : value.type.name;
      // Legacy native APIs expose PDF bottom-left bounds. Normalize only the common
      // document session; preserve the existing native API contract.
      final json = value.toJson();
      if (space != null && value is CPDFLineAnnotation) {
        json['points'] = _mapLinePoints(value.points, space);
      }
      final annotation = space == null
          ? value
          : CPDFAnnotationRegistry.fromJson({
              ...json,
              'type': rawType,
              'rect': space.toViewRect(value.rect).toJson(),
            });
      return CPDFDocumentAnnotation(
          annotation: annotation,
          rawType: rawType,
          markState: value.markState,
          reviewState: value.reviewState);
    }).toList();
  }

  Future<CPDFDocumentAnnotation> _find(CPDFDocumentAnnotation value) async {
    for (final item in await getAnnotations(value.annotation.page)) {
      if (item.annotation.uuid == value.annotation.uuid) {
        return item;
      }
    }
    throw CPDFReaderException(
      code: 'annotation_not_found',
      message: 'The annotation no longer exists in this document.',
      stage: 'document',
      platform: platform,
    );
  }

  @override
  Future<CPDFDocumentAnnotation> createNote(CPDFNoteAnnotation note) =>
      _createAnnotation(note);

  @override
  Future<CPDFDocumentAnnotation> createFreeText(CPDFFreeTextAnnotation text) =>
      _createAnnotation(text);

  @override
  Future<CPDFDocumentAnnotation> createShape(CPDFAnnotation shape) =>
      _createAnnotation(shape);

  Future<CPDFDocumentAnnotation> _createAnnotation(
      CPDFAnnotation annotation) async {
    await _checkWrite();
    final before = (await getAnnotations(annotation.page))
        .map((value) => value.annotation.uuid)
        .toSet();
    final space = (platform == CPDFReaderPlatform.ios ||
            platform == CPDFReaderPlatform.android)
        ? await document.getPageCoordinateSpace(annotation.page)
        : null;
    final input = space == null
        ? annotation
        : CPDFAnnotationRegistry.fromJson({
            ...annotation.toJson(),
            'rect': space.toPdfRect(annotation.rect).toJson(),
          });
    _requireSuccess(await document.addAnnotations([input]), 'createAnnotation');
    final created = (await getAnnotations(annotation.page))
        .where((value) => !before.contains(value.annotation.uuid))
        .toList();
    if (created.length != 1 || created.single.annotation.uuid.isEmpty) {
      throw const FormatException('Cannot identify the created annotation.');
    }
    return created.single;
  }

  @override
  Future<CPDFDocumentAnnotation> updateShapeStyle(
      CPDFDocumentAnnotation annotation, CPDFDocumentShapeStyle style) async {
    await _checkWrite();
    final current = await _find(annotation);
    final updated = CPDFAnnotationRegistry.fromJson({
      ...current.annotation.toJson(),
      'borderColor': style.borderColor.withAlpha(255).toHex(),
      'fillColor': style.fillColor.withAlpha(255).toHex(),
      'borderWidth': style.borderWidth,
      'borderAlpha': style.borderAlpha,
      'fillAlpha': style.fillAlpha,
    });
    _requireSuccess(
        await document.updateAnnotation(updated), 'updateShapeStyle');
    final result = await _find(annotation);
    final json = result.annotation.toJson();
    if (json['borderWidth'] != style.borderWidth ||
        json['borderAlpha'] != style.borderAlpha ||
        json['fillAlpha'] != style.fillAlpha) {
      throw StateError('Native SDK did not apply shape style.');
    }
    return result;
  }

  @override
  Future<CPDFDocumentAnnotation> updateContent(
      CPDFDocumentAnnotation annotation, String content) async {
    await _checkWrite();
    final current = await _find(annotation);
    final updated = CPDFAnnotationRegistry.fromJson(
        {...current.annotation.toJson(), 'content': content});
    _requireSuccess(
        await document.updateAnnotation(updated, contentsOnly: true),
        'updateContent');
    final result = await _find(annotation);
    if (result.annotation.content != content) {
      throw StateError('Native SDK did not update annotation content.');
    }
    return result;
  }

  @override
  Future<void> deleteAnnotation(CPDFDocumentAnnotation annotation) async {
    await _checkWrite();
    final current = await _find(annotation);
    _requireSuccess(
        await document.removeAnnotation(current.annotation), 'delete');
    if ((await getAnnotations(annotation.annotation.page))
        .any((item) => item.annotation.uuid == annotation.annotation.uuid)) {
      throw StateError('Native SDK did not delete the annotation.');
    }
  }

  @override
  Future<CPDFAnnotationMarkState> getMarkState(
      CPDFDocumentAnnotation annotation) async {
    final current = await _find(annotation);
    return document.getAnnotationMarkState(current.annotation);
  }

  @override
  Future<CPDFAnnotationMarkState> setMarkState(
      CPDFDocumentAnnotation annotation, CPDFAnnotationMarkState state) async {
    await _checkWrite();
    final current = await _find(annotation);
    _requireSuccess(
        await document.setAnnotationMarkState(current.annotation, state),
        'setMarkState');
    final actual = await getMarkState(annotation);
    if (actual != state) {
      throw StateError('Native SDK did not retain the requested mark state.');
    }
    return actual;
  }

  @override
  Future<CPDFAnnotationReviewState> getReviewState(
      CPDFDocumentAnnotation annotation) async {
    final current = await _find(annotation);
    return document.getAnnotationReviewState(current.annotation);
  }

  @override
  Future<CPDFAnnotationReviewState> setReviewState(
      CPDFDocumentAnnotation annotation,
      CPDFAnnotationReviewState state) async {
    await _checkWrite();
    final current = await _find(annotation);
    _requireSuccess(
        await document.setAnnotationReviewState(current.annotation, state),
        'setReviewState');
    final actual = await getReviewState(annotation);
    if (actual != state) {
      throw StateError('Native SDK did not retain the requested review state.');
    }
    return actual;
  }

  bool _plainReply(CPDFReplyAnnotation reply) =>
      reply.markState.name == 'unmarked' && reply.reviewState.name == 'none';

  CPDFDocumentReply _reply(CPDFReplyAnnotation value, String parentId) =>
      CPDFDocumentReply(
          id: value.uuid,
          parentId: parentId,
          pageIndex: value.page,
          content: value.content,
          author: value.title);

  Future<List<CPDFReplyAnnotation>> _nativeReplies(
      String parentId, int page) async {
    final parent = (await getAnnotations(page))
        .where((a) => a.annotation.uuid == parentId);
    if (parent.length != 1) {
      throw StateError('Reply parent no longer exists.');
    }
    return (await document.getAnnotationReplies(parent.single.annotation))
        .where(_plainReply)
        .toList();
  }

  @override
  Future<List<CPDFDocumentReply>> getReplies(
          CPDFDocumentAnnotation parent) async =>
      (await _nativeReplies(parent.annotation.uuid, parent.annotation.page))
          .map((value) => _reply(value, parent.annotation.uuid))
          .toList();

  @override
  Future<CPDFDocumentReply> addReply(
      CPDFDocumentAnnotation parent, String content, String author) async {
    await _checkWrite();
    final current = await _find(parent);
    final before =
        (await _nativeReplies(parent.annotation.uuid, parent.annotation.page))
            .map((reply) => reply.uuid)
            .toSet();
    final created = await document.addAnnotationReply(current.annotation,
        content: content, title: author);
    if (created == null) {
      throw StateError('Native SDK did not create the reply.');
    }
    final values =
        await _nativeReplies(parent.annotation.uuid, parent.annotation.page);
    // iOS may return a temporary wrapper identity from createReply. The
    // queried newly-added object is authoritative, just as on Web.
    final matches = values.where((r) =>
        !before.contains(r.uuid) &&
        r.content == content &&
        (author.isEmpty || r.title == author));
    if (matches.length != 1) {
      throw StateError('Cannot verify the created reply.');
    }
    return _reply(matches.single, parent.annotation.uuid);
  }

  Future<CPDFReplyAnnotation> _findReply(CPDFDocumentReply reply) async {
    final values = await _nativeReplies(reply.parentId, reply.pageIndex);
    final matches = values.where((r) => r.uuid == reply.id);
    if (matches.length != 1) {
      throw StateError('Reply no longer exists.');
    }
    return matches.single;
  }

  @override
  Future<CPDFDocumentReply> updateReply(
      CPDFDocumentReply reply, String content) async {
    await _checkWrite();
    final current = await _findReply(reply);
    _requireSuccess(
        await document.updateAnnotationReply(current, content: content),
        'updateReply');
    final updated = await _findReply(reply);
    if (updated.content != content) {
      throw StateError('Native SDK did not update reply contents.');
    }
    return _reply(updated, reply.parentId);
  }

  @override
  Future<void> deleteReply(CPDFDocumentReply reply) async {
    await _checkWrite();
    final current = await _findReply(reply);
    _requireSuccess(
        await document.removeAnnotationReply(current), 'deleteReply');
    if ((await _nativeReplies(reply.parentId, reply.pageIndex))
        .any((r) => r.uuid == reply.id)) {
      throw StateError('Native SDK did not delete the reply.');
    }
  }

  @override
  Future<String> exportXfdf({required bool forms}) async {
    final path =
        await (forms ? document.exportWidgets() : document.exportAnnotations());
    if (path.isEmpty) {
      throw StateError('Native SDK did not export XFDF.');
    }
    // The existing SDK owns its export path (iOS may reuse a Documents path).
    // Do not delete that shared file; only our import/PDF temp directories.
    return File(path).readAsString();
  }

  @override
  Future<void> prepareXfdfImport(String text, {required bool forms}) =>
      _checkWrite(forms: forms);

  @override
  Future<void> importXfdf(String text, {required bool forms}) async {
    await _checkWrite(forms: forms);
    final directory = await Directory.systemTemp.createTemp('cpdf-xfdf-');
    try {
      final file = File('${directory.path}/data.xfdf');
      await file.writeAsString(text, flush: true);
      _requireSuccess(
          await (forms
              ? document.importWidgets(file.path)
              : document.importAnnotations(file.path)),
          'importXfdf');
    } finally {
      await directory.delete(recursive: true);
    }
  }

  @override
  Future<List<CPDFDocumentForm>> getForms(int pageIndex) async {
    await _checkPage(pageIndex);
    final widgets =
        await document.pageAtIndex(pageIndex).getWidgets(strict: true);
    final space = (platform == CPDFReaderPlatform.ios ||
            platform == CPDFReaderPlatform.android)
        ? await document.getPageCoordinateSpace(pageIndex)
        : null;
    return widgets.map((widget) {
      final normalized = space == null
          ? widget
          : CPDFWidgetRegistry.fromJson({
              ...widget.toJson(),
              'rect': space.toViewRect(widget.rect).toJson(),
            });
      final rect = normalized.rect;
      if (![rect.left, rect.top, rect.right, rect.bottom]
              .every((v) => v.isFinite) ||
          rect.right < rect.left ||
          rect.bottom < rect.top) {
        throw const FormatException('Invalid widget rectangle.');
      }
      return CPDFDocumentForm(
          widget: normalized,
          isReadOnly: normalized.isReadOnly,
          isRequired: normalized.isRequired,
          rawType:
              widget is CPDFUnknownWidget ? widget.rawType : widget.type.name);
    }).toList();
  }

  @override
  Future<CPDFDocumentForm> updateFormValue(
      CPDFDocumentForm field, CPDFDocumentFormValue value) async {
    await _checkWrite(forms: true);
    Future<CPDFDocumentForm> find() async {
      final matches = (await getForms(field.widget.page))
          .where((v) =>
              v.widget.uuid == field.widget.uuid && v.rawType == field.rawType)
          .toList();
      if (matches.length != 1) {
        throw StateError('Field no longer exists.');
      }
      return matches.single;
    }

    final current = await find();
    if (current.isReadOnly == true) {
      throw CPDFReaderException(
          code: 'permission_denied',
          message: 'The current field is read-only.',
          stage: 'document',
          platform: platform);
    }
    final json = current.widget.toJson();
    final Map<String, dynamic> patch;
    switch (value) {
      case CPDFDocumentTextValue():
        patch = {'text': value.text};
      case CPDFDocumentCheckValue():
        patch = {'isChecked': value.checked};
      case CPDFDocumentChoiceValue():
        final options = json['options'];
        if (options is! List ||
            value.index < 0 ||
            value.index >= options.length) {
          throw ArgumentError(
              'Selection index is outside the available options.');
        }
        patch = {'selectItemAtIndex': value.index};
    }
    final widget = CPDFWidgetRegistry.fromJson({
      ...json,
      ...patch,
    });
    _requireSuccess(await document.updateWidget(widget, valueOnly: true),
        'updateFormValue');
    final result = await find();
    final refreshed = result.widget.toJson();
    if (result.isValueKnown != true ||
        (value is CPDFDocumentChoiceValue &&
            result.selectedIndex != value.index) ||
        patch.entries.any((entry) => refreshed[entry.key] != entry.value)) {
      throw StateError('Native SDK did not verify the requested field value.');
    }
    return result;
  }

  @override
  Future<List<CPDFOutline>> getOutlines() async {
    final root = await document.getOutlineRoot();
    // Native root is a synthetic container. Normalize depth to match Web's
    // zero-based top-level list without changing the legacy native model.
    CPDFOutline snapshot(CPDFOutline value, int depth) => CPDFOutline(
          uuid: value.uuid,
          tag: value.tag,
          title: value.title,
          level: depth,
          destination: value.destination,
          action: value.action,
          childList: value.childList
              .map((child) => snapshot(child, depth + 1))
              .toList(),
        );
    return root == null
        ? []
        : root.childList.map((value) => snapshot(value, 0)).toList();
  }
}
