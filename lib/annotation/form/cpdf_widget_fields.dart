// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:ui';

import 'package:compdfkit_flutter/configuration/cpdf_options.dart';

import '../../util/cpdf_rectf.dart';
import '../../util/extension/cpdf_color_extension.dart';

/// The fields every form widget shares, parsed once from a native payload.
///
/// It is the single place that knows the common payload keys, their
/// defaults and which of them are read-only. The concrete widgets build on
/// it through `CPDFWidget.fromFields` and only parse their own fields.
///
/// Since v3.3.0
class CPDFWidgetFields {
  const CPDFWidgetFields({
    required this.type,
    required this.title,
    required this.page,
    required this.uuid,
    required this.createDate,
    this.modifyDate,
    required this.rect,
    required this.borderColor,
    required this.fillColor,
    required this.borderWidth,
    this.isReadOnly,
    this.isValueKnown,
    required this.isRequired,
  });

  static const String keyType = 'type';
  static const String keyTitle = 'title';
  static const String keyPage = 'page';
  static const String keyUuid = 'uuid';
  static const String keyCreateDate = 'createDate';
  static const String keyModifyDate = 'modifyDate';
  static const String keyRect = 'rect';
  static const String keyBorderColor = 'borderColor';
  static const String keyFillColor = 'fillColor';
  static const String keyBorderWidth = 'borderWidth';
  static const String keyIsReadOnly = 'isReadOnly';
  static const String keyIsValueKnown = 'isValueKnown';
  static const String keyIsRequired = 'isRequired';

  /// Every common key, in the order `CPDFWidget.toJson` writes them.
  static const List<String> commonKeys = [
    keyType,
    keyTitle,
    keyPage,
    keyUuid,
    keyCreateDate,
    keyModifyDate,
    keyRect,
    keyBorderColor,
    keyFillColor,
    keyBorderWidth,
    keyIsRequired,
  ];

  /// Keys the native side owns. They are reported by the native document and
  /// never written back to it.
  ///
  /// `isRequired` mirrors the PDF field flag `Ff` bit 2. Neither platform
  /// reads it from a write payload, so [writablePayload] drops it.
  static const Set<String> readOnlyKeys = {keyIsRequired};

  final CPDFFormType type;
  final String title;
  final int page;
  final String uuid;
  final DateTime? createDate;
  final DateTime? modifyDate;
  final CPDFRectF rect;
  final Color borderColor;
  final Color fillColor;
  final double borderWidth;
  final bool? isReadOnly;
  final bool? isValueKnown;
  final bool isRequired;

  factory CPDFWidgetFields.fromJson(Map<String, dynamic> json) {
    final createDate = json[keyCreateDate];
    final modifyDate = json[keyModifyDate];
    return CPDFWidgetFields(
      type: CPDFFormType.fromString(json[keyType]),
      title: json[keyTitle] ?? '',
      page: json[keyPage] ?? 0,
      uuid: json[keyUuid] ?? '',
      createDate: createDate != null
          ? DateTime.fromMillisecondsSinceEpoch(createDate)
          : null,
      modifyDate: modifyDate != null
          ? DateTime.fromMillisecondsSinceEpoch(modifyDate)
          : null,
      rect: CPDFRectF.fromJson(Map<String, dynamic>.from(json[keyRect] ?? {})),
      borderColor: HexColor.fromHex(json[keyBorderColor] ?? '#000000'),
      fillColor: HexColor.fromHex(json[keyFillColor] ?? '#000000'),
      borderWidth: (json[keyBorderWidth] as num?)?.toDouble() ?? 0.0,
      isReadOnly: json[keyIsReadOnly] as bool?,
      isValueKnown: json[keyIsValueKnown] as bool?,
      isRequired: json[keyIsRequired] == true,
    );
  }

  /// Returns a copy of a widget payload without the [readOnlyKeys], i.e. the
  /// payload that is sent when a widget is written to the native document.
  static Map<String, dynamic> writablePayload(Map<String, dynamic> json) {
    return Map<String, dynamic>.of(json)
      ..removeWhere((key, _) => readOnlyKeys.contains(key));
  }
}
