// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _ShapesControls on _WebDocumentBusinessExampleState {
  List<Widget> _shapesControls() => [
        _heading('Create shape'),
        _selector<String>(
            'Shape type',
            const ['Rectangle', 'Ellipse', 'Polygon', 'Ink', 'Line', 'Arrow'],
            _newShapeType,
            (value) => value,
            (value) => _updateUi(() => _newShapeType = value!),
            numbered: false),
        _selector(
            'Page ${_pageIndex + 1} shape',
            _shapes
                .where((v) =>
                    v.annotation is! CPDFLinkAnnotation &&
                    v.annotation is! CPDFMarkupAnnotation)
                .toList(),
            _shape,
            (value) => '${value.rawType}: ${value.annotation.content}',
            (value) => _updateUi(() => _shape = value)),
        if (_newShapeType == 'Rectangle')
          _button('Create rectangle', () async {
            final shape = await _document.annotations.createSquare(
                CPDFSquareAnnotation(
                    page: _pageIndex,
                    content:
                        'M2 rectangle ${DateTime.now().microsecondsSinceEpoch}',
                    rect: const CPDFRectF(
                        left: 50, top: 80, right: 150, bottom: 180),
                    borderColor: const Color(0xFFFF0000),
                    fillColor: const Color(0xFF00FF00),
                    borderWidth: 3,
                    borderAlpha: 128,
                    fillAlpha: 64));
            _shapes.add(shape);
            _shape = shape;
            return 'Created rectangle: ${shape.annotation.uuid}';
          }, capability: CPDFDocumentOperation.createSquare),
        if (_newShapeType == 'Ellipse')
          _button('Create ellipse', () async {
            final shape = await _document.annotations.createCircle(
                CPDFCircleAnnotation(
                    page: _pageIndex,
                    content:
                        'M2 ellipse ${DateTime.now().microsecondsSinceEpoch}',
                    rect: const CPDFRectF(
                        left: 200, top: 80, right: 300, bottom: 180),
                    borderColor: const Color(0xFF0000FF),
                    fillColor: const Color(0xFFFFFF00),
                    borderWidth: 3,
                    borderAlpha: 128,
                    fillAlpha: 64));
            _shapes.add(shape);
            _shape = shape;
            return 'Created ellipse: ${shape.annotation.uuid}';
          }, capability: CPDFDocumentOperation.createCircle),
        if (_newShapeType == 'Polygon')
          _button('Create polygon', () async {
            final value = await _document.annotations.createPolygon(
                CPDFPolygonAnnotation(
                    page: _pageIndex,
                    rect: const CPDFRectF(
                        left: 80, top: 180, right: 180, bottom: 260),
                    vertices: [
                      [80, 180],
                      [180, 180],
                      [130, 260]
                    ],
                    borderColor: Colors.red,
                    borderWidth: 3,
                    borderAlpha: 127.5,
                    fillColor: Colors.yellow,
                    fillAlpha: 63.75,
                    content: 'M2 polygon ${++_annotationSequence}'));
            _shapes.add(value);
            _shape = value;
            return 'Created polygon. PDF saving may change RGB channels by one level.';
          }, capability: CPDFDocumentOperation.createPolygon),
        if (_newShapeType == 'Ink')
          _button('Create ink', () async {
            final value = await _document.annotations.createInk(
                CPDFInkAnnotation(
                    page: _pageIndex,
                    content: 'M2 ink ${++_annotationSequence}',
                    rect: const CPDFRectF(
                        left: 80, top: 180, right: 180, bottom: 260),
                    color: const Color(0xFFFF0000),
                    alpha: 128,
                    borderWidth: 3,
                    inkPath: [
                  [
                    [80, 180],
                    [120, 220],
                    [160, 180]
                  ],
                  [
                    [90, 240],
                    [180, 260]
                  ]
                ]));
            _shapes.add(value);
            _shape = value;
            return 'Created ink: ${value.annotation.uuid}';
          }, capability: CPDFDocumentOperation.createInk),
        if (_newShapeType == 'Line')
          _button('Create line', () async {
            final line = await _document.annotations.createLine(
                CPDFLineAnnotation(
                    type: CPDFAnnotationType.line,
                    page: _pageIndex,
                    uuid: '',
                    content: 'M2 line ${++_annotationSequence}',
                    rect: const CPDFRectF(
                        left: 80, top: 180, right: 220, bottom: 240),
                    points: [
                      [80, 240],
                      [220, 180]
                    ],
                    borderWidth: 2,
                    borderColor: const Color(0xFF336699),
                    fillColor: const Color(0xFF000000),
                    fillAlpha: 0));
            _shapes.add(line);
            _shape = line;
            return 'Created line: ${line.annotation.uuid}';
          }, capability: CPDFDocumentOperation.createLine),
        if (_newShapeType == 'Arrow')
          _button('Create arrow', () async {
            final line = await _document.annotations.createArrow(
                CPDFLineAnnotation(
                    type: CPDFAnnotationType.arrow,
                    page: _pageIndex,
                    uuid: '',
                    content: 'M2 arrow ${++_annotationSequence}',
                    rect: const CPDFRectF(
                        left: 80, top: 180, right: 220, bottom: 240),
                    points: [
                      [80, 240],
                      [220, 180]
                    ],
                    borderWidth: 2,
                    borderColor: const Color(0xFF336699),
                    fillColor: const Color(0xFF000000),
                    lineTailType: CPDFLineType.closedArrow,
                    fillAlpha: 0));
            _shapes.add(line);
            _shape = line;
            return 'Created arrow: ${line.annotation.uuid}';
          }, capability: CPDFDocumentOperation.createArrow),
        if (_shape?.annotation is CPDFLineAnnotation)
          const Text('Line geometry editing is not available in this example.'),
        if (_shape?.annotation is CPDFPolygonAnnotation)
          _button('Update polygon style', () async {
            final index = _shapes.indexOf(_shape!);
            final updated = await _document.annotations.updatePolygonStyle(
                _shape!,
                const CPDFDocumentShapeStyle(
                    borderColor: Color(0xFF0000FF),
                    fillColor: Color(0xFF00FF00),
                    borderWidth: 5,
                    borderAlpha: 191.25,
                    fillAlpha: 127.5));
            _shapes[index] = updated;
            _shape = updated;
            return 'Updated polygon appearance: ${updated.annotation.content}';
          },
              enabled: _shape?.annotation is CPDFPolygonAnnotation,
              capability: CPDFDocumentOperation.updatePolygonStyle),
        if (_shape?.annotation is CPDFInkAnnotation)
          _button('Update ink stroke', () async {
            final index = _shapes.indexOf(_shape!);
            final updated = await _document.annotations.updateInkStyle(
                _shape!,
                const CPDFDocumentInkStyle(
                    color: Color(0xFF0000FF), width: 5, alpha: 192));
            _shapes[index] = updated;
            _shape = updated;
            return 'Updated ink stroke: ${updated.annotation.content}';
          },
              enabled: _shape?.annotation is CPDFInkAnnotation,
              capability: CPDFDocumentOperation.updateInkStyle),
        if (_shape?.annotation is CPDFLineAnnotation)
          _button('Update line stroke', () async {
            final index = _shapes.indexOf(_shape!);
            final updated = await _document.annotations.updateLineStyle(
                _shape!,
                const CPDFDocumentLineStyle(
                    color: Color(0xFF0000FF), width: 5, alpha: 192));
            _shapes[index] = updated;
            _shape = updated;
            return 'Updated line stroke: ${updated.annotation.content}';
          },
              enabled: _shape?.annotation is CPDFLineAnnotation,
              capability: CPDFDocumentOperation.updateLineStyle),
        if (_shape?.annotation is CPDFSquareAnnotation ||
            _shape?.annotation is CPDFCircleAnnotation)
          _button('Update shape style', () async {
            final index = _shapes.indexOf(_shape!);
            final updated = await _document.annotations.updateShapeStyle(
                _shape!,
                const CPDFDocumentShapeStyle(
                    borderColor: Color(0xFF0000FF),
                    fillColor: Color(0xFFFFFF00),
                    borderWidth: 5,
                    borderAlpha: 192,
                    fillAlpha: 128));
            _shapes[index] = updated;
            _shape = updated;
            return 'Updated shape appearance: ${updated.annotation.content}';
          },
              enabled: _shape?.annotation is CPDFSquareAnnotation ||
                  _shape?.annotation is CPDFCircleAnnotation,
              capability: CPDFDocumentOperation.updateShapeStyle),
        _button('Delete shape', () async {
          await _document.annotations.delete(_shape!);
          _shapes.remove(_shape);
          _shape = null;
          return 'Deleted shape.';
        },
            enabled: _shape != null,
            capability: CPDFDocumentOperation.deleteAnnotation),
      ];
}
