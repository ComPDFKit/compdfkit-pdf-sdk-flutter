/*
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 *
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 *
 */

import 'package:compdfkit_flutter/annotation/form/cpdf_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_widget_fields.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_widget_item.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:flutter/material.dart';

import '../../util/extension/cpdf_color_extension.dart';

/// List box form widget.
///
/// A list selection form field that extends [CPDFWidget].
///
/// Key properties:
/// - [options]: Available items for selection.
/// - [selectItemAtIndex]: Selected item index.
/// - Text appearance: [fontColor], [fontSize], [familyName], [styleName].
///
/// Serialization:
/// - Use [CPDFListBoxWidget.fromJson] to create an instance from a JSON map.
/// - Use [toJson] to convert this instance to a JSON map.
///
/// {@category forms}
class CPDFListBoxWidget extends CPDFWidget {
  List<CPDFWidgetItem>? options;

  /// Legacy selected index, retained for updates and backward compatibility.
  /// A default of zero does not prove that the SDK selected the first option.
  /// Use [selectedIndex] when displaying queried field values.
  int selectItemAtIndex;

  /// Whether the SDK returned a usable selected index; null when unreported.
  /// False does not distinguish an unselected field from an unavailable SDK read.
  /// **Since:** 3.3.0
  final bool? isSelectionKnown;

  /// First SDK-reported selected index, or null when unavailable/unselected.
  /// Requires explicit availability metadata and an index within [options].
  /// This single index does not describe every selection in a multi-select field.
  /// **Since:** 3.3.0
  int? get selectedIndex => isSelectionKnown == true &&
          selectItemAtIndex >= 0 &&
          selectItemAtIndex < (options?.length ?? 0)
      ? selectItemAtIndex
      : null;

  Color fontColor;

  double fontSize;

  String familyName;

  String styleName;

  CPDFListBoxWidget({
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
    this.options,
    this.selectItemAtIndex = 0,
    this.isSelectionKnown,
    this.fontColor = Colors.black,
    this.fontSize = 20,
    this.familyName = 'Helvetica',
    this.styleName = 'Regular',
  }) : super(type: CPDFFormType.listBox);

  factory CPDFListBoxWidget.fromJson(Map<String, dynamic> json) =>
      CPDFListBoxWidget._fromJson(CPDFWidgetFields.fromJson(json), json);

  /// Only the fields unique to this widget are parsed here; the common ones
  /// come from [CPDFWidgetFields].
  CPDFListBoxWidget._fromJson(
      CPDFWidgetFields fields, Map<String, dynamic> json)
      : options = CPDFWidgetItem.listFromJson(json['options']),
        selectItemAtIndex = json['selectItemAtIndex'] ?? 0,
        isSelectionKnown = json['isSelectionKnown'] as bool?,
        fontColor = HexColor.fromHex(json['fontColor'] ?? '#000000'),
        fontSize = (json['fontSize'] as num?)?.toDouble() ?? 20.0,
        familyName = json['familyName'] ?? 'Helvetica',
        styleName = json['styleName'] ?? '',
        super.fromFields(fields, type: CPDFFormType.listBox);

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'options': options?.map((e) => e.toJson()).toList(),
      'selectItemAtIndex': selectItemAtIndex,
      if (isSelectionKnown != null) 'isSelectionKnown': isSelectionKnown,
      'fontColor': fontColor.toHex(),
      'fontSize': fontSize,
      'familyName': familyName,
      'styleName': styleName
    };
  }
}
