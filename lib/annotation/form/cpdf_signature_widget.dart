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

/// Signature form widget.
///
/// A signature field placeholder that extends [CPDFWidget].
///
/// Serialization:
/// - Use [CPDFSignatureWidget.fromJson] to create an instance from a JSON map.
/// - Use [toJson] inherited from [CPDFWidget] to convert this instance to JSON.
///
/// {@category forms}
class CPDFSignatureWidget extends CPDFWidget {
  CPDFSignatureWidget({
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
    this.isSigned = false,
  }) : super(type: CPDFFormType.signaturesFields);

  /// Whether the native signature field already contains a digital signature.
  ///
  /// example:
  /// ```dart
  /// if (signatureWidget.isSigned) {
  ///   print('The field already contains a digital signature.');
  /// }
  /// ```
  final bool isSigned;

  factory CPDFSignatureWidget.fromJson(Map<String, dynamic> json) =>
      CPDFSignatureWidget._fromJson(CPDFWidgetFields.fromJson(json), json);

  /// Only the fields unique to this widget are parsed here; the common ones
  /// come from [CPDFWidgetFields].
  CPDFSignatureWidget._fromJson(
      CPDFWidgetFields fields, Map<String, dynamic> json)
      : isSigned = json['isSigned'] == true || json['is_signed'] == true,
        super.fromFields(fields, type: CPDFFormType.signaturesFields);

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'isSigned': isSigned,
      };
}
