// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/annotation/cpdf_annotation.dart';
import 'package:compdfkit_flutter/annotation/cpdf_annotation_registry.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_widget_registry.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';

/// Method names the native reader uses to emit interception events.
///
/// The Android constants in `CPDFConstants.ViewerEvent` and the iOS constants
/// in `CPDFConstants` must match these values exactly.
///
/// Since 3.3.0.
class CPDFReaderEventNames {
  const CPDFReaderEventNames._();

  /// Emitted when a note or link annotation action is intercepted.
  static const String interceptAnnotationAction = 'onInterceptAnnotationAction';

  /// Emitted when a form widget action is intercepted.
  static const String interceptWidgetAction = 'onInterceptWidgetAction';
}

/// Payload keys shared by interception events.
///
/// Both platforms encode the intercepted object with their annotation or
/// widget codec, so these keys are the same ones used by
/// [CPDFAnnotation.fromJson] and [CPDFWidget.fromJson].
///
/// Since 3.3.0.
class CPDFReaderEventKeys {
  const CPDFReaderEventKeys._();

  static const String type = 'type';
  static const String page = 'page';
  static const String uuid = 'uuid';
}

/// Typed payload of [CPDFReaderEventNames.interceptAnnotationAction].
///
/// example:
/// ```dart
/// CPDFReaderWidget(
///   document: documentPath,
///   configuration: config,
///   onCreated: (controller) {},
///   onTypedInterceptAnnotationActionCallback: (event) {
///     if (event.type == CPDFAnnotationType.link) {
///       debugPrint('Link tapped on page ${event.page}');
///     }
///   },
/// );
/// ```
///
/// Since 3.3.0.
class CPDFAnnotationActionEvent {
  const CPDFAnnotationActionEvent({
    required this.type,
    required this.page,
    this.uuid,
    required this.annotation,
  });

  /// The annotation type whose default action was intercepted.
  final CPDFAnnotationType type;

  /// The zero-based page index of the annotation.
  final int page;

  /// The native annotation UUID, or `null` when the native side sent none.
  final String? uuid;

  /// The decoded annotation, the same object the legacy callback receives.
  final CPDFAnnotation annotation;

  /// The annotation type name, such as `note` or `link`.
  String get action => type.name;

  /// Decodes a native event payload.
  ///
  /// Throws [FormatException] when [map] is not a map.
  factory CPDFAnnotationActionEvent.fromMap(Object? map) {
    final json = _asJson(map, CPDFReaderEventNames.interceptAnnotationAction);
    final annotation = CPDFAnnotationRegistry.fromJson(json);
    return CPDFAnnotationActionEvent(
      type: annotation.type,
      page: _asPage(json[CPDFReaderEventKeys.page]),
      uuid: _asUuid(json[CPDFReaderEventKeys.uuid]),
      annotation: annotation,
    );
  }
}

/// Typed payload of [CPDFReaderEventNames.interceptWidgetAction].
///
/// Since 3.3.0.
class CPDFWidgetActionEvent {
  const CPDFWidgetActionEvent({
    required this.type,
    required this.page,
    this.uuid,
    required this.widget,
  });

  /// The form field type whose default action was intercepted.
  final CPDFFormType type;

  /// The zero-based page index of the widget.
  final int page;

  /// The native widget UUID, or `null` when the native side sent none.
  final String? uuid;

  /// The decoded widget, the same object the legacy callback receives.
  final CPDFWidget widget;

  /// The form field type name, such as `textField` or `signaturesFields`.
  String get action => type.name;

  /// Decodes a native event payload.
  ///
  /// Throws [FormatException] when [map] is not a map.
  factory CPDFWidgetActionEvent.fromMap(Object? map) {
    final json = _asJson(map, CPDFReaderEventNames.interceptWidgetAction);
    final widget = CPDFWidgetRegistry.fromJson(json);
    return CPDFWidgetActionEvent(
      type: widget.type,
      page: _asPage(json[CPDFReaderEventKeys.page]),
      uuid: _asUuid(json[CPDFReaderEventKeys.uuid]),
      widget: widget,
    );
  }
}

/// Callback receiving a typed [CPDFAnnotationActionEvent].
///
/// Since 3.3.0.
typedef CPDFOnTypedInterceptAnnotationActionCallback = void Function(
  CPDFAnnotationActionEvent event,
);

/// Callback receiving a typed [CPDFWidgetActionEvent].
///
/// Since 3.3.0.
typedef CPDFOnTypedInterceptWidgetActionCallback = void Function(
  CPDFWidgetActionEvent event,
);

/// Effective annotation-action interception rules.
///
/// This is the single place where the legacy `interceptNoteAction` /
/// `interceptLinkAction` switches are bridged to the newer
/// `interceptAllAnnotationActions` / `interceptAnnotationActions` fields:
///
/// - When either new field is set, the new fields decide and the legacy
///   switches are ignored. An unset new field falls back to `false` / empty.
/// - Otherwise the legacy switches decide: `interceptNoteAction` maps to
///   [CPDFAnnotationType.note] and `interceptLinkAction` to
///   [CPDFAnnotationType.link].
///
/// Only note and link annotations have default actions that can be
/// intercepted; other types stay SDK selection or editing gestures.
///
/// Since 3.3.0.
class CPDFInterceptionPolicy {
  const CPDFInterceptionPolicy._({
    required this.interceptNoteAction,
    required this.interceptLinkAction,
    required this.usesNewFields,
    required this.interceptAll,
    required this.types,
  });

  /// Builds the policy from the public configuration fields.
  factory CPDFInterceptionPolicy.fromFields({
    bool interceptNoteAction = false,
    bool interceptLinkAction = false,
    bool? interceptAllAnnotationActions,
    List<CPDFAnnotationType>? interceptAnnotationActions,
  }) {
    final usesNewFields = interceptAllAnnotationActions != null ||
        interceptAnnotationActions != null;
    final List<CPDFAnnotationType> types;
    if (usesNewFields) {
      types = List.unmodifiable(interceptAnnotationActions ?? const []);
    } else {
      types = List.unmodifiable([
        if (interceptNoteAction) CPDFAnnotationType.note,
        if (interceptLinkAction) CPDFAnnotationType.link,
      ]);
    }
    return CPDFInterceptionPolicy._(
      interceptNoteAction: interceptNoteAction,
      interceptLinkAction: interceptLinkAction,
      usesNewFields: usesNewFields,
      interceptAll: usesNewFields && (interceptAllAnnotationActions ?? false),
      types: types,
    );
  }

  /// Reads the policy from serialized `annotationsConfig` JSON.
  ///
  /// Unknown annotation type names are ignored.
  factory CPDFInterceptionPolicy.fromJson(Map<String, dynamic> json) {
    final rawTypes = json[_keyTypes];
    return CPDFInterceptionPolicy.fromFields(
      interceptNoteAction: json[_keyLegacyNote] == true,
      interceptLinkAction: json[_keyLegacyLink] == true,
      interceptAllAnnotationActions: json[_keyAll] as bool?,
      interceptAnnotationActions: rawTypes is List
          ? rawTypes
              .map((name) => CPDFAnnotationType.values
                  .where((type) => type.name == name)
                  .firstOrNull)
              .whereType<CPDFAnnotationType>()
              .toList()
          : null,
    );
  }

  static const String _keyLegacyNote = 'interceptNoteAction';
  static const String _keyLegacyLink = 'interceptLinkAction';
  static const String _keyAll = 'interceptAllAnnotationActions';
  static const String _keyTypes = 'interceptAnnotationActions';

  /// The legacy note switch, kept so native SDKs still receive it.
  final bool interceptNoteAction;

  /// The legacy link switch, kept so native SDKs still receive it.
  final bool interceptLinkAction;

  /// Whether the configuration set either of the new fields.
  final bool usesNewFields;

  /// Whether every supported annotation action is intercepted.
  final bool interceptAll;

  /// Annotation types whose default action is intercepted.
  final List<CPDFAnnotationType> types;

  /// Whether the default action of [type] is intercepted.
  bool intercepts(CPDFAnnotationType type) {
    if (type != CPDFAnnotationType.note && type != CPDFAnnotationType.link) {
      return false;
    }
    return interceptAll || types.contains(type);
  }

  /// The interception keys of `annotationsConfig` sent to native SDKs.
  ///
  /// The legacy keys are always written. The new keys are written only when
  /// the configuration set a new field, so native SDKs keep their legacy
  /// behavior for configurations that only use the legacy switches.
  Map<String, dynamic> toJson() => <String, dynamic>{
        _keyLegacyNote: interceptNoteAction,
        _keyLegacyLink: interceptLinkAction,
        if (usesNewFields) ...{
          _keyAll: interceptAll,
          _keyTypes: types.map((type) => type.name).toList(),
        },
      };
}

/// Routes interception events from the native reader to callbacks.
///
/// [CPDFReaderWidgetController] uses this for its channel; it can also be used
/// directly to test interception callbacks without a reader widget.
///
/// For each event the legacy callback runs first, then the typed callback.
/// Both receive the same decoded annotation or widget.
///
/// Since 3.3.0.
class CPDFReaderInterceptEventDispatcher {
  const CPDFReaderInterceptEventDispatcher({
    this.onInterceptAnnotationAction,
    this.onTypedInterceptAnnotationAction,
    this.onInterceptWidgetAction,
    this.onTypedInterceptWidgetAction,
  });

  final void Function(CPDFAnnotation annotation)? onInterceptAnnotationAction;
  final CPDFOnTypedInterceptAnnotationActionCallback?
      onTypedInterceptAnnotationAction;
  final void Function(CPDFWidget widget)? onInterceptWidgetAction;
  final CPDFOnTypedInterceptWidgetActionCallback? onTypedInterceptWidgetAction;

  /// Whether [method] is an interception event name.
  static bool handles(String method) =>
      method == CPDFReaderEventNames.interceptAnnotationAction ||
      method == CPDFReaderEventNames.interceptWidgetAction;

  /// Dispatches one native event. Returns whether [method] was recognized.
  bool dispatch(String method, Object? arguments) {
    switch (method) {
      case CPDFReaderEventNames.interceptAnnotationAction:
        if (onInterceptAnnotationAction == null &&
            onTypedInterceptAnnotationAction == null) {
          return true;
        }
        final event = CPDFAnnotationActionEvent.fromMap(arguments);
        onInterceptAnnotationAction?.call(event.annotation);
        onTypedInterceptAnnotationAction?.call(event);
        return true;
      case CPDFReaderEventNames.interceptWidgetAction:
        if (onInterceptWidgetAction == null &&
            onTypedInterceptWidgetAction == null) {
          return true;
        }
        final event = CPDFWidgetActionEvent.fromMap(arguments);
        onInterceptWidgetAction?.call(event.widget);
        onTypedInterceptWidgetAction?.call(event);
        return true;
      default:
        return false;
    }
  }
}

Map<String, dynamic> _asJson(Object? value, String event) {
  if (value is! Map) {
    throw FormatException('$event payload must be a map.', value);
  }
  return Map<String, dynamic>.from(value);
}

int _asPage(Object? value) {
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

String? _asUuid(Object? value) {
  final uuid = value?.toString();
  if (uuid == null || uuid.isEmpty) {
    return null;
  }
  return uuid;
}
