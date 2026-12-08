// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _FreetextControls on _WebDocumentBusinessExampleState {
  List<Widget> _freeTextControls() => [
        _heading('Free text'),
        _contentsInput('Free text contents', _freeTextContents),
        _selector(
            'Page ${_pageIndex + 1} free text',
            _freeTexts,
            _freeText,
            (value) => value.annotation.content.isEmpty
                ? 'Untitled free text'
                : value.annotation.content,
            (value) => _updateUi(() {
                  _freeText = value;
                  if (value != null) {
                    _freeTextContents.text = value.annotation.content;
                  }
                })),
        _button('Create free text', () async {
          // Separate the first sample objects so their text remains legible.
          final left = 80.0 + (_freeTexts.length % 2) * 240;
          final top = 40.0 + (_freeTexts.length ~/ 2) * 72;
          final value = await _document.annotations.createFreeText(
              CPDFFreeTextAnnotation(
                  title: '',
                  page: _pageIndex,
                  uuid: '',
                  content: _freeTextContents.text,
                  rect: CPDFRectF(
                      left: left,
                      top: top,
                      right: left + 220,
                      bottom: top + 60),
                  textAttribute: CPDFTextAttribute(
                      color: const Color(0xFF0000FF),
                      // The manifest loads this font before mixed-script creation.
                      familyName: 'DroidSansFallbackFull',
                      styleName: 'Regular',
                      fontSize: 18),
                  alignment: CPDFAlignment.center,
                  alpha: 255));
          _freeTexts.add(value);
          _freeText = value;
          return 'Created free text: ${value.annotation.uuid}';
        }, capability: CPDFDocumentOperation.createFreeText),
        _button('Update free text', () async {
          final index = _freeTexts.indexOf(_freeText!);
          _freeText = await _document.annotations
              .updateContent(_freeText!, _freeTextContents.text);
          _freeTexts[index] = _freeText!;
          return 'Updated free text contents.';
        },
            enabled: _freeText != null,
            capability: CPDFDocumentOperation.updateAnnotationContent),
        _button('Delete free text', () async {
          await _document.annotations.delete(_freeText!);
          _freeTexts.remove(_freeText);
          _freeText = null;
          return 'Deleted free text.';
        },
            enabled: _freeText != null,
            capability: CPDFDocumentOperation.deleteAnnotation),
      ];
}
