// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _BusinessUsage on _WebDocumentBusinessExampleState {
  List<String> get _taskApis => [
        'annotations.getPage',
        ...switch (_tools) {
          _AnnotationTools.notes => [
              'annotations.createNote',
              'annotations.updateContent'
            ],
          _AnnotationTools.freeText => [
              'annotations.createFreeText',
              'annotations.updateContent'
            ],
          _AnnotationTools.shapes => switch (_newShapeType) {
              'Rectangle' => [
                  'annotations.createSquare',
                  'annotations.updateShapeStyle'
                ],
              'Ellipse' => [
                  'annotations.createCircle',
                  'annotations.updateShapeStyle'
                ],
              'Line' => [
                  'annotations.createLine',
                  'annotations.updateLineStyle'
                ],
              'Arrow' => [
                  'annotations.createArrow',
                  'annotations.updateLineStyle'
                ],
              'Ink' => ['annotations.createInk', 'annotations.updateInkStyle'],
              _ => [
                  'annotations.createPolygon',
                  'annotations.updatePolygonStyle'
                ],
            },
          _AnnotationTools.links => [
              _newLinkType == 'Last page'
                  ? 'annotations.createPageLink'
                  : 'annotations.createUriLink'
            ],
          _AnnotationTools.markup => [
              'annotations.create${_newMarkupType == 'Two-line highlight' ? 'Highlight' : _newMarkupType}',
              'annotations.updateMarkupStyle'
            ],
          _AnnotationTools.replies => [
              'annotations.getReplies',
              'annotations.addReply',
              'annotations.updateReply',
              'annotations.deleteReply',
              'annotations.getReviewState',
              'annotations.setReviewState',
              'annotations.getMarkState',
              'annotations.setMarkState'
            ],
        },
        if (_tools != _AnnotationTools.replies) 'annotations.delete',
        'exportPdf',
      ];

  String _literal(String text) => jsonEncode(text).replaceAll(r'$', r'\$');

  String get _usageCode {
    const prefix =
        '// Use a ready CPDFReaderController and its current document.\n'
        'final document = reader.document;\n\n';
    if (widget.kind == WebDocumentBusinessKind.forms) {
      final field = _field;
      if (field == null) {
        return '${prefix}final fields = await document.forms.getPage(pageIndex);\n'
            '// Select a supported field from this current session.';
      }
      final (model, value) = switch (field.widget) {
        CPDFTextWidget() => (
            'CPDFTextWidget',
            'CPDFDocumentFormValue.text(${_literal(_fieldValue.text)})'
          ),
        CPDFCheckBoxWidget() => (
            'CPDFCheckBoxWidget',
            'CPDFDocumentFormValue.checked(${_checkedValue ?? true})'
          ),
        CPDFRadioButtonWidget() => (
            'CPDFRadioButtonWidget',
            'CPDFDocumentFormValue.checked(${_checkedValue ?? true})'
          ),
        CPDFComboBoxWidget() => (
            'CPDFComboBoxWidget',
            'CPDFDocumentFormValue.selection(${_choiceIndex ?? 0})'
          ),
        CPDFListBoxWidget() => (
            'CPDFListBoxWidget',
            'CPDFDocumentFormValue.selection(${_choiceIndex ?? 0})'
          ),
        _ => ('CPDFWidget', ''),
      };
      if (value.isEmpty) {
        return '$prefix// This field type has no editable value in this example.\n'
            'final fields = await document.forms.getPage(${field.widget.page});';
      }
      return '${prefix}final fields = await document.forms.getPage(${field.widget.page});\n'
          'final matches = fields.where((field) =>\n'
          '  field.widget is $model && field.widget.title == ${_literal(field.widget.title)}).toList();\n'
          "if (matches.length != 1) { throw StateError('Expected one matching field.'); }\n"
          '// Use an explicit requested value; unknown reads are not default values.\n'
          'final updated = await document.forms.updateValue(matches.single, $value);';
    }
    if (widget.kind == WebDocumentBusinessKind.xfdf) {
      return prefix +
          (_importingXfdf
              ? '// xfdfText comes from the file or text editor.\n'
                  'await document.xfdf.import(xfdfText, forms: false);\n'
                  '// After dispatched imports (including failure), query fresh handles.\n'
                  'final annotations = await document.annotations.getPage(pageIndex);'
              : 'final annotationXfdf = await document.xfdf.export(forms: false);');
    }
    if (widget.kind == WebDocumentBusinessKind.outlines) {
      final entry = _outline;
      if (entry == null) {
        return '${prefix}final outlines = await document.getOutlines();\n'
            '// Select an outline entry with a valid page destination.';
      }
      final path =
          entry.label.split(' ').first.split('.').map(int.parse).toList();
      var target = 'outlines[${path.first - 1}]';
      for (final index in path.skip(1)) {
        target += '.childList[${index - 1}]';
      }
      return '${prefix}final outlines = await document.getOutlines();\n'
          'final target = $target;\n'
          'final page = target.destination?.pageIndex ??\n'
          '    (target.action is CPDFGoToAction ? (target.action as CPDFGoToAction).pageIndex : null);\n'
          'if (page != null && page >= 0 && page < await reader.getPageCount()) {\n'
          '  await reader.setCurrentPageIndex(page);\n}\n'
          '// Page navigation does not apply position or zoom.';
    }
    return prefix +
        switch (_tools) {
          _AnnotationTools.notes => widget.kind.example.code,
          _AnnotationTools.shapes => _shapeUsage,
          _AnnotationTools.markup => _markupUsage,
          _AnnotationTools.links => _linkUsage,
          _AnnotationTools.freeText =>
            "final freeText = await document.annotations.createFreeText(\n"
                "  CPDFFreeTextAnnotation(page: pageIndex, uuid: '',\n"
                "    content: 'Free text',\n"
                "    textAttribute: CPDFTextAttribute(color: Colors.blue, familyName: 'DroidSansFallbackFull', styleName: 'Regular', fontSize: 18),\n"
                "    rect: const CPDFRectF(left: 80, top: 40, right: 300, bottom: 100)),\n);\n"
                "final updated = await document.annotations.updateContent(freeText, 'Updated free text');",
          _AnnotationTools.replies =>
            'final notes = (await document.annotations.getPage(pageIndex))\n'
                '    .where((item) => item.annotation is CPDFNoteAnnotation).toList();\n'
                "if (notes.isEmpty) { throw StateError('Create a note first.'); }\n"
                'final note = notes.first;\n'
                "final reply = await document.annotations.addReply(note, 'Review comment', author: 'Reviewer');\n"
                'final replies = await document.annotations.getReplies(note);\n'
                '// Optional review workflow, independent from plain comments:\n'
                'await document.annotations.setReviewState(note, CPDFAnnotationReviewState.${_reviewState.name});\n'
                'final actualState = await document.annotations.getReviewState(note);\n'
                'await document.annotations.setMarkState(note, CPDFAnnotationMarkState.${_markState.name});',
        };
  }

  String get _linkUsage {
    final pageLink = _newLinkType == 'Last page';
    return '${pageLink ? 'final pageCount = await reader.getPageCount();\n' : ''}'
        'final link = await document.annotations.${pageLink ? 'createPageLink' : 'createUriLink'}(\n'
        '  CPDFLinkAnnotation(page: pageIndex,\n'
        '    rect: const CPDFRectF(left: 80, top: ${pageLink ? 240 : 180}, right: 220, bottom: ${pageLink ? 280 : 220}),\n'
        "    action: ${pageLink ? 'CPDFGoToAction(pageIndex: pageCount - 1)' : "CPDFUriAction(uri: 'https://example.com')"}),\n);";
  }

  String get _shapeUsage => switch (_newShapeType) {
        'Rectangle' ||
        'Ellipse' =>
          'final shape = await document.annotations.${_newShapeType == 'Rectangle' ? 'createSquare' : 'createCircle'}(\n'
              '  ${_newShapeType == 'Rectangle' ? 'CPDFSquareAnnotation' : 'CPDFCircleAnnotation'}(page: pageIndex, borderColor: Colors.red, fillColor: Colors.green,\n'
              '    rect: const CPDFRectF(left: 50, top: 80, right: 150, bottom: 180)),\n);\n'
              'final updated = await document.annotations.updateShapeStyle(shape,\n'
              '  const CPDFDocumentShapeStyle(borderColor: Colors.blue, fillColor: Colors.yellow, borderWidth: 5));',
        'Line' ||
        'Arrow' =>
          'final line = await document.annotations.${_newShapeType == 'Arrow' ? 'createArrow' : 'createLine'}(\n'
              '  CPDFLineAnnotation(type: CPDFAnnotationType.${_newShapeType == 'Arrow' ? 'arrow' : 'line'}, page: pageIndex, uuid: \'\',\n'
              '    rect: const CPDFRectF(left: 80, top: 180, right: 220, bottom: 240),\n'
              '    points: [[80, 240], [220, 180]], borderWidth: 2, borderColor: const Color(0xFF336699),\n'
              '    fillColor: Colors.black, fillAlpha: 0,${_newShapeType == 'Arrow' ? '\n    lineTailType: CPDFLineType.closedArrow,' : ''}),\n);\n'
              'final updated = await document.annotations.updateLineStyle(line,\n'
              '  const CPDFDocumentLineStyle(color: Colors.blue, width: 5, alpha: 192));',
        'Ink' => 'final ink = await document.annotations.createInk(CPDFInkAnnotation(\n'
            '  page: pageIndex, color: Colors.red, borderWidth: 3, alpha: 128,\n'
            '  rect: const CPDFRectF(left: 80, top: 180, right: 180, bottom: 260),\n'
            '  inkPath: [[[80, 180], [120, 220], [160, 180]], [[90, 240], [180, 260]]],\n));\n'
            'final updated = await document.annotations.updateInkStyle(ink,\n'
            '  const CPDFDocumentInkStyle(color: Colors.blue, width: 5, alpha: 192));',
        'Polygon' =>
          'final polygon = await document.annotations.createPolygon(CPDFPolygonAnnotation(\n'
              '  page: pageIndex, borderColor: Colors.red, borderWidth: 3, fillColor: Colors.yellow,\n'
              '  rect: const CPDFRectF(left: 80, top: 180, right: 180, bottom: 260),\n'
              '  vertices: [[80, 180], [180, 180], [130, 260]],\n));\n'
              'final updated = await document.annotations.updatePolygonStyle(polygon,\n'
              '  const CPDFDocumentShapeStyle(borderColor: Colors.blue, fillColor: Colors.green, borderWidth: 5));',
        _ => throw StateError('Unknown shape task.'),
      };

  String get _markupUsage {
    final multi = _newMarkupType == 'Two-line highlight';
    final type = multi ? 'highlight' : _newMarkupType.toLowerCase();
    final method = switch (type) {
      'highlight' => 'createHighlight',
      'underline' => 'createUnderline',
      'strikeout' => 'createStrikeout',
      'squiggly' => 'createSquiggly',
      _ => throw StateError('Unknown markup task.'),
    };
    return 'final markup = await document.annotations.$method(\n'
        '  CPDFMarkupAnnotation(type: CPDFAnnotationType.$type, page: pageIndex,\n'
        "    content: '', markedText: '', color: Colors.yellow, alpha: 128,\n"
        '    rect: const CPDFRectF(left: 80, top: 180, right: 220, bottom: ${multi ? 260 : 220}),${multi ? '\n    quadPoints: [[80, 180], [220, 180], [80, 200], [220, 200], [80, 240], [180, 240], [80, 260], [180, 260]],' : ''}),\n);\n'
        'final updated = await document.annotations.updateMarkupStyle(markup,\n'
        '  const CPDFDocumentMarkupStyle(color: Colors.red, alpha: 192));';
  }
}
