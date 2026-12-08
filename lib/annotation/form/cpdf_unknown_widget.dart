// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'cpdf_widget.dart';

/// A widget whose SDK subtype is unknown to this Flutter version.
/// Preserves common data and [rawType] without pretending to support editing.
/// **Since:** 3.3.0
class CPDFUnknownWidget extends CPDFWidget {
  CPDFUnknownWidget._(CPDFWidget common, this.rawType)
      : super(
            type: common.type,
            title: common.title,
            page: common.page,
            uuid: common.uuid,
            createDate: common.createDate,
            modifyDate: common.modifyDate,
            isReadOnly: common.isReadOnly,
            isValueKnown: common.isValueKnown,
            isRequired: common.isRequired,
            rect: common.rect,
            borderColor: common.borderColor,
            fillColor: common.fillColor,
            borderWidth: common.borderWidth);

  /// Original nonempty SDK subtype, retained for diagnostics and round trips.
  final String rawType;

  /// Reads the common widget fields without interpreting unsupported properties.
  factory CPDFUnknownWidget.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'];
    if (rawType is! String || rawType.isEmpty) {
      throw const FormatException('Missing widget subtype.');
    }
    return CPDFUnknownWidget._(
        CPDFWidget.fromJson({...json, 'type': 'unknown'}), rawType);
  }

  /// Returns common data with the original subtype; not a supported write API.
  @override
  Map<String, dynamic> toJson() => {...super.toJson(), 'type': rawType};
}
