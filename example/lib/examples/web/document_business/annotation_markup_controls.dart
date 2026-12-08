// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _MarkupControls on _WebDocumentBusinessExampleState {
  List<Widget> _markupControls() => [
        _heading('Markup'),
        _selector<String>(
            'Markup type',
            const [
              'Highlight',
              'Underline',
              'Strikeout',
              'Squiggly',
              'Two-line highlight'
            ],
            _newMarkupType,
            (v) => v,
            (v) => _updateUi(() => _newMarkupType = v!),
            numbered: false),
        _selector(
            'Page ${_pageIndex + 1} markup',
            _shapes.where((v) => v.annotation is CPDFMarkupAnnotation).toList(),
            _shape,
            (value) => '${value.rawType}: ${value.annotation.content}',
            (value) => _updateUi(() => _shape = value)),
        if (_newMarkupType == 'Highlight')
          _button('Create highlight', () async {
            final value = await _document.annotations.createHighlight(
                CPDFMarkupAnnotation(
                    type: CPDFAnnotationType.highlight,
                    page: _pageIndex,
                    content: 'M2 highlight ${++_annotationSequence}',
                    markedText: '',
                    rect: const CPDFRectF(
                        left: 80, top: 180, right: 220, bottom: 220),
                    color: const Color(0xFFFFFF00),
                    alpha: 128));
            _shapes.add(value);
            _shape = value;
            return 'Created highlight: ${value.annotation.uuid}';
          }, capability: CPDFDocumentOperation.createHighlight),
        if (_newMarkupType == 'Underline')
          _button('Create underline', () async {
            final value = await _document.annotations.createUnderline(
                CPDFMarkupAnnotation(
                    type: CPDFAnnotationType.underline,
                    page: _pageIndex,
                    content: 'M2 underline ${++_annotationSequence}',
                    markedText: '',
                    rect: const CPDFRectF(
                        left: 80, top: 180, right: 220, bottom: 220),
                    color: const Color(0xFFFFFF00),
                    alpha: 128));
            _shapes.add(value);
            _shape = value;
            return 'Created underline: ${value.annotation.uuid}';
          }, capability: CPDFDocumentOperation.createUnderline),
        if (_newMarkupType == 'Strikeout')
          _button('Create strikeout', () async {
            final value = await _document.annotations.createStrikeout(
                CPDFMarkupAnnotation(
                    type: CPDFAnnotationType.strikeout,
                    page: _pageIndex,
                    content: 'M2 strikeout ${++_annotationSequence}',
                    markedText: '',
                    rect: const CPDFRectF(
                        left: 80, top: 180, right: 220, bottom: 220),
                    color: const Color(0xFFFFFF00),
                    alpha: 128));
            _shapes.add(value);
            _shape = value;
            return 'Created strikeout: ${value.annotation.uuid}';
          }, capability: CPDFDocumentOperation.createStrikeout),
        if (_newMarkupType == 'Squiggly')
          _button('Create squiggly', () async {
            final value = await _document.annotations.createSquiggly(
                CPDFMarkupAnnotation(
                    type: CPDFAnnotationType.squiggly,
                    page: _pageIndex,
                    content: 'M2 squiggly ${++_annotationSequence}',
                    markedText: '',
                    rect: const CPDFRectF(
                        left: 80, top: 180, right: 220, bottom: 220),
                    color: const Color(0xFFFFFF00),
                    alpha: 128));
            _shapes.add(value);
            _shape = value;
            return 'Created squiggly: ${value.annotation.uuid}';
          }, capability: CPDFDocumentOperation.createSquiggly),
        const Text(
            'Rectangular text regions. Text selection and rotated text regions are not included.'),
        if (_newMarkupType == 'Two-line highlight')
          _button('Create two-line highlight', () async {
            final value = await _document.annotations.createHighlight(
                CPDFMarkupAnnotation(
                    type: CPDFAnnotationType.highlight,
                    page: _pageIndex,
                    markedText: '',
                    content: 'M2 two-line highlight ${++_annotationSequence}',
                    rect: const CPDFRectF(
                        left: 80, top: 180, right: 220, bottom: 260),
                    quadPoints: [
                      [80, 180],
                      [220, 180],
                      [80, 200],
                      [220, 200],
                      [80, 240],
                      [180, 240],
                      [80, 260],
                      [180, 260]
                    ],
                    color: const Color(0xFFFFFF00),
                    alpha: 128));
            _shapes.add(value);
            _shape = value;
            return 'Created two-line highlight: ${value.annotation.uuid}';
          }, capability: CPDFDocumentOperation.createHighlight),
        _button('Update markup style', () async {
          final index = _shapes.indexOf(_shape!);
          final updated = await _document.annotations.updateMarkupStyle(
              _shape!,
              const CPDFDocumentMarkupStyle(
                  color: Color(0xFFFF0000), alpha: 192));
          _shapes[index] = updated;
          _shape = updated;
          return 'Updated markup style: ${updated.annotation.content}';
        },
            enabled: _shape?.annotation is CPDFMarkupAnnotation,
            capability: CPDFDocumentOperation.updateMarkupStyle),
        _button('Delete markup', () async {
          await _document.annotations.delete(_shape!);
          _shapes.remove(_shape);
          _shape = null;
          return 'Deleted markup.';
        },
            enabled: _shape?.annotation is CPDFMarkupAnnotation,
            capability: CPDFDocumentOperation.deleteAnnotation),
      ];
}
