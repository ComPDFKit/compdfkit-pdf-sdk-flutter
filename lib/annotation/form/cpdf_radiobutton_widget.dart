/*
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 *
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 *
 */

import 'dart:ui';

import 'package:compdfkit_flutter/annotation/form/cpdf_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_widget_fields.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:compdfkit_flutter/util/extension/cpdf_color_extension.dart';
import 'package:flutter/material.dart';

/// Radio button form widget.
///
/// Extends [CPDFWidget] with radio-button-specific state and appearance.
///
/// Key properties:
/// - [isChecked]: Whether this option is selected.
/// - [checkStyle]: The mark style rendered when selected.
/// - [checkColor]: The mark color.
///
/// Serialization:
/// - Use [CPDFRadioButtonWidget.fromJson] to create an instance from a JSON map.
/// - Use [toJson] to convert this instance to a JSON map.
///
/// {@category forms}
class CPDFRadioButtonWidget extends CPDFWidget {
  /// State supplied for updates or returned by a supported SDK value read.
  /// Check [isValueKnown] before interpreting a queried default as unchecked.
  bool isChecked;

  CPDFCheckStyle checkStyle;

  Color checkColor;

  CPDFRadioButtonWidget({
    required super.title,
    required super.page,
    required super.rect,
    required super.borderColor,
    required super.fillColor,
    super.uuid,
    super.createDate,
    super.modifyDate,
    super.isReadOnly,
    super.isValueKnown,
    super.isRequired,
    super.borderWidth = 2,
    this.isChecked = false,
    this.checkStyle = CPDFCheckStyle.circle,
    required this.checkColor,
  }) : super(type: CPDFFormType.radioButton);

  factory CPDFRadioButtonWidget.fromJson(Map<String, dynamic> json) =>
      CPDFRadioButtonWidget._fromJson(CPDFWidgetFields.fromJson(json), json);

  /// Only the fields unique to this widget are parsed here; the common ones
  /// come from [CPDFWidgetFields].
  CPDFRadioButtonWidget._fromJson(
      CPDFWidgetFields fields, Map<String, dynamic> json)
      : isChecked = json['isChecked'] ?? false,
        checkStyle =
            CPDFCheckStyle.fromString(json['checkStyle'] as String? ?? 'check'),
        checkColor = HexColor.fromHex(json['checkColor'] ?? '#000000'),
        super.fromFields(fields, type: CPDFFormType.radioButton);

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'isChecked': isChecked,
      'checkStyle': checkStyle.name,
      'checkColor': checkColor.toHex(),
    };
  }
}
