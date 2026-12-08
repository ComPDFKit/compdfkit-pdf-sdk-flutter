// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'cpdf_annotation.dart';

/// Common fields for an unrecognized annotation type, without losing its name.
/// **Since:** 3.3.0
class CPDFUnknownAnnotation extends CPDFAnnotation {
  CPDFUnknownAnnotation._(CPDFAnnotation common, this.rawType)
      : super(
            type: common.type,
            title: common.title,
            page: common.page,
            content: common.content,
            uuid: common.uuid,
            createDate: common.createDate,
            modifyDate: common.modifyDate,
            markState: common.markState,
            reviewState: common.reviewState,
            rect: common.rect);

  /// Original backend subtype, which does not imply typed editing support.
  /// Serialized as rawType while type remains unknown for safe registry decoding.
  /// **Since:** 3.3.0
  final String rawType;

  /// Reads common fields and rawType, falling back to the input type name.
  /// The original name must be a string; invalid names cause a type error.
  /// **Since:** 3.3.0
  factory CPDFUnknownAnnotation.fromJson(Map<String, dynamic> json) =>
      CPDFUnknownAnnotation._(
        CPDFAnnotation.fromJson({...json, 'type': 'unknown'}),
        (json['rawType'] ?? json['type']) as String,
      );

  /// Preserves common fields and the original subtype across snapshot round trips.
  /// Backend-specific geometry/style fields are not represented by this model.
  @override
  Map<String, dynamic> toJson() => {...super.toJson(), 'rawType': rawType};
}
