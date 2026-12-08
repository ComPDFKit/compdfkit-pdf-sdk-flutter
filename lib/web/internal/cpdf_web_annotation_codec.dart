// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import '../../annotation/cpdf_annotation_registry.dart';
import '../../annotation/cpdf_unknown_annotation.dart';
import '../../document/action/cpdf_goto_action.dart';
import '../../document/action/cpdf_uri_action.dart';
import '../../document/cpdf_document_session.dart';

/// Maps WebViewer's unrotated page coordinates to the public visible-page
/// coordinates used by Flutter's annotation models.
final class CPDFWebPageGeometry {
  const CPDFWebPageGeometry(this.width, this.height, this.rotation);

  final double width;
  final double height;
  final int rotation;

  (double, double) fromSdk(double x, double y) => switch (rotation) {
        90 => (height - y, x),
        180 => (width - x, height - y),
        270 => (y, width - x),
        _ => (x, y),
      };

  (double, double) toSdk(double x, double y) => switch (rotation) {
        90 => (y, height - x),
        180 => (width - x, height - y),
        270 => (width - y, x),
        _ => (x, y),
      };

  Map<String, double> fromSdkRect(double x, double y, double w, double h) {
    final points = [
      fromSdk(x, y),
      fromSdk(x + w, y),
      fromSdk(x, y + h),
      fromSdk(x + w, y + h),
    ];
    final xs = points.map((p) => p.$1).toList();
    final ys = points.map((p) => p.$2).toList();
    return {
      'left': xs.reduce((a, b) => a < b ? a : b),
      'top': ys.reduce((a, b) => a < b ? a : b),
      'right': xs.reduce((a, b) => a > b ? a : b),
      'bottom': ys.reduce((a, b) => a > b ? a : b),
    };
  }

  Map<String, double> toSdkRect(Map rect) {
    final left = (rect['left'] as num).toDouble();
    final top = (rect['top'] as num).toDouble();
    final right = (rect['right'] as num).toDouble();
    final bottom = (rect['bottom'] as num).toDouble();
    final points = [
      toSdk(left, top),
      toSdk(right, top),
      toSdk(left, bottom),
      toSdk(right, bottom),
    ];
    final xs = points.map((p) => p.$1).toList();
    final ys = points.map((p) => p.$2).toList();
    return {
      'left': xs.reduce((a, b) => a < b ? a : b),
      'top': ys.reduce((a, b) => a < b ? a : b),
      'right': xs.reduce((a, b) => a > b ? a : b),
      'bottom': ys.reduce((a, b) => a > b ? a : b),
    };
  }
}

/// Internal read-only conversion of serialized WebViewer annotation data.
///
/// SDK dispatch, permissions, session queues and SDK object bindings belong to
/// the backend. Read-only accessors retain lazy date/page/array reads in their
/// existing order, including iframe-realm handling and error classification.
/// This module is not exported by the public SDK entrypoints.
final class CPDFWebAnnotationCodec {
  /// Creates a codec that borrows the backend's lazy SDK readers.
  ///
  /// [readDate] converts a serialized SDK date, [readPageCount] resolves the
  /// current page total for bounds checks, and [readArray] reads a JS array-like
  /// with the message used for format failures.
  CPDFWebAnnotationCodec({
    required Future<JSAny?> Function(JSObject) readDate,
    required Future<int> Function() readPageCount,
    required List<JSAny?> Function(JSAny?, String) readArray,
    Future<CPDFWebPageGeometry?> Function(int pageIndex)? readPageGeometry,
  })  : _readDate = readDate,
        _readPageCount = readPageCount,
        _readArray = readArray,
        _readPageGeometry = readPageGeometry;

  final Future<JSAny?> Function(JSObject) _readDate;
  final Future<int> Function() _readPageCount;
  final List<JSAny?> Function(JSAny?, String) _readArray;
  final Future<CPDFWebPageGeometry?> Function(int pageIndex)? _readPageGeometry;

  bool _function(JSObject target, String name) =>
      target.getProperty<JSAny?>(name.toJS)?.typeofEquals('function') ?? false;

  /// Normalizes a serialized SDK color to `#RRGGBB` or `#AARRGGBB`.
  ///
  /// `null` yields [fallback], and the literal `'transparent'` becomes
  /// `#00000000`. Throws [FormatException] for other non-string values.
  static String sdkColor(Object? value, [String fallback = '#000000']) {
    if (value == null) {
      return fallback;
    }
    if (value == 'transparent') {
      return '#00000000';
    }
    if (value is! String) {
      throw const FormatException('Invalid SDK color.');
    }
    return value;
  }

  /// Reads an integral SDK number, or `null` when [value] is not one.
  ///
  /// JavaScript numbers arrive as doubles under Wasm, so fractional, non-finite
  /// and unsafe (> 2^53) values are rejected instead of being truncated.
  static int? sdkInteger(Object? value) {
    // JS numbers dartify to double under Wasm, including page/index values.
    if (value is! num ||
        !value.isFinite ||
        value.abs() > 9007199254740991 ||
        value != value.truncateToDouble()) {
      return null;
    }
    return value.toInt();
  }

  /// Decodes one serialized WebViewer annotation into a detached snapshot.
  ///
  /// [value] must be a serialized annotation object; [readIdentity] supplies the
  /// session-issued identity, and [lineStyle] overrides the line-dash style when
  /// the public XFDF export is the only source that retains it. Throws
  /// [FormatException] for missing or malformed fields.
  Future<CPDFDocumentAnnotation> decode(
    JSAny? value, {
    required String Function() readIdentity,
    web.Element? lineStyle,
  }) async {
    if (value == null || !value.typeofEquals('object')) {
      throw const FormatException('Expected a WebViewer annotation instance.');
    }
    final item = value as JSObject;
    JSAny? raw(String key) => item.getProperty<JSAny?>(key.toJS);
    Object? property(String key) => raw(key)?.dartify();
    Object? call(String method) =>
        item.callMethod<JSAny?>(method.toJS)?.dartify();
    String? color(String key) {
      final c = raw(key);
      if (c == null) return null;
      if (!c.typeofEquals('object')) throw FormatException('Invalid $key.');
      return (c as JSObject).callMethod<JSString>('toHexString'.toJS).toDart;
    }

    double? component(String key, String name) {
      final c = raw(key);
      if (c == null) return null;
      final v = (c as JSObject).getProperty<JSAny?>(name.toJS)?.dartify();
      return v is num ? v.toDouble() : null;
    }

    final type = property('elementName');
    final pageNumber = sdkInteger(property('PageNumber'));
    if (pageNumber == null ||
        pageNumber < 1 ||
        pageNumber > await _readPageCount()) {
      throw const FormatException('Invalid annotation PageNumber.');
    }
    final x = property('X'),
        y = property('Y'),
        w = property('Width'),
        h = property('Height');
    if ([x, y, w, h].any((n) => n is! num || !n.isFinite)) {
      throw const FormatException('Invalid annotation bounds.');
    }
    final geometry = _readPageGeometry == null
        ? null
        : await _readPageGeometry(pageNumber - 1);
    final sdkRect = geometry?.fromSdkRect(
      (x as num).toDouble(),
      (y as num).toDouble(),
      (w as num).toDouble(),
      (h as num).toDouble(),
    );
    final map = <String, Object?>{
      'type': type,
      'pageIndex': pageNumber - 1,
      'rect': sdkRect ??
          {
            'left': x,
            'top': y,
            'right': (x as num) + (w as num),
            'bottom': (y as num) + (h as num)
          },
      'author': property('Author'),
      'contents': call('getContents'),
      'color': color(type == 'freetext' ? 'TextColor' : 'StrokeColor'),
      'borderColor': color('StrokeColor'),
      'fillColor': color('FillColor') ?? 'transparent',
      'opacity': property('Opacity'),
      'fillTransparency': component('FillColor', 'A'),
      'borderWidth': property('StrokeThickness'),
      'borderStyle': property('Style') ?? 'solid',
      'fontName': property('Font'),
      'fontSize': double.tryParse(
          (property('FontSize') ?? '').toString().replaceAll('pt', '')),
      'textAlignment': property('TextAlign'),
    };
    final data = map.jsify() as JSObject;
    data.setProperty('date'.toJS, raw('DateCreated'));
    List<Map<String, Object?>> points(JSAny? array, {bool ink = false}) =>
        _readArray(array, 'Invalid SDK points.').map((p) {
          if (p == null || !p.typeofEquals('object')) {
            throw const FormatException('Invalid SDK point.');
          }
          final o = p as JSObject;
          final x = o.getProperty<JSAny?>('x'.toJS)?.dartify() as num;
          final y = o.getProperty<JSAny?>('y'.toJS)?.dartify() as num;
          final visible = geometry?.fromSdk(x.toDouble(), y.toDouble()) ??
              (x.toDouble(), y.toDouble());
          return <String, Object?>{
            ink ? 'PointX' : 'x': visible.$1,
            ink ? 'PointY' : 'y': visible.$2,
          };
        }).toList();
    if (type == 'ink') {
      data.setProperty(
          'inkPointes'.toJS,
          _readArray(item.callMethod<JSAny?>('getPaths'.toJS),
                  'Invalid ink paths.')
              .map((path) => points(path, ink: true))
              .toList()
              .jsify());
    }
    if (type == 'polygon') {
      data.setProperty('vertices'.toJS,
          points(item.callMethod<JSAny?>('getPath'.toJS)).jsify());
    }
    if (type == 'line') {
      final start = raw('Start') as JSObject, end = raw('End') as JSObject;
      final startX = start.getProperty<JSAny?>('x'.toJS)?.dartify() as num;
      final startY = start.getProperty<JSAny?>('y'.toJS)?.dartify() as num;
      final endX = end.getProperty<JSAny?>('x'.toJS)?.dartify() as num;
      final endY = end.getProperty<JSAny?>('y'.toJS)?.dartify() as num;
      final startPoint =
          geometry?.fromSdk(startX.toDouble(), startY.toDouble()) ??
              (startX.toDouble(), startY.toDouble());
      final endPoint = geometry?.fromSdk(endX.toDouble(), endY.toDouble()) ??
          (endX.toDouble(), endY.toDouble());
      data.setProperty('linePoints'.toJS,
          [startPoint.$1, startPoint.$2, endPoint.$1, endPoint.$2].jsify());
      if (lineStyle != null) {
        lineStyle.setAttribute('head', property('StartStyle').toString());
        lineStyle.setAttribute('tail', property('EndStyle').toString());
        if (color('FillColor') != null) {
          lineStyle.setAttribute('interior-color', color('FillColor')!);
        }
      }
    }
    if ({'highlight', 'underline', 'strikeout', 'squiggly'}.contains(type)) {
      final coords = <Map<String, Object?>>[];
      for (final q in _readArray(raw('Quads'), 'Invalid quads.')) {
        final quad = q as JSObject;
        for (final i in [4, 3, 1, 2]) {
          final x = quad.getProperty<JSAny?>('x$i'.toJS)?.dartify() as num;
          final y = quad.getProperty<JSAny?>('y$i'.toJS)?.dartify() as num;
          final visible = geometry?.fromSdk(x.toDouble(), y.toDouble()) ??
              (x.toDouble(), y.toDouble());
          coords.add({
            'PointX': visible.$1,
            'PointY': visible.$2,
          });
        }
      }
      data.setProperty('quadPoints'.toJS, coords.jsify());
      final xml = web.DOMParser().parseFromString(
          '<xfdf><annots><$type/></annots></xfdf>'.toJS, 'application/xml');
      lineStyle = xml.getElementsByTagName(type as String).item(0)!;
      lineStyle.setAttribute('opacity', property('Opacity').toString());
    }
    if (type == 'link') {
      final actions = item.callMethod<JSObject>('getActions'.toJS);
      final list = actions.getProperty<JSAny?>('U'.toJS);
      if (list != null) {
        final entries = _readArray(list, 'Invalid link actions.');
        if (entries.length == 1) {
          final action = entries.single as JSObject;
          final kind =
              action.getProperty<JSAny?>('elementName'.toJS)?.dartify();
          if (kind == 'URI') {
            data.setProperty(
                'url'.toJS, action.getProperty<JSAny?>('uri'.toJS));
          }
          if (kind == 'GoTo') {
            data.setProperty(
                'destPage'.toJS,
                (action.getProperty<JSAny?>('dest'.toJS) as JSObject)
                    .getProperty<JSAny?>('page'.toJS));
          }
        }
      }
    }
    // Read a field allow-list, never dartify SDK instances, pointers or parents.
    Object? field(String name) =>
        data.getProperty<JSAny?>(name.toJS)?.dartify();
    final rawType = field('type');
    final page = sdkInteger(field('pageIndex')) ??
        ((sdkInteger(field('page')) ?? 1) - 1);
    final rect = data.getProperty<JSAny?>('rect'.toJS);
    if (rawType is! String ||
        page < 0 ||
        rect == null ||
        !rect.typeofEquals('object')) {
      throw const FormatException('Invalid annotation type/page/bounds.');
    }
    final bounds = <String, dynamic>{};
    final rectObject = rect as JSObject;
    for (final key in ['left', 'top', 'right', 'bottom']) {
      final number = rectObject.getProperty<JSAny?>(key.toJS)?.dartify();
      if (number is! num || !number.isFinite) {
        throw const FormatException('Invalid annotation coordinate.');
      }
      bounds[key] = number.toDouble();
    }
    final opacity = field('opacity');
    if (opacity != null &&
        (opacity is! num || !opacity.isFinite || opacity < 0 || opacity > 1)) {
      throw const FormatException('Invalid annotation opacity.');
    }
    final fillOpacity = field('fillTransparency');
    if (fillOpacity != null &&
        (fillOpacity is! num ||
            !fillOpacity.isFinite ||
            fillOpacity < 0 ||
            fillOpacity > 1)) {
      throw const FormatException('Invalid shape fill opacity.');
    }
    final fillColor = field('fillColor');
    final noFill = fillColor == '' ||
        fillColor == 'transparent' ||
        (rawType == 'polygon' &&
            fillColor == null &&
            lineStyle?.localName == 'polygon' &&
            lineStyle?.namespaceURI == 'http://ns.adobe.com/xfdf/' &&
            lineStyle?.parentElement?.localName == 'annots' &&
            !lineStyle!.hasAttribute('interior-color'));
    // SDK 2.9.4 can retain an old interior opacity after removing the fill.
    // A uniquely matched public XFDF record without interior-color proves no fill.

    final date = data.getProperty<JSAny?>('date'.toJS);
    int? dateMilliseconds;
    if (date != null) {
      if (date.typeofEquals('string')) {
        dateMilliseconds = DateTime.tryParse((date as JSString).toDart)
            ?.millisecondsSinceEpoch;
      } else if (date.typeofEquals('object') &&
          _function(date as JSObject, 'getTime')) {
        // XFDF imports return a cross-realm JS Date, while new objects use ISO.
        final milliseconds = (await _readDate(date))?.dartify();
        if (milliseconds is num &&
            milliseconds.isFinite &&
            milliseconds.abs() <= 8640000000000000) {
          dateMilliseconds = milliseconds.toInt();
        }
      }
    }
    final transparentColor =
        field('color') == 'transparent' || field('color') == '#00000000';
    final transparentBorder = field('borderColor') == 'transparent' ||
        field('borderColor') == '#00000000';
    final alpha = transparentColor
        ? 0.0
        : (opacity is num ? opacity.toDouble() : 1.0) * 255;
    final json = <String, dynamic>{
      'type': switch (rawType) {
        'text' => 'note',
        'freetext' ||
        'highlight' ||
        'underline' ||
        'squiggly' ||
        'strikeout' ||
        'square' ||
        'circle' =>
          rawType,
        _ => 'unknown',
      },
      'uuid': readIdentity(),
      'page': page,
      'title': field('author') ?? field('title') ?? '',
      'content': field('contents') ?? '',
      'rect': bounds,
      'createDate': dateMilliseconds,
      'color': sdkColor(field('color')),
      'alpha': alpha,
      'borderColor': sdkColor(field('borderColor')),
      'borderWidth': field('borderWidth') ?? 0.0,
      'borderAlpha': transparentBorder ? 0.0 : alpha,
      'fillColor': noFill ? '#000000' : sdkColor(fillColor),
      'fillAlpha': noFill ? 0.0 : ((fillOpacity as num?) ?? 1) * 255,
      'bordEffectType': 'solid',
    };
    if (rawType == 'line' && field('borderStyle') == 'solid') {
      // SDK arrays may originate in an iframe realm. Read indexed primitives
      // rather than relying on whole-array dartify under Wasm.
      final rawPoints = data.getProperty<JSAny?>('linePoints'.toJS);
      final points = rawPoints == null
          ? null
          : _readArray(rawPoints, 'Invalid line endpoint array.')
              .map((point) => point?.dartify())
              .toList();
      const endings = {
        'None': 'none',
        'OpenArrow': 'openArrow',
        'ClosedArrow': 'closedArrow',
        'Square': 'square',
        'Circle': 'circle',
        'Diamond': 'diamond',
      };
      final headValue = property('StartStyle')?.toString();
      final tailValue = property('EndStyle')?.toString();
      final head = endings[headValue];
      final tail = endings[tailValue];
      if (points is List &&
          points.length == 4 &&
          points.every((value) => value is num && value.isFinite) &&
          head != null &&
          tail != null) {
        final fill = color('FillColor');
        json['type'] = head == 'none' && tail == 'none' ? 'line' : 'arrow';
        json['points'] = [
          [points[0], points[1]],
          [points[2], points[3]],
        ];
        json['lineHeadType'] = head;
        json['lineTailType'] = tail;
        json['fillColor'] = fill ?? '#000000';
        json['fillAlpha'] = fill == null || fill == '#00000000' ? 0.0 : alpha;
        json['dashGap'] = 0.0;
      }
    }
    if (rawType == 'freetext') {
      final fontName = field('fontName');
      final fontSize = field('fontSize');
      final alignment = field('textAlignment');
      if (fontName is! String ||
          fontSize is! num ||
          !fontSize.isFinite ||
          fontSize <= 0 ||
          !['left', 'center', 'right'].contains(alignment)) {
        throw const FormatException('Invalid free text font or alignment.');
      }
      final bold = field('fontWeight') == 'bold';
      final italic = field('fontStyle') == 'italic';
      json['textAttribute'] = {
        'familyName': fontName,
        'fontSize': fontSize.toDouble(),
        'color': sdkColor(field('color')),
        'styleName': bold
            ? (italic ? 'BoldItalic' : 'Bold')
            : (italic ? 'Italic' : 'Regular')
      };
      json['alignment'] = alignment;
    }
    if (['highlight', 'underline', 'strikeout', 'squiggly'].contains(rawType)) {
      final raw = data.getProperty<JSAny?>('quadPoints'.toJS);
      final points = raw == null
          ? <JSAny?>[]
          : _readArray(raw, 'Invalid markup quadrilateral array.');
      final coords = <List<double>>[];
      for (final point in points) {
        if (point == null || !point.typeofEquals('object')) {
          throw const FormatException('Invalid markup point.');
        }
        final object = point as JSObject;
        final x = object.getProperty<JSAny?>('PointX'.toJS)?.dartify();
        final y = object.getProperty<JSAny?>('PointY'.toJS)?.dartify();
        if (x is! num || y is! num || !x.isFinite || !y.isFinite) {
          throw const FormatException('Invalid markup coordinate.');
        }
        coords.add([x.toDouble(), y.toDouble()]);
      }
      final rawOpacity = lineStyle?.getAttribute('opacity');
      final actualOpacity =
          rawOpacity == null ? 1.0 : double.tryParse(rawOpacity);
      if (lineStyle?.localName == rawType &&
          coords.isNotEmpty &&
          coords.length % 4 == 0 &&
          actualOpacity != null &&
          actualOpacity.isFinite &&
          actualOpacity >= 0 &&
          actualOpacity <= 1) {
        json['quadPoints'] = coords;
        json['alpha'] = actualOpacity * 255;
      } else {
        json['type'] = 'unknown';
      }
    }
    if (rawType == 'polygon') {
      final raw = data.getProperty<JSAny?>('vertices'.toJS);
      final points = <List<double>>[];
      if (raw != null) {
        for (final p in _readArray(raw, 'Invalid polygon vertices.')) {
          if (p == null || !p.typeofEquals('object')) {
            throw const FormatException('Invalid polygon vertex.');
          }
          final object = p as JSObject;
          final x = object.getProperty<JSAny?>('x'.toJS)?.dartify();
          final y = object.getProperty<JSAny?>('y'.toJS)?.dartify();
          if (x is! num || y is! num || !x.isFinite || !y.isFinite) {
            throw const FormatException('Invalid polygon coordinate.');
          }
          points.add([x.toDouble(), y.toDouble()]);
        }
      }
      final width = field('borderWidth');
      if (points.length >= 3 &&
          width is num &&
          width.isFinite &&
          width > 0 &&
          opacity is num &&
          field('borderColor') is String &&
          field('borderStyle') == 'solid' &&
          (noFill ||
              fillOpacity == 0 ||
              (fillColor is String && fillOpacity is num))) {
        json['type'] = 'polygon';
        json['vertices'] = points;
      }
    }
    if (rawType == 'ink') {
      final raw = data.getProperty<JSAny?>('inkPointes'.toJS);
      final strokes = <List<List<double>>>[];
      var valid =
          raw != null && opacity is num && field('borderColor') is String;
      if (raw != null) {
        for (final stroke in _readArray(raw, 'Invalid ink strokes.')) {
          if (stroke == null) {
            valid = false;
            break;
          }
          final points = <List<double>>[];
          for (final point in _readArray(stroke, 'Invalid ink stroke.')) {
            if (point == null || !point.typeofEquals('object')) {
              throw const FormatException('Invalid ink point.');
            }
            final object = point as JSObject;
            final x = object.getProperty<JSAny?>('PointX'.toJS)?.dartify();
            final y = object.getProperty<JSAny?>('PointY'.toJS)?.dartify();
            if (x is! num || y is! num || !x.isFinite || !y.isFinite) {
              throw const FormatException('Invalid ink coordinate.');
            }
            points.add([x.toDouble(), y.toDouble()]);
          }
          if (points.isEmpty) {
            valid = false;
          }
          strokes.add(points);
        }
      }
      final width = field('borderWidth');
      if (valid &&
          strokes.isNotEmpty &&
          width is num &&
          width.isFinite &&
          width > 0) {
        json['type'] = 'ink';
        json['inkPath'] = strokes;
        json['color'] = sdkColor(field('borderColor'));
      }
      // Incomplete SDK geometry remains an unknown annotation, never empty ink.
    }
    if (rawType == 'link') {
      final url = field('url');
      final destination = sdkInteger(field('destPage'));
      final hasUrl = url is String && url.isNotEmpty;
      if (hasUrl && field('destPage') == null) {
        json['type'] = 'link';
        json['action'] = CPDFUriAction(uri: url).toJson();
      } else if (!hasUrl &&
          destination != null &&
          destination > 0 &&
          destination <= await _readPageCount()) {
        // SDK destPage is one-based; the shared GoTo action is zero-based.
        // Destination position, mode and zoom are not exposed by this field.
        json['type'] = 'link';
        json['action'] = CPDFGoToAction(pageIndex: destination - 1).toJson();
      }
      // Missing, conflicting or out-of-range targets remain unknown.
    }
    final snapshot = CPDFDocumentAnnotation(
        annotation: json['type'] == 'unknown'
            ? CPDFUnknownAnnotation.fromJson({...json, 'rawType': rawType})
            : CPDFAnnotationRegistry.fromJson(json),
        rawType: rawType);
    return snapshot;
  }
}
