// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:ui';

import '../configuration/cpdf_options.dart';
import '../util/extension/cpdf_color_extension.dart';
import 'cpdf_annotation.dart';

/// Closed polygon snapshot with ordered vertices and solid appearance.
/// Browser Web uses visible-page top-left coordinates. Native creation/update
/// support is not implied by this model. Unknown geometry must remain unknown.
/// **Since:** 3.3.0
class CPDFPolygonAnnotation extends CPDFAnnotation {
  /// Creates detached polygon data; this constructor performs no validation.
  CPDFPolygonAnnotation(
      {required super.page,
      required super.rect,
      super.uuid = '',
      super.title,
      super.content,
      super.createDate,
      super.modifyDate,
      super.markState,
      super.reviewState,
      required this.vertices,
      required this.borderColor,
      required this.borderWidth,
      this.borderAlpha = 255,
      required this.fillColor,
      this.fillAlpha = 255})
      : super(type: CPDFAnnotationType.polygon);

  /// Ordered `[x, y]` vertices; the closing edge joins the last vertex to the first.
  /// PDF saving may enlarge rect by the stroke width while retaining these points.
  /// WebViewer 2.9.4 can serialize the tight vertex bounds even when the saved
  /// PDF `/Rect` includes stroke expansion. The snapshot rect therefore need
  /// not match the PDF appearance bounds; use vertices for path geometry.
  final List<List<double>> vertices;

  /// Stroke RGB; opacity is represented separately by [borderAlpha].
  final Color borderColor;

  /// Stroke width in page units.
  final double borderWidth;

  /// Stroke opacity on the 0–255 scale.
  final double borderAlpha;

  /// Interior RGB; no fill is represented by [fillAlpha] equal to zero.
  final Color fillColor;

  /// Interior opacity on the 0–255 scale.
  final double fillAlpha;

  /// Reads detached JSON. Malformed vertices are rejected, never replaced by zero.
  factory CPDFPolygonAnnotation.fromJson(Map<String, dynamic> json) {
    final common = CPDFAnnotation.fromJson(json);
    final raw = json['vertices'];
    if (raw is! List) {
      throw const FormatException('Missing polygon vertices.');
    }
    final vertices = <List<double>>[];
    for (final p in raw) {
      if (p is! List ||
          p.length != 2 ||
          p.any((v) => v is! num || !v.isFinite)) {
        throw const FormatException('Invalid polygon vertex.');
      }
      vertices.add(p.map((v) => (v as num).toDouble()).toList());
    }
    return CPDFPolygonAnnotation(
        page: common.page,
        rect: common.rect,
        uuid: common.uuid,
        title: common.title,
        content: common.content,
        createDate: common.createDate,
        modifyDate: common.modifyDate,
        markState: common.markState,
        reviewState: common.reviewState,
        vertices: vertices,
        borderColor: HexColor.fromHex(json['borderColor'] ?? '#000000'),
        borderWidth: (json['borderWidth'] as num?)?.toDouble() ?? 0,
        borderAlpha: (json['borderAlpha'] as num?)?.toDouble() ?? 255,
        fillColor: HexColor.fromHex(json['fillColor'] ?? '#000000'),
        fillAlpha: (json['fillAlpha'] as num?)?.toDouble() ?? 0);
  }

  /// Copies vertices and serializes actual snapshot appearance.
  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'vertices': vertices.map((p) => List<double>.of(p)).toList(),
        'borderColor': borderColor.toHex(),
        'borderWidth': borderWidth,
        'borderAlpha': borderAlpha,
        'fillColor': fillColor.toHex(),
        'fillAlpha': fillAlpha
      };
}
