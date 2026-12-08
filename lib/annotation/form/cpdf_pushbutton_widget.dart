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
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:compdfkit_flutter/document/action/cpdf_action.dart';
import 'package:compdfkit_flutter/util/extension/cpdf_color_extension.dart';
import 'package:flutter/material.dart';

/// Push button form widget.
///
/// A button form field that extends [CPDFWidget].
///
/// Key properties:
/// - [buttonTitle]: The displayed caption for the button.
/// - [action]: Optional action associated with this button.
/// - Text appearance: [fontColor], [fontSize], [familyName], [styleName].
///
/// Serialization:
/// - Use [CPDFPushButtonWidget.fromJson] to create an instance from a JSON map.
/// - Use [toJson] to convert this instance to a JSON map.
///
/// {@category forms}
class CPDFPushButtonWidget extends CPDFWidget {
  String buttonTitle;

  /// Whether the SDK provided the button caption; null when unreported.
  /// Caption availability does not imply a readable or editable field value.
  /// **Since:** 3.3.0
  final bool? isCaptionKnown;

  /// Queried button caption, or null when the SDK did not report one.
  /// An empty string represents a known empty caption.
  /// **Since:** 3.3.0
  String? get caption => isCaptionKnown == true ? buttonTitle : null;

  CPDFAction? action;

  Color fontColor;

  double fontSize;

  String familyName;

  String styleName;

  CPDFPushButtonWidget({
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
    required this.buttonTitle,
    this.isCaptionKnown,
    this.action,
    this.fontColor = Colors.black,
    this.fontSize = 20,
    this.familyName = 'Helvetica',
    this.styleName = 'Regular',
  }) : super(type: CPDFFormType.pushButton);

  factory CPDFPushButtonWidget.fromJson(Map<String, dynamic> json) =>
      CPDFPushButtonWidget._fromJson(CPDFWidgetFields.fromJson(json), json);

  /// Only the fields unique to this widget are parsed here; the common ones
  /// come from [CPDFWidgetFields].
  CPDFPushButtonWidget._fromJson(
      CPDFWidgetFields fields, Map<String, dynamic> json)
      : buttonTitle = json['buttonTitle'] ?? '',
        isCaptionKnown = json['isCaptionKnown'] as bool?,
        action = json['action'] != null
            ? CPDFAction.fromJson(Map<String, dynamic>.from(json['action']))
            : null,
        fontColor = HexColor.fromHex(json['fontColor'] ?? '#000000'),
        fontSize = (json['fontSize'] as num?)?.toDouble() ?? 20.0,
        familyName = json['familyName'] ?? 'Helvetica',
        styleName = json['styleName'] ?? '',
        super.fromFields(fields, type: CPDFFormType.pushButton);

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'buttonTitle': buttonTitle,
      if (isCaptionKnown != null) 'isCaptionKnown': isCaptionKnown,
      'action': action?.toJson(),
      'fontColor': fontColor.toHex(),
      'fontSize': fontSize,
      'familyName': familyName,
      'styleName': styleName
    };
  }
}
