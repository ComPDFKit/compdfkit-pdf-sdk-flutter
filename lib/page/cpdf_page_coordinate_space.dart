// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:ui';

import '../util/cpdf_rectf.dart';

/// PDF crop bounds and clockwise rotation used by shared page coordinates.
/// PDF inputs use a bottom-left origin; view outputs use the rotated CropBox's
/// top-left origin in page units, without zoom or browser scroll offsets.
/// **Since:** 3.3.0
final class CPDFPageCoordinateSpace {
  /// Creates a mapping; invalid bounds or rotation throw [ArgumentError].
  CPDFPageCoordinateSpace(
      {required this.left,
      required this.bottom,
      required this.width,
      required this.height,
      required this.rotation}) {
    if ([left, bottom, width, height].any((value) => !value.isFinite) ||
        width <= 0 ||
        height <= 0 ||
        ![0, 90, 180, 270].contains(rotation)) {
      throw ArgumentError('Invalid page coordinate space.');
    }
  }

  /// Left CropBox edge in PDF page coordinates.
  final double left;

  /// Bottom CropBox edge in PDF page coordinates.
  final double bottom;

  /// Unrotated CropBox width in page units.
  final double width;

  /// Unrotated CropBox height in page units.
  final double height;

  /// Clockwise page rotation, one of 0, 90, 180, 270 degrees.
  final int rotation;

  /// Visible page width/height after rotation, without zoom.
  Size get viewSize => rotation == 90 || rotation == 270
      ? Size(height, width)
      : Size(width, height);

  /// Maps an unclamped PDF point to the visible page coordinate system.
  Offset toViewPoint(Offset point) {
    final x = point.dx - left;
    final y = bottom + height - point.dy;
    return switch (rotation) {
      90 => Offset(height - y, x),
      180 => Offset(width - x, height - y),
      270 => Offset(y, width - x),
      _ => Offset(x, y),
    };
  }

  /// Inverse of [toViewPoint]; points outside the page are not clamped.
  Offset toPdfPoint(Offset point) {
    final p = switch (rotation) {
      90 => Offset(point.dy, height - point.dx),
      180 => Offset(width - point.dx, height - point.dy),
      270 => Offset(width - point.dy, point.dx),
      _ => point,
    };
    return Offset(p.dx + left, bottom + height - p.dy);
  }

  /// Maps all rectangle corners and returns an axis-aligned visible envelope.
  CPDFRectF toViewRect(CPDFRectF rect) => _rect(rect, toViewPoint, false);

  /// Returns legacy PDF bounds (top=maxY, bottom=minY) from a view rectangle.
  CPDFRectF toPdfRect(CPDFRectF rect) => _rect(rect, toPdfPoint, true);

  CPDFRectF _rect(CPDFRectF rect, Offset Function(Offset) map, bool pdf) {
    final points = [
      Offset(rect.left, rect.top),
      Offset(rect.right, rect.top),
      Offset(rect.left, rect.bottom),
      Offset(rect.right, rect.bottom)
    ].map(map);
    final xs = points.map((p) => p.dx).toList()..sort();
    final ys = points.map((p) => p.dy).toList()..sort();
    return CPDFRectF(
        left: xs.first,
        right: xs.last,
        top: pdf ? ys.last : ys.first,
        bottom: pdf ? ys.first : ys.last);
  }

  /// Validates native crop metrics; malformed data throws [FormatException].
  factory CPDFPageCoordinateSpace.fromJson(Map<String, dynamic> json) {
    double number(String key) {
      final value = json[key];
      if (value is! num || !value.isFinite) {
        throw FormatException('Invalid coordinate space $key.');
      }
      return value.toDouble();
    }

    final rotation = json['rotation'];
    if (rotation is! num ||
        !rotation.isFinite ||
        rotation != rotation.truncateToDouble()) {
      throw const FormatException('Invalid page rotation.');
    }
    try {
      return CPDFPageCoordinateSpace(
          left: number('left'),
          bottom: number('bottom'),
          width: number('width'),
          height: number('height'),
          rotation: rotation.toInt());
    } on ArgumentError {
      throw const FormatException('Invalid page coordinate space.');
    }
  }
}
