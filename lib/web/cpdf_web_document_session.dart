// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of 'cpdf_web_reader_controller.dart';

@JS('Object.is')
external JSBoolean _sameDocumentSdkObject(JSObject first, JSObject second);

typedef _WebXfdfAnnotationRecord = ({
  String type,
  int pageIndex,
  String? name,
  String? contents,
  (double, double, double, double)? rect,
});

final class _CPDFWebDocumentSessionBackend extends CPDFDocumentSessionBackend {
  static const _formTypes = {
    'textWidget': 'textField',
    'datePickerWidget': 'textField',
    'checkButtonWidget': 'checkBox',
    'radioButtonWidget': 'radioButton',
    'choiceWidget': 'comboBox',
    'listWidget': 'listBox',
    'pushButtonWidget': 'pushButton',
    'signatureWidget': 'signaturesFields',
  };
  _CPDFWebDocumentSessionBackend(this.controller, this.generation);

  final CPDFWebReaderController controller;
  final int generation;
  final Expando<JSObject> _formObjects = Expando('documentForms');
  final Expando<JSObject> _annotationObjects = Expando('documentAnnotations');
  final Expando<(JSObject, JSObject)> _replyObjectsByHandle =
      Expando('documentReplies');

  bool _same(JSObject first, JSObject second) =>
      _sameDocumentSdkObject(first, second).toDart;

  @override
  CPDFReaderPlatform get platform => CPDFReaderPlatform.browserWeb;

  @override
  bool get isCurrent =>
      !controller._disposed &&
      controller._documentGeneration == generation &&
      controller._pendingDocumentLoads == 0 &&
      !controller._documentLoadUncertain;

  bool _function(JSObject target, String name) =>
      target.getProperty<JSAny?>(name.toJS)?.typeofEquals('function') ?? false;

  JSObject get _viewer => controller._docViewer;

  /// The currently loaded 3.0.0 Document; document-level operations moved
  /// from the viewer to this object.
  JSObject _sdkDocument() => controller._requireDocument();

  Future<CPDFWebPageGeometry?> _pageGeometry(int pageIndex) async {
    if (!_function(_viewer, 'getPageWidth') ||
        !_function(_viewer, 'getPageHeight') ||
        !_function(_sdkDocument(), 'getPageRotation')) {
      return null;
    }
    final width =
        (await _call(_viewer, 'getPageWidth', (pageIndex + 1).toJS))?.dartify();
    final height = (await _call(_viewer, 'getPageHeight', (pageIndex + 1).toJS))
        ?.dartify();
    final rotation =
        (await _call(_sdkDocument(), 'getPageRotation', (pageIndex + 1).toJS))
            ?.dartify();
    if (width is! num || height is! num || rotation is! num) {
      throw const FormatException('Invalid WebViewer page geometry.');
    }
    return CPDFWebPageGeometry(
        width.toDouble(), height.toDouble(), rotation.toInt() % 360);
  }

  /// Public annotation properties require Core.Annotations.Color instances;
  /// normalized RGB arrays are only used by the SDK's worker protocol.
  JSObject _annotationColor(Color value, {double alpha = 1}) {
    final constructor =
        _coreAnnotations().getProperty<JSFunction>('Color'.toJS);
    return constructor.callAsConstructorVarArgs<JSObject>([
      (value.r * 255).round().toJS,
      (value.g * 255).round().toJS,
      (value.b * 255).round().toJS,
      alpha.toJS,
    ]);
  }

  Future<JSObject> _createAnnotation(Map<String, Object?> input) async {
    final type = input['type'];
    if (type is! String) {
      throw const FormatException('Missing annotation type.');
    }
    final annotations = _coreAnnotations();
    final constructor =
        annotations.getProperty<JSAny?>(_constructorName(type).toJS);
    if (constructor == null || !constructor.typeofEquals('function')) {
      throw StateError('Unsupported WebViewer annotation type: $type');
    }
    final page = (input['pageIndex'] as num).toInt() + 1;
    final geometry = await _pageGeometry(page - 1);
    final rect = input['rect'] as Map;
    final sdkRect = geometry?.toSdkRect(rect) ??
        <String, double>{
          'left': (rect['left'] as num).toDouble(),
          'top': (rect['top'] as num).toDouble(),
          'right': (rect['right'] as num).toDouble(),
          'bottom': (rect['bottom'] as num).toDouble(),
        };
    final init = <String, Object?>{
      'PageNumber': page,
      'X': sdkRect['left'],
      'Y': sdkRect['top'],
      'Width': sdkRect['right']! - sdkRect['left']!,
      'Height': sdkRect['bottom']! - sdkRect['top']!,
    };
    final annotation = (constructor as JSFunction)
        .callAsConstructorVarArgs<JSObject>([init.jsify()]);
    JSAny? color(String? value) {
      if (value == null) return null;
      final ctor = annotations.getProperty<JSAny?>('Color'.toJS);
      return (ctor as JSFunction)
          .callAsConstructorVarArgs<JSObject>([value.toJS]);
    }

    void prop(String name, String sdk, [JSAny? value]) {
      if (input.containsKey(name) || value != null) {
        annotation.setProperty(sdk.toJS, value ?? input[name].jsify());
      }
    }

    if (input['contents'] is String) {
      await _call(
          annotation, 'setContents', (input['contents'] as String).toJS);
    }
    prop('color', 'StrokeColor', color(input['color'] as String?));
    prop('borderColor', 'StrokeColor', color(input['borderColor'] as String?));
    prop('fillColor', 'FillColor', color(input['fillColor'] as String?));
    prop('borderWidth', 'StrokeThickness');
    if (input['opacity'] is num) prop('opacity', 'Opacity');
    if (input['fillTransparency'] is num) {
      final fill = annotation.getProperty<JSObject?>('FillColor'.toJS);
      fill?.setProperty('A'.toJS, input['fillTransparency'].jsify());
    }
    if (type == 'freetext') {
      prop('fontSize', 'FontSize', '${input['fontSize']}pt'.toJS);
      prop('fontName', 'Font');
      prop('color', 'TextColor', color(input['color'] as String?));
      prop('textAlignment', 'TextAlign');
    }
    if (type == 'line') {
      prop('head', 'StartStyle', _lineEnding(input['head'] as String).toJS);
      prop('tail', 'EndStyle', _lineEnding(input['tail'] as String).toJS);
    }
    final math = (controller._core as JSObject).getProperty<JSAny?>('Math'.toJS)
        as JSObject;
    final pointCtor = math.getProperty<JSAny?>('Point'.toJS) as JSFunction;
    JSObject point(Object x, Object y) =>
        pointCtor.callAsConstructor<JSObject>(x.jsify(), y.jsify());
    if (type == 'ink' && input['inkPointes'] is List) {
      final paths = input['inkPointes'] as List;
      for (var i = 0; i < paths.length; i++) {
        final path = (paths[i] as List).map((p) {
          final value = geometry?.toSdk(
                (p['PointX'] as num).toDouble(),
                (p['PointY'] as num).toDouble(),
              ) ??
              (
                (p['PointX'] as num).toDouble(),
                (p['PointY'] as num).toDouble()
              );
          return point(value.$1, value.$2);
        }).toList();
        await _call(
          annotation,
          'setPath',
          path.jsify(),
          i.toJS,
        );
      }
    } else if (type == 'polygon' && input['vertices'] is List) {
      final vertices = (input['vertices'] as List).map((p) {
        final value = geometry?.toSdk(
              (p['x'] as num).toDouble(),
              (p['y'] as num).toDouble(),
            ) ??
            ((p['x'] as num).toDouble(), (p['y'] as num).toDouble());
        return point(value.$1, value.$2);
      }).toList();
      await _call(annotation, 'setPath', vertices.jsify());
    } else if ({'highlight', 'underline', 'strikeout', 'squiggly'}
            .contains(type) &&
        input['quadPoints'] is List) {
      final quadCtor = math.getProperty<JSAny?>('Quad'.toJS) as JSFunction;
      final quads = <JSObject>[];
      final values = input['quadPoints'] as List;
      for (var i = 0; i < values.length; i += 4) {
        final q = values.sublist(i, i + 4);
        JSNumber number(Object value) => (value as num).toDouble().toJS;
        // The public Flutter model uses top-left, top-right, bottom-left,
        // bottom-right. WebViewer's Quad constructor stores the points in its
        // bottom-left, bottom-right, top-right, top-left order.
        final ordered = [q[2], q[3], q[1], q[0]];
        final sdkPoints = ordered.map((point) =>
            geometry?.toSdk(
              (point['PointX'] as num).toDouble(),
              (point['PointY'] as num).toDouble(),
            ) ??
            (
              (point['PointX'] as num).toDouble(),
              (point['PointY'] as num).toDouble()
            ));
        final sdk = sdkPoints.toList();
        quads.add(quadCtor.callAsConstructorVarArgs<JSObject>([
          number(sdk[0].$1),
          number(sdk[0].$2),
          number(sdk[1].$1),
          number(sdk[1].$2),
          number(sdk[2].$1),
          number(sdk[2].$2),
          number(sdk[3].$1),
          number(sdk[3].$2)
        ]));
      }
      await _call(annotation, 'setQuads', quads.jsify());
    } else if (type == 'line' && input['linePoints'] is List) {
      final points = input['linePoints'] as List;
      await _call(
          annotation,
          'setStartPoint',
          (geometry
                      ?.toSdk((points[0] as num).toDouble(),
                          (points[1] as num).toDouble())
                      .$1 ??
                  (points[0] as num).toDouble())
              .toJS,
          (geometry
                      ?.toSdk((points[0] as num).toDouble(),
                          (points[1] as num).toDouble())
                      .$2 ??
                  (points[1] as num).toDouble())
              .toJS);
      final end = geometry?.toSdk(
              (points[2] as num).toDouble(), (points[3] as num).toDouble()) ??
          ((points[2] as num).toDouble(), (points[3] as num).toDouble());
      await _call(annotation, 'setEndPoint', end.$1.toJS, end.$2.toJS);
      await _call(annotation, 'setStartStyle',
          _lineEnding(input['head'] as String).toJS);
      await _call(
          annotation, 'setEndStyle', _lineEnding(input['tail'] as String).toJS);
      await _call(annotation, 'adjustRect');
    }
    if (type == 'link') {
      final actions = (controller._core as JSObject)
          .getProperty<JSAny?>('Actions'.toJS) as JSObject;
      final ctor = actions.getProperty<JSAny?>(
          (input['url'] != null ? 'URI' : 'GoTo').toJS) as JSFunction;
      final action = input['url'] != null
          ? ctor.callAsConstructorVarArgs<JSObject>([
              {'uri': input['url']}.jsify()
            ])
          : ctor.callAsConstructorVarArgs<JSObject>([
              {
                'dest': {'page': input['destPage'], 'fit': 'Fit'}.jsify()
              }.jsify()
            ]);
      await _call(annotation, 'addAction', 'U'.toJS, action);
    }
    final manager = _manager();
    await _call(manager, 'addAnnotation', annotation);
    return annotation;
  }

  String _lineEnding(String value) =>
      const {
        'none': 'None',
        'openarrow': 'OpenArrow',
        'closedarrow': 'ClosedArrow',
        'square': 'Square',
        'circle': 'Circle',
        'diamond': 'Diamond',
      }[value.toLowerCase()] ??
      value;

  JSObject _coreAnnotations() {
    final core = controller._core as JSObject;
    final value = core.getProperty<JSAny?>('Annotations'.toJS);
    if (value == null || !value.typeofEquals('object')) {
      throw const FormatException('Missing Core.Annotations.');
    }
    return value as JSObject;
  }

  String _constructorName(String type) => switch (type) {
        'text' => 'StickyAnnotation',
        'freetext' => 'FreeTextAnnotation',
        'square' => 'RectangleAnnotation',
        'circle' => 'EllipseAnnotation',
        'ink' => 'FreeHandAnnotation',
        'polygon' => 'PolygonAnnotation',
        'highlight' => 'TextHighlightAnnotation',
        'underline' => 'TextUnderlineAnnotation',
        'strikeout' => 'TextStrikeoutAnnotation',
        'squiggly' => 'TextSquigglyAnnotation',
        'line' => 'LineAnnotation',
        'link' => 'Link',
        _ => type,
      };

  JSObject _manager() {
    controller._requireFunction(_viewer, 'getAnnotationManager');
    final value = _viewer.callMethod<JSAny?>('getAnnotationManager'.toJS);
    if (value == null || !value.typeofEquals('object')) {
      throw const FormatException('Invalid annotation manager.');
    }
    return value as JSObject;
  }

  @override
  Set<CPDFDocumentOperation> get operations {
    if (!isCurrent) {
      return {};
    }
    final result = <CPDFDocumentOperation>{CPDFDocumentOperation.hasChanges};
    final JSObject document;
    try {
      document = controller._requireDocument();
    } on CPDFWebViewerException {
      // No document loaded yet; only the tracked modification state remains.
      return result;
    }
    // WebViewer 3.0.0 moved document-level operations from the viewer to the
    // Document object (getFileData / exportAnnotations / exportWidgetsXfdf /
    // getBookmarks). Annotation and form operations additionally require
    // AnnotationManager methods and real Core.Annotations instances.
    bool has(String name) => _function(document, name);
    if (has('getFileData')) {
      result.add(CPDFDocumentOperation.exportPdf);
    }
    if (has('exportAnnotations')) {
      result.add(CPDFDocumentOperation.exportAnnotationXfdf);
      // Import verification requires the public export path as well.
      result.add(CPDFDocumentOperation.importAnnotationXfdf);
    }
    if (result.contains(CPDFDocumentOperation.exportAnnotationXfdf) &&
        _function(_manager(), 'importAnnotations')) {
      result.add(CPDFDocumentOperation.importAnnotationXfdf);
    } else {
      result.remove(CPDFDocumentOperation.importAnnotationXfdf);
    }
    if (has('exportWidgetsXfdf')) {
      result.add(CPDFDocumentOperation.exportFormXfdf);
    }
    final manager = _manager();
    if (_function(manager, 'getAnnotationsList')) {
      result.addAll({
        CPDFDocumentOperation.readAnnotations,
        CPDFDocumentOperation.readForms
      });
      if (_function(manager, 'getFieldManager')) {
        result.add(CPDFDocumentOperation.updateFormValue);
      }
      if (_function(manager, 'addAnnotation')) {
        final constructors = <CPDFDocumentOperation, String>{
          CPDFDocumentOperation.createNote: 'text',
          CPDFDocumentOperation.createFreeText: 'freetext',
          CPDFDocumentOperation.createSquare: 'square',
          CPDFDocumentOperation.createCircle: 'circle',
          CPDFDocumentOperation.createInk: 'ink',
          CPDFDocumentOperation.createPolygon: 'polygon',
          CPDFDocumentOperation.createLine: 'line',
          CPDFDocumentOperation.createArrow: 'line',
          CPDFDocumentOperation.createUriLink: 'link',
          CPDFDocumentOperation.createPageLink: 'link',
          CPDFDocumentOperation.createHighlight: 'highlight',
          CPDFDocumentOperation.createUnderline: 'underline',
          CPDFDocumentOperation.createStrikeout: 'strikeout',
          CPDFDocumentOperation.createSquiggly: 'squiggly',
        };
        for (final entry in constructors.entries) {
          if (_function(_coreAnnotations(), _constructorName(entry.value))) {
            result.add(entry.key);
          }
        }
      }
      if (_function(manager, 'createAnnotationReply')) {
        result.addAll({
          CPDFDocumentOperation.readReplies,
          CPDFDocumentOperation.createReply,
          CPDFDocumentOperation.updateReply,
          CPDFDocumentOperation.deleteReply
        });
      }
      if (_function(manager, 'updateAnnotation')) {
        result.add(CPDFDocumentOperation.updateAnnotationContent);
      }
      if (_function(manager, 'setAnnotationStyles')) {
        result.addAll({
          CPDFDocumentOperation.updateMarkupStyle,
          CPDFDocumentOperation.updateShapeStyle,
          CPDFDocumentOperation.updatePolygonStyle,
          CPDFDocumentOperation.updateInkStyle,
          CPDFDocumentOperation.updateLineStyle,
        });
      }
      if (_function(manager, 'deleteAnnotations')) {
        result.add(CPDFDocumentOperation.deleteAnnotation);
      }
    }
    if (has('getBookmarks')) {
      result.add(CPDFDocumentOperation.readOutlines);
    }
    return result;
  }

  Future<T> _run<T>(FutureOr<T> Function() action) async {
    try {
      return await controller._runViewerOperation<T>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Web document operation failed.',
        operation: () async {
          try {
            return await action();
          } on ArgumentError catch (error) {
            throw CPDFWebViewerException.details(
              code: CPDFWebViewerErrorCode.operationFailed,
              stage: CPDFWebViewerErrorStage.viewerOperation,
              message:
                  error.message?.toString() ?? 'Invalid document argument.',
              cause: error,
            );
          } on FormatException catch (error) {
            throw CPDFWebViewerException.details(
              code: CPDFWebViewerErrorCode.invalidResult,
              stage: CPDFWebViewerErrorStage.viewerOperation,
              message: error.message,
              cause: error,
            );
          }
        },
      );
    } on CPDFWebViewerException catch (error) {
      if (error.cause is CPDFReaderException) {
        throw error.cause!;
      }
      throw CPDFReaderException(
        code: switch (error.code) {
          CPDFWebViewerErrorCode.invalidResult => 'invalid_result',
          CPDFWebViewerErrorCode.capabilityUnavailable =>
            'capability_unavailable',
          CPDFWebViewerErrorCode.operationCancelled => 'stale_document',
          CPDFWebViewerErrorCode.operationTimedOut => 'operation_timed_out',
          _ => error.cause is ArgumentError
              ? 'invalid_argument'
              : 'operation_failed',
        },
        message: error.message,
        stage: 'document',
        platform: platform,
        cause: error,
      );
    }
  }

  Future<JSAny?> _call(JSObject target, String method,
      [JSAny? argument, JSAny? second]) async {
    controller._requireFunction(target, method);
    final value = target.callMethodVarArgs(method.toJS, <JSAny?>[
      if (argument != null) argument,
      if (second != null) second,
    ]);
    final result = await CPDFWebReaderController._awaitMaybePromise(value);
    if (result != null &&
        result.typeofEquals('boolean') &&
        (result as JSBoolean).toDart == false) {
      throw StateError('$method reported failure.');
    }
    return result;
  }

  Future<List<JSObject>> _list() async {
    await _call(_viewer, 'getAnnotationsLoadedPromise');
    return _objects(await _call(_manager(), 'getAnnotationsList'));
  }

  List<JSObject> _objects(JSAny? value) {
    if (value == null || !value.typeofEquals('object')) {
      throw const FormatException('Invalid annotation list.');
    }
    final list = value as JSObject;
    final length = CPDFWebAnnotationCodec.sdkInteger(
        list.getProperty<JSAny?>('length'.toJS)?.dartify());
    if (length == null || length < 0) {
      throw const FormatException('Invalid annotation list length.');
    }
    return List.generate(length, (index) {
      final item = list.getProperty<JSAny?>(index.toString().toJS);
      if (item == null || !item.typeofEquals('object')) {
        throw const FormatException('Invalid annotation object.');
      }
      return item as JSObject;
    });
  }

  int _pageIndex(JSObject value) {
    final page = CPDFWebAnnotationCodec.sdkInteger(
        value.getProperty<JSAny?>('PageNumber'.toJS)?.dartify());
    if (page == null || page < 1) {
      throw const FormatException('Invalid annotation PageNumber.');
    }
    return page - 1;
  }

  String _id(JSObject value) {
    final id = value.getProperty<JSAny?>('Id'.toJS)?.dartify();
    if (id is! String || id.isEmpty) {
      throw const FormatException('Missing annotation identity.');
    }
    return id;
  }

  Future<JSObject> _find(CPDFDocumentAnnotation value) async {
    final bound = _annotationObjects[value];
    if (bound == null) {
      return _findById(value.annotation.uuid, value.annotation.page);
    }
    if (_id(bound) != value.annotation.uuid ||
        _pageIndex(bound) != value.annotation.page) {
      throw ArgumentError('Do not change a queried annotation identity.');
    }
    if ((await _list()).any((item) => _same(item, bound))) {
      return bound;
    }
    throw const CPDFReaderException(
        code: 'annotation_not_found',
        message: 'The queried SDK annotation object no longer exists.',
        stage: 'document',
        platform: CPDFReaderPlatform.browserWeb);
  }

  Future<JSObject> _findById(String id, int page) async {
    final matches = (await _list())
        .where((item) => _id(item) == id && _pageIndex(item) == page)
        .toList();
    if (matches.length == 1) {
      return matches.single;
    }
    throw CPDFReaderException(
      code: matches.isEmpty ? 'annotation_not_found' : 'ambiguous_annotation',
      message: matches.isEmpty
          ? 'The annotation no longer exists in this document.'
          : 'More than one SDK annotation has this ID. Query fresh object handles.',
      stage: 'document',
      platform: CPDFReaderPlatform.browserWeb,
    );
  }

  late final _annotationCodec = CPDFWebAnnotationCodec(
    readDate: (date) => _call(date, 'getTime'),
    readPageCount: controller.getPageCount,
    readArray: controller._readSearchArray,
    readPageGeometry: _pageGeometry,
  );

  Future<CPDFDocumentAnnotation> _snapshot(JSObject item,
      {web.Element? lineStyle}) async {
    final snapshot = await _annotationCodec.decode(item,
        readIdentity: () => _id(item), lineStyle: lineStyle);
    _annotationObjects[snapshot] = item;
    return snapshot;
  }

  Future<void> _checkPage(int pageIndex) async {
    if (pageIndex < 0 || pageIndex >= await controller.getPageCount()) {
      throw ArgumentError.value(pageIndex, 'pageIndex', 'Page out of range.');
    }
  }

  Future<void> _checkWrite(String permission) async {
    if (await controller.isReadOnly()) {
      throw CPDFReaderException(
          code: 'permission_denied',
          message: 'The document is read-only.',
          stage: 'document',
          platform: platform);
    }
    // WebViewer 3.0.0 exposes document permissions through
    // Document.getPermissions(): { printing, copying, documentChanges,
    // commenting, formFilling, ... }. The 2.9.4 viewer-level getPermission()
    // and manager predicates are gone.
    final document = controller._requireDocument();
    final value = await CPDFWebReaderController._awaitMaybePromise(
        document.callMethod<JSAny?>('getPermissions'.toJS));
    final permissions = value != null && value.typeofEquals('object')
        ? value as JSObject
        : null;
    bool allowedFlag(String name) =>
        permissions?.getProperty<JSAny?>(name.toJS)?.dartify() == true;
    final allowed = switch (permission) {
      'canComment' => allowedFlag('commenting'),
      'canModify' => allowedFlag('documentChanges'),
      'canFillForm' => allowedFlag('formFilling'),
      _ => throw ArgumentError.value(permission, 'permission'),
    };
    if (!allowed) {
      throw CPDFReaderException(
          code: 'permission_denied',
          message: permission != 'canFillForm'
              ? 'The document does not allow annotation changes.'
              : 'The document does not allow form changes.',
          stage: 'document',
          platform: platform);
    }
  }

  @override
  Future<bool> hasChanges() => controller.hasChange();
  @override
  Future<Uint8List> exportPdf() => controller.exportPdf(saveAs: true);

  @override
  Future<List<CPDFDocumentAnnotation>> getAnnotations(int pageIndex) =>
      _run(() async {
        await _checkPage(pageIndex);
        final result = <CPDFDocumentAnnotation>[];
        final items = await _list();
        for (final item in items) {
          final type = item.getProperty<JSAny?>('elementName'.toJS)?.dartify();
          if (_function(item, 'getField') ||
              type == 'reply' ||
              _isReply(item)) {
            continue;
          }
          if (_pageIndex(item) == pageIndex) {
            result.add(await _snapshot(
              item,
            ));
          }
        }
        return result;
      });

  @override
  Future<List<CPDFDocumentForm>> getForms(int pageIndex) => _run(() async {
        await _checkPage(pageIndex);
        final result = <CPDFDocumentForm>[];
        for (final item in await _list()) {
          final rawType =
              item.getProperty<JSAny?>('elementName'.toJS)?.dartify();
          if (_pageIndex(item) != pageIndex || !_function(item, 'getField')) {
            continue;
          }
          Object? prop(String name) =>
              item.getProperty<JSAny?>(name.toJS)?.dartify();
          final flags = await _call(item, 'getFieldFlags') as JSObject;
          bool flag(String name) =>
              flags.callMethod<JSBoolean>('get'.toJS, name.toJS).toDart;
          final value = (await _call(item, 'getValue'))?.dartify();
          final options = <Map<String, String>>[];
          final rawOptions = await _call(item, 'getFieldOptions');
          if (rawOptions != null) {
            for (final option in _objects(rawOptions)) {
              final v = option.getProperty<JSAny?>('value'.toJS)?.dartify();
              final label =
                  option.getProperty<JSAny?>('displayValue'.toJS)?.dartify();
              if (v is! String || label is! String) {
                throw const FormatException('Invalid field option.');
              }
              options.add({'value': v, 'text': label});
            }
          }
          final choice = rawType == 'choiceWidget' || rawType == 'listWidget';
          final selected = options.indexWhere((o) => o['value'] == value);
          final selectionKnown = choice &&
              !flag('MultiSelect') &&
              selected >= 0 &&
              options.where((o) => o['value'] == value).length == 1;
          final check =
              rawType == 'checkButtonWidget' || rawType == 'radioButtonWidget';
          final text = rawType == 'textWidget' || rawType == 'datePickerWidget';
          final exportValue = prop('exportValue');
          final checkedKnown =
              check && value is String && exportValue is String;
          final common = await _snapshot(item);
          final captions = item.getProperty<JSAny?>('captions'.toJS);
          final caption = captions != null && captions.typeofEquals('object')
              ? (captions as JSObject)
                  .getProperty<JSAny?>('Normal'.toJS)
                  ?.dartify()
              : null;
          final json = <String, dynamic>{
            ...common.annotation.toJson(),
            'type': _formTypes[rawType] ?? 'unknown',
            'title': (await _call(item, 'getFieldName'))?.dartify() ?? '',
            'text': text && value is String ? value : '',
            'fontColor': (item.getProperty<JSObject>('TextColor'.toJS))
                .callMethod<JSString>('toHexString'.toJS)
                .toDart,
            'fontSize': prop('FontSize') ?? 0,
            'familyName': item
                    .getProperty<JSObject>('font'.toJS)
                    .getProperty<JSAny?>('name'.toJS)
                    ?.dartify() ??
                'Helvetica',
            'alignment': switch (prop('quadding')) {
              'Centered' => 'center',
              'Right-justified' => 'right',
              _ => 'left',
            },
            'isValueKnown': text
                ? value is String
                : check
                    ? checkedKnown
                    : choice
                        ? selectionKnown
                        : false,
            'isChecked': checkedKnown && value == exportValue,
            'isReadOnly': flag('ReadOnly'),
            'isRequired': flag('Required'),
            'isMultiline': flag('Multiline'),
            'selectItemAtIndex': selected,
            'isSelectionKnown': selectionKnown,
            'options': options,
            'buttonTitle': caption is String ? caption : '',
            'isCaptionKnown': caption is String,
          };
          final form = CPDFDocumentForm(
              widget: CPDFWidgetRegistry.fromJson(json),
              rawType: rawType is String ? rawType : 'unknown',
              isRequired: flag('Required'),
              isReadOnly: flag('ReadOnly'));
          _formObjects[form] = item;
          result.add(form);
        }
        return result;
      });

  @override
  Future<CPDFDocumentForm> updateFormValue(
          CPDFDocumentForm field, CPDFDocumentFormValue value) =>
      _run(() async {
        await _checkWrite('canFillForm');
        final object = _formObjects[field];
        if (object == null ||
            !(await _list()).any((v) => _same(v, object)) ||
            _id(object) != field.widget.uuid ||
            _pageIndex(object) != field.widget.page) {
          throw ArgumentError('Use an unchanged field from this session.');
        }
        final flags = await _call(object, 'getFieldFlags') as JSObject;
        bool flag(String name) =>
            flags.callMethod<JSBoolean>('get'.toJS, name.toJS).toDart;
        if (flag('ReadOnly')) {
          throw CPDFReaderException(
              code: 'permission_denied',
              message: 'The field is read-only.',
              stage: 'document',
              platform: platform);
        }
        final type = object.getProperty<JSAny?>('elementName'.toJS)?.dartify();
        final oldValue = (await _call(object, 'getValue'))?.dartify();
        Object? target;
        switch (value) {
          case CPDFDocumentTextValue(:final text):
            if (type != 'textWidget' && type != 'datePickerWidget') {
              throw ArgumentError('Text value requires a text field.');
            }
            target = text;
          case CPDFDocumentCheckValue(:final checked):
            if (type != 'checkButtonWidget' && type != 'radioButtonWidget') {
              throw ArgumentError('Checked value requires a button field.');
            }
            final export =
                object.getProperty<JSAny?>('exportValue'.toJS)?.dartify();
            if (export is! String || export.isEmpty) {
              throw const FormatException('Missing export value.');
            }
            if (!checked && oldValue != export) {
              return (await getForms(field.widget.page))
                  .singleWhere((v) => _same(_formObjects[v]!, object));
            }
            if (!checked && flag('NoToggleToOff')) {
              throw ArgumentError('This field must retain a selection.');
            }
            target = checked ? export : 'Off';
          case CPDFDocumentChoiceValue(:final index):
            if ((type != 'choiceWidget' && type != 'listWidget') ||
                flag('MultiSelect')) {
              throw ArgumentError(
                  'Single selection requires a single-select choice field.');
            }
            final options = _objects(await _call(object, 'getFieldOptions'));
            if (index < 0 || index >= options.length) {
              throw RangeError.index(index, options);
            }
            target =
                options[index].getProperty<JSAny?>('value'.toJS)?.dartify();
            if (target is! String ||
                options
                        .where((o) =>
                            o.getProperty<JSAny?>('value'.toJS)?.dartify() ==
                            target)
                        .length !=
                    1) {
              throw ArgumentError('The option export value must be unique.');
            }
        }
        await _call(object, 'setValue', target.jsify());
        if ((await _call(object, 'getValue'))?.dartify() != target) {
          throw const FormatException(
              'The SDK did not apply the requested field value.');
        }
        return (await getForms(field.widget.page))
            .singleWhere((v) => _same(_formObjects[v]!, object));
      });

  @override
  Future<CPDFDocumentAnnotation> createNote(CPDFNoteAnnotation note) =>
      _run(() async {
        await _checkPage(note.page);
        await _checkWrite('canComment');
        final before = (await _list()).map(_id).toSet();
        final rgb = note.color.toCompatArgb32() & 0xFFFFFF;
        await _createAnnotation({
          'type': 'text',
          'pageIndex': note.page,
          'contents': note.content,
          'rect': note.rect.toJson(),
          'color': '#${rgb.toRadixString(16).padLeft(6, '0')}',
          'opacity': note.alpha / 255,
        });
        final created = (await _list())
            .where((item) => !before.contains(_id(item)))
            .toList();
        if (created.length != 1) {
          throw const FormatException('Cannot identify the created note.');
        }
        return _snapshot(created.single);
      });

  @override
  Future<CPDFDocumentAnnotation> createFreeText(CPDFFreeTextAnnotation text) =>
      _run(() async {
        await _checkPage(text.page);
        await _checkWrite('canComment');
        final before = (await _list()).map(_id).toSet();
        final rgb = text.textAttribute.color.toCompatArgb32() & 0xFFFFFF;
        await _createAnnotation({
          'type': 'freetext',
          'pageIndex': text.page,
          'rect': text.rect.toJson(),
          'contents': text.content,
          'color': '#${rgb.toRadixString(16).padLeft(6, '0')}',
          'fontName': text.textAttribute.familyName,
          'fontSize': text.textAttribute.fontSize,
          'opacity': text.alpha / 255,
          'textAlignment': text.alignment.name,
        });
        final created = (await _list())
            .where((item) => !before.contains(_id(item)))
            .toList();
        if (created.length != 1) {
          throw const FormatException('Cannot identify the created free text.');
        }
        return _snapshot(created.single);
      });

  @override
  Future<CPDFDocumentAnnotation> createShape(CPDFAnnotation shape) =>
      _run(() async {
        await _checkPage(shape.page);
        await _checkWrite('canComment');
        final before = (await _list()).map(_id).toSet();
        final json = shape.toJson();
        String rgb(String key) {
          final color = json[key] as String;
          return '#${color.substring(color.length - 6)}';
        }

        await _createAnnotation({
          'type': shape is CPDFSquareAnnotation ? 'square' : 'circle',
          'pageIndex': shape.page,
          'contents': shape.content,
          'rect': shape.rect.toJson(),
          'borderWidth': json['borderWidth'],
          'opacity': (json['borderAlpha'] as num) / 255,
          'fillTransparency': (json['fillAlpha'] as num) / 255,
          'color': rgb('borderColor'),
          'borderColor': rgb('borderColor'),
          'fillColor': rgb('fillColor'),
          'borderStyle': 'solid',
          'dashes': <int>[],
        });
        final created = (await _list())
            .where((item) => !before.contains(_id(item)))
            .toList();
        if (created.length != 1) {
          throw const FormatException('Cannot identify the created shape.');
        }
        return _snapshot(created.single);
      });

  @override
  Future<CPDFDocumentAnnotation> createInk(CPDFInkAnnotation ink) =>
      _run(() async {
        await _checkPage(ink.page);
        await _checkWrite('canComment');
        final before = (await _list()).map(_id).toSet();
        final color =
            '#${(ink.color.toCompatArgb32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
        await _createAnnotation({
          'type': 'ink',
          'pageIndex': ink.page,
          'contents': ink.content,
          'rect': ink.rect.toJson(),
          'borderColor': color,
          'borderWidth': ink.borderWidth,
          'opacity': ink.alpha / 255,
          'inkPointes': ink.inkPath!
              .map((s) =>
                  s.map((p) => {'PointX': p[0], 'PointY': p[1]}).toList())
              .toList()
        });
        final created = (await getAnnotations(ink.page))
            .where((v) => !before.contains(v.annotation.uuid))
            .toList();
        if (created.length != 1 ||
            created.single.annotation is! CPDFInkAnnotation) {
          throw const FormatException('Cannot identify created Ink.');
        }
        final actual = created.single.annotation as CPDFInkAnnotation;
        if (actual.inkPath.toString() != ink.inkPath.toString() ||
            actual.color != ink.color ||
            (actual.alpha - ink.alpha).abs() > 0.001 ||
            actual.borderWidth != ink.borderWidth ||
            actual.content != ink.content) {
          throw StateError('Web SDK did not verify requested Ink.');
        }
        return created.single;
      });

  @override
  Future<CPDFDocumentAnnotation> createPolygon(CPDFPolygonAnnotation polygon) =>
      _run(() async {
        await _checkPage(polygon.page);
        await _checkWrite('canComment');
        final before = (await _list()).map(_id).toSet();
        String rgb(Color color) =>
            '#${(color.toCompatArgb32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
        await _createAnnotation({
          'type': 'polygon',
          'pageIndex': polygon.page,
          'contents': polygon.content,
          'rect': polygon.rect.toJson(),
          'vertices':
              polygon.vertices.map((p) => {'x': p[0], 'y': p[1]}).toList(),
          'borderColor': rgb(polygon.borderColor),
          'color': rgb(polygon.borderColor),
          'borderWidth': polygon.borderWidth,
          'opacity': polygon.borderAlpha / 255,
          'fillColor': polygon.fillAlpha == 0 ? '' : rgb(polygon.fillColor),
          'fillTransparency': polygon.fillAlpha / 255,
          'borderStyle': 'solid',
          'dashes': []
        });
        final created = (await getAnnotations(polygon.page))
            .where((v) => !before.contains(v.annotation.uuid))
            .toList();
        if (created.length != 1 ||
            created.single.annotation is! CPDFPolygonAnnotation) {
          throw const FormatException('Cannot identify created polygon.');
        }
        final actual = created.single.annotation as CPDFPolygonAnnotation;
        if (actual.vertices.toString() != polygon.vertices.toString() ||
            actual.borderColor != polygon.borderColor ||
            actual.borderWidth != polygon.borderWidth ||
            (actual.borderAlpha - polygon.borderAlpha).abs() > 0.001 ||
            (actual.fillAlpha - polygon.fillAlpha).abs() > 0.001 ||
            (polygon.fillAlpha != 0 && actual.fillColor != polygon.fillColor) ||
            actual.content != polygon.content) {
          throw StateError('Web SDK did not verify requested polygon: '
              'vertices=${actual.vertices} expected=${polygon.vertices}; '
              'borderColor=${actual.borderColor} expected=${polygon.borderColor}; '
              'borderWidth=${actual.borderWidth} expected=${polygon.borderWidth}; '
              'borderAlpha=${actual.borderAlpha} expected=${polygon.borderAlpha}; '
              'fillColor=${actual.fillColor} expected=${polygon.fillColor}; '
              'fillAlpha=${actual.fillAlpha} expected=${polygon.fillAlpha}; '
              'content=${actual.content} expected=${polygon.content}');
        }
        return created.single;
      });

  @override
  Future<CPDFDocumentAnnotation> createHighlight(
          CPDFMarkupAnnotation highlight) =>
      _createRectangularMarkup(highlight);

  @override
  Future<CPDFDocumentAnnotation> createUnderline(
          CPDFMarkupAnnotation underline) =>
      _createRectangularMarkup(underline);

  @override
  Future<CPDFDocumentAnnotation> createStrikeout(
          CPDFMarkupAnnotation strikeout) =>
      _createRectangularMarkup(strikeout);

  @override
  Future<CPDFDocumentAnnotation> createSquiggly(
          CPDFMarkupAnnotation squiggly) =>
      _createRectangularMarkup(squiggly);

  Future<CPDFDocumentAnnotation> _createRectangularMarkup(
          CPDFMarkupAnnotation highlight) =>
      _run(() async {
        await _checkPage(highlight.page);
        await _checkWrite('canComment');
        final before = (await _list()).map(_id).toSet();
        final r = highlight.rect;
        final points = highlight.quadPoints ??
            [
              [r.left, r.top],
              [r.right, r.top],
              [r.left, r.bottom],
              [r.right, r.bottom]
            ];
        final color =
            '#${(highlight.color.toCompatArgb32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
        await _createAnnotation({
          'type': highlight.type.name,
          'pageIndex': highlight.page,
          'contents': highlight.content,
          'rect': r.toJson(),
          'color': color,
          'opacity': highlight.alpha / 255,
          'quadPoints':
              points.map((p) => {'PointX': p[0], 'PointY': p[1]}).toList()
        });
        final values = (await getAnnotations(highlight.page))
            .where((v) => !before.contains(v.annotation.uuid))
            .toList();
        if (values.length != 1 ||
            values.single.annotation is! CPDFMarkupAnnotation) {
          throw const FormatException(
              'Cannot identify the created rectangular markup.');
        }
        final actual = values.single.annotation as CPDFMarkupAnnotation;
        if (actual.type != highlight.type ||
            actual.quadPoints.toString() != points.toString() ||
            (actual.alpha - highlight.alpha).abs() > 0.001 ||
            actual.color != highlight.color ||
            actual.content != highlight.content) {
          throw StateError('Web SDK did not verify rectangular markup: '
              'type=${actual.type} expected=${highlight.type}; '
              'quads=${actual.quadPoints} expected=$points; '
              'alpha=${actual.alpha} expected=${highlight.alpha}; '
              'color=${actual.color} expected=${highlight.color}; '
              'content=${actual.content} expected=${highlight.content}');
        }
        return values.single;
      });

  @override
  Future<CPDFDocumentAnnotation> createUriLink(CPDFLinkAnnotation link) =>
      _run(() async {
        await _checkPage(link.page);
        await _checkWrite('canComment');
        final before = (await _list()).map(_id).toSet();
        final uri = (link.action as CPDFUriAction).uri;
        await _createAnnotation({
          'type': 'link',
          'pageIndex': link.page,
          'rect': link.rect.toJson(),
          'url': uri,
        });
        final values = (await getAnnotations(link.page))
            .where((v) => !before.contains(v.annotation.uuid))
            .toList();
        if (values.length != 1 ||
            values.single.annotation is! CPDFLinkAnnotation) {
          throw const FormatException('Cannot identify the created URI link.');
        }
        final actual = values.single.annotation as CPDFLinkAnnotation;
        if (actual.action is! CPDFUriAction ||
            (actual.action as CPDFUriAction).uri != uri ||
            actual.rect.toJson().toString() != link.rect.toJson().toString()) {
          throw StateError('Web SDK did not verify the requested URI link.');
        }
        return values.single;
      });

  @override
  Future<CPDFDocumentAnnotation> createPageLink(CPDFLinkAnnotation link) =>
      _run(() async {
        await _checkPage(link.page);
        final target = (link.action as CPDFGoToAction).pageIndex;
        await _checkPage(target);
        await _checkWrite('canComment');
        final before = (await _list()).map(_id).toSet();
        await _createAnnotation({
          'type': 'link',
          'pageIndex': link.page,
          'rect': link.rect.toJson(),
          'destPage': target + 1,
        });
        final values = (await getAnnotations(link.page))
            .where((value) => !before.contains(value.annotation.uuid))
            .toList();
        if (values.length != 1 ||
            values.single.annotation is! CPDFLinkAnnotation) {
          throw const FormatException('Cannot identify the created page link.');
        }
        final actual = values.single.annotation as CPDFLinkAnnotation;
        if (actual.action is! CPDFGoToAction ||
            (actual.action as CPDFGoToAction).pageIndex != target ||
            actual.rect.toJson().toString() != link.rect.toJson().toString()) {
          throw StateError('Web SDK did not verify the requested page link.');
        }
        return values.single;
      });

  @override
  Future<CPDFDocumentAnnotation> createLine(CPDFLineAnnotation line) =>
      _run(() async {
        await _checkPage(line.page);
        await _checkWrite('canComment');
        final before = (await _list()).map(_id).toSet();
        final color =
            '#${(line.borderColor.toCompatArgb32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
        await _createAnnotation({
          'type': 'line',
          'head': line.lineHeadType.name.toLowerCase(),
          'tail': line.lineTailType.name.toLowerCase(),
          'pageIndex': line.page,
          'contents': line.content,
          'rect': line.rect.toJson(),
          'linePoints': line.points!.expand((p) => p).toList(),
          'borderWidth': line.borderWidth,
          'opacity': line.borderAlpha / 255,
          'color': color,
          'borderColor': color,
          'borderStyle': 'solid',
          'dashes': <int>[],
        });
        final created = (await getAnnotations(line.page))
            .where((value) => !before.contains(value.annotation.uuid))
            .toList();
        if (created.length != 1 ||
            created.single.annotation is! CPDFLineAnnotation) {
          throw const FormatException('Cannot verify the created line.');
        }
        final actual = created.single.annotation as CPDFLineAnnotation;
        final endpoints = actual.points;
        if (endpoints == null ||
            endpoints.length != 2 ||
            endpoints.asMap().entries.any((entry) =>
                entry.value.length != 2 ||
                entry.value.asMap().entries.any((coordinate) =>
                    coordinate.value !=
                    line.points![entry.key][coordinate.key])) ||
            actual.borderWidth != line.borderWidth ||
            (actual.borderAlpha - line.borderAlpha).abs() > 0.001 ||
            actual.content != line.content ||
            actual.borderColor != line.borderColor ||
            actual.lineHeadType != line.lineHeadType ||
            actual.lineTailType != line.lineTailType) {
          throw StateError('Web SDK did not verify the requested line.');
        }
        return created.single;
      });

  @override
  Future<CPDFDocumentAnnotation> updatePolygonStyle(
          CPDFDocumentAnnotation annotation, CPDFDocumentShapeStyle style) =>
      _run(() async {
        await _checkWrite('canModify');
        final item = await _find(annotation);
        Future<CPDFDocumentAnnotation> read() async {
          final values = (await getAnnotations(annotation.annotation.page))
              .where((v) => v.annotation.uuid == annotation.annotation.uuid)
              .toList();
          if (values.length != 1 ||
              values.single.annotation is! CPDFPolygonAnnotation) {
            throw const FormatException(
                'Cannot identify unique polygon geometry.');
          }
          return values.single;
        }

        final before = (await read()).annotation as CPDFPolygonAnnotation;
        await CPDFWebReaderController._awaitMaybePromise(
            _manager().callMethod<JSAny?>(
                'setAnnotationStyles'.toJS,
                item,
                {
                  'StrokeColor': _annotationColor(style.borderColor),
                  'FillColor': _annotationColor(style.fillColor,
                      alpha: style.fillAlpha / 255),
                  'StrokeThickness': style.borderWidth,
                  'Opacity': style.borderAlpha / 255
                }.jsify()));
        final result = await read();
        final after = result.annotation as CPDFPolygonAnnotation;
        if ((after.borderColor.toCompatArgb32() & 0xFFFFFF) !=
                (style.borderColor.toCompatArgb32() & 0xFFFFFF) ||
            after.borderWidth != style.borderWidth ||
            (after.borderAlpha - style.borderAlpha).abs() > 0.001 ||
            after.vertices.toString() != before.vertices.toString() ||
            after.content != before.content ||
            after.page != before.page ||
            (after.fillAlpha - style.fillAlpha).abs() > 0.001 ||
            (style.fillAlpha != 0 &&
                (after.fillColor.toCompatArgb32() & 0xFFFFFF) !=
                    (style.fillColor.toCompatArgb32() & 0xFFFFFF))) {
          throw StateError(
              'Web SDK did not verify the requested polygon appearance.');
        }
        return result;
      });

  @override
  Future<CPDFDocumentAnnotation> updateInkStyle(
          CPDFDocumentAnnotation annotation, CPDFDocumentInkStyle style) =>
      _run(() async {
        await _checkWrite('canModify');
        final item = await _find(annotation);
        Future<CPDFDocumentAnnotation> read() async {
          final values = (await getAnnotations(annotation.annotation.page))
              .where((v) => v.annotation.uuid == annotation.annotation.uuid)
              .toList();
          if (values.length != 1 ||
              values.single.annotation is! CPDFInkAnnotation) {
            throw const FormatException('Cannot identify unique Ink geometry.');
          }
          return values.single;
        }

        final before = (await read()).annotation as CPDFInkAnnotation;
        await CPDFWebReaderController._awaitMaybePromise(
            _manager().callMethod<JSAny?>(
                'setAnnotationStyles'.toJS,
                item,
                {
                  'StrokeColor': _annotationColor(style.color),
                  'StrokeThickness': style.width,
                  'Opacity': style.alpha / 255
                }.jsify()));
        final result = await read();
        final after = result.annotation as CPDFInkAnnotation;
        if ((after.color.toCompatArgb32() & 0xFFFFFF) !=
                (style.color.toCompatArgb32() & 0xFFFFFF) ||
            after.borderWidth != style.width ||
            (after.alpha - style.alpha).abs() > 0.001 ||
            after.inkPath.toString() != before.inkPath.toString() ||
            after.content != before.content) {
          throw StateError(
              'Web SDK did not verify the requested Ink appearance.');
        }
        return result;
      });

  @override
  Future<CPDFDocumentAnnotation> updateMarkupStyle(
          CPDFDocumentAnnotation annotation, CPDFDocumentMarkupStyle style) =>
      _run(() async {
        await _checkWrite('canModify');
        final item = await _find(annotation);
        Future<CPDFDocumentAnnotation> read() async {
          final matches = (await getAnnotations(annotation.annotation.page))
              .where((v) => v.annotation.uuid == annotation.annotation.uuid)
              .toList();
          if (matches.length != 1 ||
              matches.single.annotation is! CPDFMarkupAnnotation ||
              (matches.single.annotation as CPDFMarkupAnnotation).quadPoints ==
                  null) {
            throw const FormatException(
                'Cannot identify unique markup geometry.');
          }
          return matches.single;
        }

        final before = (await read()).annotation as CPDFMarkupAnnotation;
        await _call(
            _manager(),
            'setAnnotationStyles',
            item,
            {
              'StrokeColor': _annotationColor(style.color),
              'Opacity': style.alpha / 255
            }.jsify());
        final result = await read();
        final after = result.annotation as CPDFMarkupAnnotation;
        if ((after.color.toCompatArgb32() & 0xFFFFFF) !=
                (style.color.toCompatArgb32() & 0xFFFFFF) ||
            (after.alpha - style.alpha).abs() > 0.001 ||
            after.type != before.type ||
            after.quadPoints.toString() != before.quadPoints.toString() ||
            after.content != before.content) {
          throw StateError(
              'Web SDK did not verify the requested markup appearance.');
        }
        return result;
      });

  @override
  Future<CPDFDocumentAnnotation> updateLineStyle(
          CPDFDocumentAnnotation annotation, CPDFDocumentLineStyle style) =>
      _run(() async {
        await _checkWrite('canModify');
        final item = await _find(annotation);
        Future<CPDFDocumentAnnotation> read() async {
          final values = (await getAnnotations(annotation.annotation.page))
              .where((v) => v.annotation.uuid == annotation.annotation.uuid)
              .toList();
          if (values.length != 1 ||
              values.single.annotation is! CPDFLineAnnotation) {
            throw const FormatException('Cannot identify a unique typed line.');
          }
          return values.single;
        }

        final before = (await read()).annotation as CPDFLineAnnotation;
        if (before.fillAlpha != 0) {
          throw ArgumentError(
              'Filled line endings are not supported by stroke-only updates.');
        }
        await CPDFWebReaderController._awaitMaybePromise(
            _manager().callMethod<JSAny?>(
                'setAnnotationStyles'.toJS,
                item,
                {
                  'StrokeColor': _annotationColor(style.color),
                  'StrokeThickness': style.width,
                  'Opacity': style.alpha / 255
                }.jsify()));
        final result = await read();
        final after = result.annotation as CPDFLineAnnotation;
        if ((after.borderColor.toCompatArgb32() & 0xFFFFFF) !=
                (style.color.toCompatArgb32() & 0xFFFFFF) ||
            after.borderWidth != style.width ||
            (after.borderAlpha - style.alpha).abs() > 0.001 ||
            after.points.toString() != before.points.toString() ||
            after.lineHeadType != before.lineHeadType ||
            after.lineTailType != before.lineTailType ||
            after.content != before.content) {
          throw StateError('Web SDK did not verify the requested line stroke.');
        }
        return result;
      });

  @override
  Future<CPDFDocumentAnnotation> updateShapeStyle(
          CPDFDocumentAnnotation annotation, CPDFDocumentShapeStyle style) =>
      _run(() async {
        await _checkWrite('canModify');
        final item = await _find(annotation);
        final manager = _manager();
        controller._requireFunction(manager, 'setAnnotationStyles');
        String rgb(int argb) =>
            '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
        await _call(
            manager,
            'setAnnotationStyles',
            item,
            {
              'StrokeColor': _annotationColor(style.borderColor),
              'FillColor': _annotationColor(style.fillColor,
                  alpha: style.fillAlpha / 255),
              'StrokeThickness': style.borderWidth,
              'Opacity': style.borderAlpha / 255,
            }.jsify());
        final result = await _snapshot(item);
        final json = result.annotation.toJson();
        final actual = result.annotation;
        final colorsMatch = switch (actual) {
          CPDFSquareAnnotation() => rgb(actual.borderColor.toCompatArgb32()) ==
                  rgb(style.borderColor.toCompatArgb32()) &&
              rgb(actual.fillColor.toCompatArgb32()) ==
                  rgb(style.fillColor.toCompatArgb32()),
          CPDFCircleAnnotation() => rgb(actual.borderColor.toCompatArgb32()) ==
                  rgb(style.borderColor.toCompatArgb32()) &&
              rgb(actual.fillColor.toCompatArgb32()) ==
                  rgb(style.fillColor.toCompatArgb32()),
          _ => false,
        };
        if (!colorsMatch ||
            json['borderWidth'] != style.borderWidth ||
            ((json['borderAlpha'] as num) - style.borderAlpha).abs() > 0.001 ||
            ((json['fillAlpha'] as num) - style.fillAlpha).abs() > 0.001) {
          throw StateError('Web SDK did not apply shape style.');
        }
        return result;
      });

  @override
  Future<CPDFDocumentAnnotation> updateContent(
          CPDFDocumentAnnotation annotation, String content) =>
      _run(() async {
        await _checkWrite('canModify');
        final item = await _find(annotation);
        await _call(item, 'setContents', content.toJS);
        await _call(_manager(), 'updateAnnotation', item);
        final result = await _snapshot(item);
        if (result.annotation.content != content) {
          throw StateError('The SDK did not update annotation contents.');
        }
        return result;
      });

  @override
  Future<void> deleteAnnotation(CPDFDocumentAnnotation annotation) =>
      _run(() async {
        await _checkWrite('canModify');
        final item = await _find(annotation);
        await _call(_manager(), 'deleteAnnotations', [item].toJS);
        if ((await _list()).any((value) => _same(value, item))) {
          throw StateError('The SDK did not delete the annotation.');
        }
      });

  bool _isReply(JSObject item) {
    if (_function(item, 'isReply')) {
      final value = item.callMethod<JSAny?>('isReply'.toJS)?.dartify();
      if (value is! bool) {
        throw const FormatException('Invalid reply flag.');
      }
      return value;
    }
    final parent = item.getProperty<JSAny?>('InReplyTo'.toJS);
    return parent != null &&
        (!parent.typeofEquals('string') ||
            (parent as JSString).toDart.isNotEmpty);
  }

  Future<({String id, String state})?> _stateRecord(
      JSObject parent, String model) async {
    final text = (await _call(_sdkDocument(), 'exportAnnotations'))?.dartify();
    if (text is! String) {
      throw const FormatException('Invalid state XFDF.');
    }
    final xml = web.DOMParser().parseFromString(text.toJS, 'application/xml');
    final root = xml.documentElement;
    if (root == null ||
        root.localName != 'xfdf' ||
        xml.getElementsByTagName('parsererror').length != 0) {
      throw const FormatException('Invalid state XFDF document.');
    }
    final id = _id(parent);
    final page = _pageIndex(parent);
    if ((await _list())
            .where((item) => _id(item) == id && _pageIndex(item) == page)
            .length !=
        1) {
      throw const FormatException('Ambiguous state parent identity.');
    }
    final records = <({String id, String state})>[];
    final elements = xml.getElementsByTagName('*');
    for (var index = 0; index < elements.length; index++) {
      final element = elements.item(index)!;
      if (element.parentElement?.localName != 'annots' ||
          element.getAttribute('inreplyto') != id ||
          int.tryParse(element.getAttribute('page') ?? '') != page ||
          element.getAttribute('statemodel')?.toLowerCase() !=
              model.toLowerCase()) {
        continue;
      }
      final name = element.getAttribute('name');
      final state = element.getAttribute('state');
      if (element.namespaceURI != root.namespaceURI ||
          element.parentElement?.namespaceURI != root.namespaceURI ||
          name == null ||
          name.isEmpty ||
          state == null ||
          state.isEmpty) {
        throw const FormatException('Invalid state record.');
      }
      records.add((id: name, state: state.toLowerCase()));
    }
    if (records.length > 1) {
      throw const FormatException(
          'Multiple state records have no unambiguous current value.');
    }
    return records.singleOrNull;
  }

  Future<String> _readState(
      CPDFDocumentAnnotation annotation, String model) async {
    final record = await _stateRecord(await _find(annotation), model);
    if (record == null) {
      throw CPDFReaderException(
          code: 'capability_unavailable',
          message: 'No explicit state record is available.',
          stage: 'document',
          platform: platform);
    }
    return record.state;
  }

  Future<void> _writeState(
      CPDFDocumentAnnotation annotation, String model, String state) async {
    await _checkWrite('canComment');
    final parent = await _find(annotation);
    final before = await _stateRecord(parent, model);
    if (before == null) {
      final manager = _manager();
      controller._requireFunction(manager, 'updateAnnotationState');
      await CPDFWebReaderController._awaitMaybePromise(
          manager.callMethod<JSAny?>('updateAnnotationState'.toJS, parent,
              state.toUpperCase().toJS, model.toJS));
    } else {
      final matches = _objects(await _call(parent, 'getReplies'))
          .where((item) => _id(item) == before.id)
          .toList();
      if (matches.length != 1 || !_function(matches.single, 'setState')) {
        throw CPDFReaderException(
            code: 'capability_unavailable',
            message: 'The state record has no public setter.',
            stage: 'document',
            platform: platform);
      }
      await _call(matches.single, 'setState', state.toUpperCase().toJS);
    }
    if ((await _stateRecord(parent, model))?.state != state) {
      throw const FormatException('The SDK did not apply the requested state.');
    }
  }

  @override
  Future<CPDFAnnotationMarkState> getMarkState(
          CPDFDocumentAnnotation annotation) =>
      _run(() async {
        final state = await _readState(annotation, 'Marked');
        return CPDFAnnotationMarkState.values.firstWhere(
            (value) => value.name == state,
            orElse: () => throw const FormatException('Unknown mark state.'));
      });

  @override
  Future<CPDFAnnotationMarkState> setMarkState(
          CPDFDocumentAnnotation annotation, CPDFAnnotationMarkState state) =>
      _run(() async {
        await _writeState(annotation, 'Marked', state.name);
        return getMarkState(annotation);
      });

  @override
  Future<CPDFAnnotationReviewState> getReviewState(
          CPDFDocumentAnnotation annotation) =>
      _run(() async {
        final state = await _readState(annotation, 'Review');
        return CPDFAnnotationReviewState.values
            .where((value) => value != CPDFAnnotationReviewState.error)
            .firstWhere((value) => value.name == state,
                orElse: () =>
                    throw const FormatException('Unknown review state.'));
      });

  @override
  Future<CPDFAnnotationReviewState> setReviewState(
          CPDFDocumentAnnotation annotation, CPDFAnnotationReviewState state) =>
      _run(() async {
        await _writeState(annotation, 'Review', state.name);
        return getReviewState(annotation);
      });

  Future<List<JSObject>> _replyObjects(JSObject parent) async {
    final values = _objects(await _call(parent, 'getReplies'));
    final result = <JSObject>[];
    for (final value in values) {
      // State replies are not editable plain comments.
      if (_function(value, 'getStatus')) {
        final status = (await _call(value, 'getStatus'))?.dartify();
        if (status != null && status is! String) {
          throw const FormatException('Invalid reply status.');
        }
        if (status != null && status != '') {
          continue;
        }
      }
      result.add(value);
    }
    if (result.isEmpty) {
      return result;
    }
    final text = (await _call(_sdkDocument(), 'exportAnnotations'))?.dartify();
    if (text is! String) {
      throw const FormatException('Invalid XFDF reply classification data.');
    }
    final xml = web.DOMParser().parseFromString(text.toJS, 'application/xml');
    final root = xml.documentElement;
    if (root == null ||
        root.localName != 'xfdf' ||
        xml.getElementsByTagName('parsererror').length != 0) {
      throw const FormatException(
          'Invalid XFDF reply classification document.');
    }
    final page = CPDFWebAnnotationCodec.sdkInteger(_pageIndex(parent));
    if (page == null) {
      throw const FormatException('Invalid reply parent page.');
    }
    final parentId = _id(parent);
    final records = <String, List<bool>>{};
    final elements = xml.getElementsByTagName('*');
    for (var index = 0; index < elements.length; index++) {
      final element = elements.item(index)!;
      if (element.parentElement?.localName != 'annots' ||
          element.getAttribute('inreplyto') != parentId ||
          int.tryParse(element.getAttribute('page') ?? '') != page) {
        continue;
      }
      if (element.namespaceURI != root.namespaceURI ||
          element.parentElement?.namespaceURI != root.namespaceURI) {
        throw const FormatException('Invalid XFDF reply record namespace.');
      }
      final name = element.getAttribute('name');
      if (name == null || name.isEmpty) {
        throw const FormatException('XFDF reply record has no identity.');
      }
      final stateRecord =
          (element.getAttribute('statemodel') ?? '').isNotEmpty ||
              (element.getAttribute('state') ?? '').isNotEmpty;
      (records[name] ??= []).add(stateRecord);
    }
    return result.where((value) {
      final matches = records[_id(value)] ?? const <bool>[];
      if (matches.contains(true) && matches.length != 1) {
        throw const FormatException('Ambiguous XFDF state reply identity.');
      }
      return !matches.contains(true);
    }).toList();
  }

  CPDFDocumentReply _replySnapshot(
      JSObject value, JSObject parentObject, int page) {
    final parentId = _id(parentObject);
    String? field(String key) {
      final raw = value.getProperty<JSAny?>(key.toJS);
      if (raw == null) {
        return null;
      }
      if (!raw.typeofEquals('string')) {
        throw FormatException('Invalid reply $key.');
      }
      return (raw as JSString).toDart;
    }

    final parent = field('InReplyTo');
    final content = value.callMethod<JSString>('getContents'.toJS).toDart;
    final author = field('Author');
    if (parent != parentId) {
      throw const FormatException('Invalid reply fields or parent identity.');
    }
    final snapshot = CPDFDocumentReply(
        id: _id(value),
        parentId: parentId,
        pageIndex: page,
        content: content,
        author: author ?? '');
    _replyObjectsByHandle[snapshot] = (parentObject, value);
    return snapshot;
  }

  Future<JSObject> _replyParent(String id, int page) => _findById(id, page);

  @override
  Future<List<CPDFDocumentReply>> getReplies(CPDFDocumentAnnotation parent) =>
      _run(() async {
        final item = await _find(parent);
        return (await _replyObjects(item))
            .map((value) => _replySnapshot(value, item, parent.annotation.page))
            .toList();
      });

  @override
  Future<CPDFDocumentReply> addReply(
          CPDFDocumentAnnotation parent, String content, String author) =>
      _run(() async {
        await _checkWrite('canComment');
        final item = await _find(parent);
        final created = await _call(
            _manager(), 'createAnnotationReply', item, content.toJS);
        if (created == null || !created.typeofEquals('object')) {
          throw const FormatException('SDK did not return the created reply.');
        }
        final object = created as JSObject;
        if (author.isNotEmpty) {
          object.setProperty('Author'.toJS, author.toJS);
          await _call(_manager(), 'updateAnnotation', object);
        }
        final reply = _replySnapshot(object, item, parent.annotation.page);
        if (reply.content != content) {
          throw StateError('SDK did not create requested reply contents.');
        }
        return reply;
      });

  Future<JSObject> _findReplyObject(CPDFDocumentReply reply) async {
    final bound = _replyObjectsByHandle[reply];
    final parent =
        bound?.$1 ?? await _replyParent(reply.parentId, reply.pageIndex);
    if (!(await _list()).any((item) => _same(item, parent))) {
      throw StateError('Reply parent no longer exists.');
    }
    final objects = await _replyObjects(parent);
    if (bound != null) {
      final exact = objects.where((item) => _same(item, bound.$2)).toList();
      if (exact.length == 1) {
        return exact.single;
      }
      throw StateError('The queried SDK reply object no longer exists.');
    }
    final matches = objects.where((r) => _id(r) == reply.id).toList();
    if (matches.length != 1) {
      throw StateError('Reply no longer exists.');
    }
    return matches.single;
  }

  @override
  Future<CPDFDocumentReply> updateReply(
          CPDFDocumentReply reply, String content) =>
      _run(() async {
        await _checkWrite('canModify');
        final item = await _findReplyObject(reply);
        await _call(item, 'setContents', content.toJS);
        await _call(_manager(), 'updateAnnotation', item);
        final updated = _replySnapshot(
            item,
            _replyObjectsByHandle[reply]?.$1 ??
                await _replyParent(reply.parentId, reply.pageIndex),
            reply.pageIndex);
        if (updated.content != content) {
          throw StateError('SDK did not update reply contents.');
        }
        return updated;
      });

  @override
  Future<void> deleteReply(CPDFDocumentReply reply) => _run(() async {
        await _checkWrite('canModify');
        final item = await _findReplyObject(reply);
        await _call(_manager(), 'deleteAnnotations', [item].toJS);
        final parent = _replyObjectsByHandle[reply]?.$1 ??
            await _replyParent(reply.parentId, reply.pageIndex);
        if ((await _replyObjects(parent)).any((r) => _same(r, item))) {
          throw StateError('SDK did not delete the reply.');
        }
      });

  @override
  Future<String> exportXfdf({required bool forms}) => _run(() async {
        final value = await _call(
            _sdkDocument(), forms ? 'exportWidgetsXfdf' : 'exportAnnotations');
        final text = value?.dartify();
        if (text is! String) {
          throw const FormatException('Invalid XFDF result.');
        }
        final xml =
            web.DOMParser().parseFromString(text.toJS, 'application/xml');
        final root = xml.documentElement;
        if (xml.getElementsByTagName('parsererror').length != 0 ||
            root == null ||
            root.localName != 'xfdf' ||
            (root.namespaceURI != null &&
                root.namespaceURI != 'http://ns.adobe.com/xfdf/')) {
          throw const FormatException(
              'SDK export did not return well-formed XFDF XML.');
        }
        return text;
      });

  @override
  Future<void> prepareXfdfImport(String text, {required bool forms}) =>
      _run(() async {
        // 2.9.4 exposes the method but its import promise does not settle for
        // either SDK-produced widgets or standard XFDF fields. Keep it gated.
        if (forms) {
          unsupported(CPDFDocumentOperation.importFormXfdf);
        }
        // Validate XML before invoking the SDK; malformed inputs may otherwise
        // resolve without applying data or leave the runtime in an invalid state.
        final xml =
            web.DOMParser().parseFromString(text.toJS, 'application/xml');
        final root = xml.documentElement;
        if (xml.getElementsByTagName('parsererror').length != 0 ||
            root == null ||
            root.localName != 'xfdf' ||
            (root.namespaceURI != null &&
                root.namespaceURI != 'http://ns.adobe.com/xfdf/')) {
          throw ArgumentError('Expected a well-formed XFDF XML document.');
        }
        for (var index = 0; index < root.children.length; index++) {
          final child = root.children.item(index)!;
          if ({'annots', 'widgets', 'fields'}.contains(child.localName) &&
              child.namespaceURI != root.namespaceURI) {
            throw ArgumentError(
                'XFDF data containers must use the root namespace.');
          }
          if ({'widgets', 'fields'}.contains(child.localName) &&
              child.children.length > 0) {
            throw ArgumentError(
                'Form data cannot be imported through the annotation domain.');
          }
        }
        final pageCount = await controller.getPageCount();
        final elements = xml.getElementsByTagName('*');
        for (var index = 0; index < elements.length; index++) {
          final element = elements.item(index)!;
          if ({'annots', 'widgets', 'fields'}.contains(element.localName) &&
              element.namespaceURI == root.namespaceURI &&
              element.parentElement?.isSameNode(root) != true) {
            throw ArgumentError(
                'XFDF data containers must be direct children of xfdf.');
          }
          final container = element.parentElement?.localName;
          if (container != 'annots' && container != 'widgets') {
            continue;
          }
          if (element.namespaceURI != root.namespaceURI ||
              element.parentElement?.namespaceURI != root.namespaceURI) {
            throw ArgumentError('XFDF records must use the root namespace.');
          }
          final page = int.tryParse(element.getAttribute('page') ?? '');
          if (page == null || page < 0 || page >= pageCount) {
            throw ArgumentError(
                'XFDF annotation/widget page is outside this document.');
          }
          final rect = element.getAttribute('rect');
          if (rect != null) {
            final values =
                rect.split(',').map((v) => double.tryParse(v.trim())).toList();
            if (values.length != 4 ||
                values.any((v) => v == null || !v.isFinite)) {
              throw ArgumentError(
                  'XFDF rectangle must contain four finite numbers.');
            }
          }
        }
        await _checkWrite(forms ? 'canFillForm' : 'canComment');
      });

  @override
  Future<void> importXfdf(String text, {required bool forms}) => _run(() async {
        if (forms) {
          unsupported(CPDFDocumentOperation.importFormXfdf);
        }
        final requested = _xfdfAnnotationRecords(text);
        final requestedNames = <String, int>{};
        for (final record in requested) {
          if (record.name case final name?) {
            requestedNames.update(name, (count) => count + 1,
                ifAbsent: () => 1);
          }
        }
        // WebViewer 3.0.0 exposes the object-model import on the annotation
        // manager and returns the created SDK handles. Use that path so the
        // viewer list and the document export observe the same import.
        final imported =
            await _call(_manager(), 'importAnnotations', text.toJS);
        // importAnnotations resolves after the command is accepted, while the
        // annotation list is refreshed asynchronously by the document viewer.
        await _call(_viewer, 'getAnnotationsLoadedPromise');
        if (requested.isEmpty) {
          return;
        }
        final actual = _xfdfAnnotationRecords(await exportXfdf(forms: false),
            exported: true);
        // In a batch with repeated names, WebViewer can assign a new ID to a
        // later record. Only IDs returned by this import may justify that
        // remap; matching against unrelated annotations can hide partial loss.
        final importedIds = <String, (String, int)>{};
        final repeatedImportedIds = <String>{};
        if (requestedNames.values.any((count) => count > 1) &&
            imported != null &&
            imported.typeofEquals('object') &&
            (imported as JSObject)
                    .getProperty<JSAny?>('length'.toJS)
                    ?.typeofEquals('number') ==
                true) {
          for (final annotation in _objects(imported)) {
            final name = _id(annotation);
            if (requestedNames.containsKey(name)) {
              continue;
            }
            final type =
                annotation.getProperty<JSAny?>('elementName'.toJS)?.dartify();
            if (type is String) {
              if (importedIds.containsKey(name)) {
                repeatedImportedIds.add(name);
              }
              importedIds[name] = (type.toLowerCase(), _pageIndex(annotation));
            }
          }
        }
        // Match one-to-one, reserving named identities first. Augmenting paths
        // can reassign earlier wildcard matches when plain-content constraints
        // overlap; a greedy consume-first match can incorrectly reject valid XML.
        final requests = [
          ...requested.where((value) => value.name != null),
          ...requested.where((value) => value.name == null),
        ];
        final candidates = <(String, int, String?), List<int>>{};
        final renamedCandidates =
            <(String, int, (double, double, double, double)), List<int>>{};
        final exportedNames = <String, int>{};
        if (importedIds.isNotEmpty) {
          for (final record in actual) {
            if (record.name case final name?) {
              exportedNames.update(name, (count) => count + 1,
                  ifAbsent: () => 1);
            }
          }
        }
        for (var i = 0; i < actual.length; i++) {
          final record = actual[i];
          candidates.putIfAbsent(
              (record.type, record.pageIndex, null), () => []).add(i);
          if (record.name != null) {
            candidates.putIfAbsent(
                (record.type, record.pageIndex, record.name), () => []).add(i);
          }
          if (record.rect case final rect?
              when importedIds[record.name] ==
                      (record.type, record.pageIndex) &&
                  !repeatedImportedIds.contains(record.name) &&
                  exportedNames[record.name] == 1) {
            renamedCandidates.putIfAbsent(
                (record.type, record.pageIndex, rect), () => []).add(i);
          }
        }
        Iterable<int> matchingCandidates(
            _WebXfdfAnnotationRecord record) sync* {
          yield* candidates[(record.type, record.pageIndex, record.name)] ??
              const <int>[];
          if (record.rect case final rect?
              when (requestedNames[record.name] ?? 0) > 1 &&
                  record.contents != null) {
            yield* renamedCandidates[(record.type, record.pageIndex, rect)] ??
                const <int>[];
          }
        }

        final owners = List<int?>.filled(actual.length, null);
        final assignments = List<int?>.filled(requests.length, null);
        bool match(int root) {
          final queue = <int>[root];
          final parents = <int, int>{};
          final seenRequests = <int>{root};
          final seenActual = <int>{};
          for (var cursor = 0; cursor < queue.length; cursor++) {
            final requestIndex = queue[cursor];
            final request = requests[requestIndex];
            for (final i in matchingCandidates(request)) {
              if ((request.contents != null &&
                      actual[i].contents != request.contents) ||
                  !seenActual.add(i)) {
                continue;
              }
              final owner = owners[i];
              if (owner != null) {
                if (seenRequests.add(owner)) {
                  parents[owner] = requestIndex;
                  queue.add(owner);
                }
                continue;
              }
              var target = i;
              var current = requestIndex;
              while (true) {
                final previous = assignments[current];
                assignments[current] = target;
                owners[target] = current;
                if (previous == null) {
                  return true;
                }
                target = previous;
                current = parents[current]!;
              }
            }
          }
          return false;
        }

        final missing = <_WebXfdfAnnotationRecord>[];
        for (var i = 0; i < requests.length; i++) {
          if (!match(i)) {
            missing.add(requests[i]);
          }
        }
        if (missing.isNotEmpty) {
          throw CPDFReaderException(
            code: 'operation_failed',
            platform: platform,
            stage: 'document',
            message:
                'Web SDK import omitted or did not preserve the plain contents of '
                '${missing.length} XFDF annotation record(s). '
                'The document may already have changed; query it again.',
            cause: List.unmodifiable(
                missing.map((record) => Map<String, Object?>.unmodifiable({
                      'type': record.type,
                      'pageIndex': record.pageIndex,
                      'name': record.name,
                      if (record.contents != null) 'hasPlainContents': true,
                    }))),
          );
        }
      });

  List<_WebXfdfAnnotationRecord> _xfdfAnnotationRecords(String text,
      {bool exported = false}) {
    final xml = web.DOMParser().parseFromString(text.toJS, 'application/xml');
    final root =
        xml.documentElement!; // Import preflight/export validated the XML root.
    final records = <_WebXfdfAnnotationRecord>[];
    for (var i = 0; i < root.children.length; i++) {
      final container = root.children.item(i)!;
      if (container.localName != 'annots' ||
          container.namespaceURI != root.namespaceURI) {
        continue;
      }
      for (var j = 0; j < container.children.length; j++) {
        final record = container.children.item(j)!;
        final pageIndex = int.tryParse(record.getAttribute('page') ?? '');
        if (record.namespaceURI != root.namespaceURI ||
            pageIndex == null ||
            pageIndex < 0) {
          throw const FormatException(
              'Invalid XFDF annotation record during import verification.');
        }
        final name = record.getAttribute('name');
        final plainContents = <web.Element>[];
        var hasContentsElement = false;
        for (var k = 0; k < record.children.length; k++) {
          final child = record.children.item(k)!;
          hasContentsElement |= child.localName == 'contents' ||
              child.localName == 'contents-richtext';
          if (child.localName == 'contents' &&
              child.namespaceURI == root.namespaceURI) {
            plainContents.add(child);
          }
        }
        // Compare explicit plain text (including CDATA/entities), never infer
        // rich-text semantics or choose between ambiguous contents elements.
        final contents = plainContents.length == 1 &&
                plainContents.single.children.length == 0
            ? plainContents.single.textContent ?? ''
            // SDK 2.9.4 omits contents for empty text on export. Rich/structured
            // or foreign contents are not treated as known empty text.
            : exported && !hasContentsElement
                ? ''
                : null;
        final coordinates = record
            .getAttribute('rect')
            ?.split(',')
            .map((value) => double.tryParse(value.trim()))
            .toList();
        final rect = coordinates != null &&
                coordinates.length == 4 &&
                coordinates.every((value) => value != null && value.isFinite)
            ? (
                coordinates[0]!,
                coordinates[1]!,
                coordinates[2]!,
                coordinates[3]!
              )
            : null;
        records.add((
          type: record.localName.toLowerCase(),
          pageIndex: pageIndex,
          name: name == null || name.isEmpty ? null : name,
          contents: contents,
          rect: rect,
        ));
      }
    }
    return records;
  }

  @override
  Future<List<CPDFOutline>> getOutlines() async {
    CPDFOutline convert(CPDFWebOutline value, int level) => CPDFOutline(
          uuid: '',
          title: value.title,
          level: level,
          action: value.url == null ? null : CPDFUriAction(uri: value.url!),
          destination: value.pageIndex == null
              ? null
              : CPDFDestination(
                  pageIndex: value.pageIndex!,
                  // getOutline() omits destination mode and zoom in SDK 2.9.4.
                  // Keep the legacy unspecified zoom (0), never infer a scale.
                  positionX: value.destinationX ?? 0,
                  positionY: value.destinationY ?? 0,
                  isPositionXKnown: value.destinationX != null,
                  isPositionYKnown: value.destinationY != null,
                  isZoomKnown: false,
                ),
          childList:
              value.children.map((child) => convert(child, level + 1)).toList(),
        );
    return (await controller.getOutlines())
        .map((value) => convert(value, 0))
        .toList();
  }
}
