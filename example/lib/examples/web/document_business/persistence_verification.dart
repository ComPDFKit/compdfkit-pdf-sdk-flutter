// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _PersistenceVerification on _WebDocumentBusinessExampleState {
  Future<String> _reopen() async {
    final old = _document;
    final selectedOutlineLabel = _outline?.label;
    final outlinesBefore = widget.kind == WebDocumentBusinessKind.outlines
        ? captureWebOutlinePersistence(await _document.getOutlines())
        : null;
    final formsBefore = widget.kind == WebDocumentBusinessKind.forms
        ? captureWebFormPersistence(await _readForms())
        : null;
    final fieldName = _field?.widget.title;
    final fieldPage = _field?.widget.page;
    final noteId = _note?.annotation.uuid;
    final content = _note?.annotation.content;
    final replyId = _reply?.id;
    final replyContent = _reply?.content;
    final selectedShape = _shape;
    final selectedFreeText = _freeText;
    final shapes = List<CPDFDocumentAnnotation>.of(_shapes);
    final freeTexts = List<CPDFDocumentAnnotation>.of(_freeTexts);
    final bytes = await old.exportPdf().whenComplete(() {
      if (!old.isCurrent) {
        _clearObjectHandles();
        _outlines.clear();
        _outlinesRead = false;
        _outline = null;
      }
    });
    // Export failure retains selection. A replacement attempt expires handles;
    // stage all restored objects before making any selection usable again.
    _clearObjectHandles();
    _outlines.clear();
    _outlinesRead = false;
    _outline = null;
    await _web!.loadDocument(
        CPDFWebDocumentSource.bytes(bytes, fileName: 'm2-export.pdf'));
    await _reader!.setCurrentPageIndex(_pageIndex);
    if (old.isCurrent) {
      throw StateError('Old document session did not expire.');
    }
    if (formsBefore != null) {
      final restoredFields = await _readForms();
      verifyWebFormPersistence(
          formsBefore, captureWebFormPersistence(restoredFields));
      _fields.addAll(restoredFields);
      _formsRead = true;
      final matchingFields = restoredFields
          .where((field) =>
              field.widget.title == fieldName && field.widget.page == fieldPage)
          .toList();
      if (matchingFields.length == 1) {
        _selectField(matchingFields.single);
      }
    }
    List<CPDFOutline>? restoredOutlines;
    if (outlinesBefore != null) {
      restoredOutlines = await _document.getOutlines();
      verifyWebOutlinePersistence(
          outlinesBefore, captureWebOutlinePersistence(restoredOutlines));
    }
    CPDFDocumentAnnotation? restoredNote;
    CPDFDocumentReply? restoredReply;
    CPDFDocumentAnnotation? restoredShape;
    CPDFDocumentAnnotation? restoredFreeText;
    final restoredReplies = <CPDFDocumentReply>[];
    final restoredShapes = <CPDFDocumentAnnotation>[];
    final restoredFreeTexts = <CPDFDocumentAnnotation>[];
    final values = content != null || shapes.isNotEmpty || freeTexts.isNotEmpty
        ? await _document.annotations.getPage(_pageIndex)
        : const <CPDFDocumentAnnotation>[];
    if (content != null) {
      final matches = values
          .where((value) =>
              value.annotation.uuid == noteId &&
              value.annotation.content == content)
          .toList();
      if (matches.length != 1) {
        throw StateError('Saved note did not survive reopening.');
      }
      restoredNote = matches.single;
    }
    if (replyContent != null && restoredNote != null) {
      restoredReplies
          .addAll(await _document.annotations.getReplies(restoredNote));
      final matches = restoredReplies
          .where(
              (value) => value.id == replyId && value.content == replyContent)
          .toList();
      if (matches.length != 1) {
        throw StateError('Saved reply did not survive reopening.');
      }
      restoredReply = matches.single;
    }
    bool savedRgbMatches(Color a, Color b) {
      final x = a.toARGB32();
      final y = b.toARGB32();
      return [0, 8, 16].every(
          (shift) => (((x >> shift) & 255) - ((y >> shift) & 255)).abs() <= 1);
    }

    for (final shape in [...shapes, ...freeTexts]) {
      final matches = values
          .where((value) =>
              value.rawType == shape.rawType &&
              value.annotation.uuid == shape.annotation.uuid &&
              value.annotation.content == shape.annotation.content)
          .toList();
      final line = shape.annotation;
      final restored = matches.length == 1 ? matches.single.annotation : null;
      final geometryMatches = line is CPDFPolygonAnnotation
          ? restored is CPDFPolygonAnnotation &&
              restored.vertices.toString() == line.vertices.toString() &&
              savedRgbMatches(restored.borderColor, line.borderColor) &&
              restored.borderWidth == line.borderWidth &&
              (restored.borderAlpha - line.borderAlpha).abs() < 0.01 &&
              savedRgbMatches(restored.fillColor, line.fillColor) &&
              (restored.fillAlpha - line.fillAlpha).abs() < 0.01
          : line is CPDFInkAnnotation
              ? restored is CPDFInkAnnotation &&
                  restored.inkPath.toString() == line.inkPath.toString() &&
                  restored.color == line.color &&
                  restored.borderWidth == line.borderWidth &&
                  (restored.alpha -
                              (line.alpha / 255 * 100).round() / 100 * 255)
                          .abs() <
                      0.01
              : line is CPDFLineAnnotation
                  ? restored is CPDFLineAnnotation &&
                      restored.points.toString() == line.points.toString() &&
                      restored.lineHeadType == line.lineHeadType &&
                      restored.lineTailType == line.lineTailType
                  : restored?.rect.toJson().toString() ==
                          shape.annotation.rect.toJson().toString() &&
                      (line is! CPDFLinkAnnotation ||
                          (restored is CPDFLinkAnnotation &&
                              restored.action?.toJson().toString() ==
                                  line.action?.toJson().toString())) &&
                      (line is! CPDFMarkupAnnotation ||
                          (restored is CPDFMarkupAnnotation &&
                              restored.quadPoints.toString() ==
                                  line.quadPoints.toString() &&
                              (restored.alpha - line.alpha).abs() < 0.01));
      if (matches.length != 1 || !geometryMatches) {
        throw StateError('Saved shape did not survive reopening.');
      }
      if (shape.rawType == 'freetext') {
        restoredFreeTexts.add(matches.single);
        if (identical(shape, selectedFreeText)) {
          restoredFreeText = matches.single;
        }
      } else {
        restoredShapes.add(matches.single);
        if (identical(shape, selectedShape)) {
          restoredShape = matches.single;
        }
      }
    }
    if (restoredOutlines != null) {
      _outlinesRead = true;
      _replaceOutlines(restoredOutlines, selectedLabel: selectedOutlineLabel);
    }
    _note = restoredNote;
    if (restoredNote != null) {
      _notes.add(restoredNote);
    }
    _reply = restoredReply;
    _replies.addAll(restoredReplies);
    _shape = restoredShape;
    _shapes.addAll(restoredShapes);
    _freeText = restoredFreeText;
    _freeTexts.addAll(restoredFreeTexts);
    final inkPrecision = shapes.any((v) => v.annotation is CPDFInkAnnotation)
        ? ' Ink opacity is stored by the SDK to two decimal places.'
        : '';
    return 'Exported ${bytes.length} bytes and reopened.${outlinesBefore == null ? '' : ' Outline snapshot verified; unavailable targets, modes and zoom remain unverified.'}${formsBefore == null ? '' : ' ${formsBefore.length} form snapshots verified; unavailable values remain unverified.'}$inkPrecision Old session expired.${content == null ? '' : ' Note persisted.'}${shapes.where((v) => v.annotation is! CPDFLinkAnnotation && v.annotation is! CPDFMarkupAnnotation).isEmpty ? '' : ' ${shapes.where((v) => v.annotation is! CPDFLinkAnnotation && v.annotation is! CPDFMarkupAnnotation).length} shapes persisted.'}${shapes.where((v) => v.annotation is CPDFLinkAnnotation).isEmpty ? '' : ' ${shapes.where((v) => v.annotation is CPDFLinkAnnotation).length} links persisted.'}${shapes.where((v) => v.annotation is CPDFMarkupAnnotation).isEmpty ? '' : ' ${shapes.where((v) => v.annotation is CPDFMarkupAnnotation).length} markup annotations persisted.'}${replyContent == null ? '' : ' Reply persisted.'}${freeTexts.isEmpty ? '' : ' Free text persisted.'}';
  }
}
