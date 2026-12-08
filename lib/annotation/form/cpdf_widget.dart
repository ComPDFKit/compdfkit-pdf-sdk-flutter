// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:convert';
import 'dart:ui';

import 'package:compdfkit_flutter/annotation/form/cpdf_widget_fields.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';

import '../../util/cpdf_rectf.dart';
import '../../util/extension/cpdf_color_extension.dart';

/// Base model for a PDF form field (widget).
///
/// This model describes the common properties for all PDF form widgets and is
/// used as the base data structure when reading/writing form field information.
///
/// Key properties:
/// - [type]: The form field type.
/// - [title]: The field name/title.
/// - [page]: The page index where the widget is located.
/// - [uuid]: The unique identifier of this widget.
/// - [createDate]: The creation time, if available.
/// - [rect]: The widget bounds in page coordinates.
/// - [borderColor]/[fillColor]/[borderWidth]: Appearance settings.
/// - [isRequired]: Whether the field is marked as required (read-only).
///
/// Serialization:
/// - Use [CPDFWidget.fromJson] to create an instance from a JSON map.
/// - Use [toJson] to convert this instance to a JSON map.
///
/// {@category forms}
class CPDFWidget {
  final CPDFFormType type;
  String title;
  final int page;
  final String uuid;

  /// SDK-reported creation time; null when unavailable.
  /// The current iOS SDK dependency has no public creation-time getter; on iOS,
  /// this field retains the legacy modification-time fallback for 3.2.1
  /// compatibility. Prefer [modifyDate] when reading modification timestamps.
  final DateTime? createDate;

  /// SDK-reported last modification time, independent of [createDate].
  /// Null when the backend does not expose a reliable modification timestamp.
  /// Browser Web 2.9.4 does not report this timestamp through its public snapshot.
  /// **Since:** 3.3.0
  final DateTime? modifyDate;
  final CPDFRectF rect;
  Color borderColor;
  Color fillColor;
  double borderWidth;

  /// SDK-reported read-only state; null when the backend cannot report it.
  /// **Since:** 3.3.0
  final bool? isReadOnly;

  /// Whether the bridge obtained a usable value from the current SDK field.
  /// Null means availability was not reported; false means the read was unavailable.
  /// This is not a validation result or a guarantee of saved-file persistence.
  /// **Since:** 3.3.0
  final bool? isValueKnown;

  /// Whether the form field is marked as required (PDF field flag `Ff` bit 2).
  ///
  /// The value is read from the native document and is read-only: changing it
  /// is not supported, and it is ignored when the widget is written back.
  /// Viewers do not enforce it, so apps should check required fields
  /// themselves before submitting a form. It defaults to `false` when the
  /// flag is absent or cannot be read. Push buttons may carry the flag, but
  /// it has no practical meaning for them.
  ///
  /// Neither platform reads it from a write payload, so `updateWidget`,
  /// `addWidgets` and `showWidgetPropertiesView` leave it out of what they
  /// send. [toJson] still reports it to keep the serialized shape stable.
  /// See [CPDFWidgetFields.readOnlyKeys].
  ///
  /// Since: 3.2.1
  final bool isRequired;

  CPDFWidget({
    required this.type,
    required this.title,
    required this.page,
    required this.rect,
    this.uuid = '',
    this.createDate,
    this.modifyDate,
    required this.borderColor,
    required this.fillColor,
    this.borderWidth = 0,
    this.isReadOnly,
    this.isValueKnown,
    this.isRequired = false,
  });

  /// Builds the common part of a widget from already parsed [fields].
  ///
  /// The concrete widgets use it so that the common keys are parsed in one
  /// place, [CPDFWidgetFields.fromJson]. [type] overrides the parsed type for
  /// widgets whose type is fixed.
  ///
  /// Since v3.3.0
  CPDFWidget.fromFields(CPDFWidgetFields fields, {CPDFFormType? type})
      : type = type ?? fields.type,
        title = fields.title,
        page = fields.page,
        uuid = fields.uuid,
        createDate = fields.createDate,
        modifyDate = fields.modifyDate,
        rect = fields.rect,
        borderColor = fields.borderColor,
        fillColor = fields.fillColor,
        borderWidth = fields.borderWidth,
        isReadOnly = fields.isReadOnly,
        isValueKnown = fields.isValueKnown,
        isRequired = fields.isRequired;

  factory CPDFWidget.fromJson(Map<String, dynamic> json) {
    return CPDFWidget.fromFields(CPDFWidgetFields.fromJson(json));
  }

  Map<String, dynamic> toJson() => {
        CPDFWidgetFields.keyType: type.name,
        CPDFWidgetFields.keyTitle: title,
        CPDFWidgetFields.keyPage: page,
        CPDFWidgetFields.keyUuid: uuid,
        CPDFWidgetFields.keyCreateDate: createDate?.millisecondsSinceEpoch,
        CPDFWidgetFields.keyModifyDate: modifyDate?.millisecondsSinceEpoch,
        CPDFWidgetFields.keyRect: rect.toJson(),
        CPDFWidgetFields.keyBorderColor: borderColor.toHex(),
        CPDFWidgetFields.keyFillColor: fillColor.toHex(),
        CPDFWidgetFields.keyBorderWidth: borderWidth,
        if (isReadOnly != null) CPDFWidgetFields.keyIsReadOnly: isReadOnly,
        if (isValueKnown != null)
          CPDFWidgetFields.keyIsValueKnown: isValueKnown,
        CPDFWidgetFields.keyIsRequired: isRequired,
      };

  /// The payload sent when this widget is written to the native document:
  /// [toJson] without the read-only keys such as `isRequired`.
  ///
  /// Since v3.3.0
  Map<String, dynamic> toWritableJson() =>
      CPDFWidgetFields.writablePayload(toJson());

  @override
  String toString() => jsonEncode(toJson());
}
