// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:compdfkit_flutter/thumbnail/cpdf_page_thumbnail_options.dart';
import 'package:compdfkit_flutter/thumbnail/cpdf_page_thumbnail_source.dart';
import 'package:flutter/material.dart';

/// Immutable key used by [CPDFPageThumbnailProvider].
class CPDFPageThumbnailKey {
  /// Original source.
  final CPDFPageThumbnailSource source;

  /// Cache scope derived from file timestamp or document cache version.
  final String sourceScope;

  /// Page index.
  final int pageIndex;

  /// Render width in pixels.
  final int width;

  /// Render height in pixels.
  final int height;

  /// Page rotation in degrees.
  final int rotation;

  /// Render options.
  final CPDFPageThumbnailOptions options;

  /// Creates a thumbnail key.
  const CPDFPageThumbnailKey({
    required this.source,
    required this.sourceScope,
    required this.pageIndex,
    required this.width,
    required this.height,
    required this.rotation,
    required this.options,
  });

  /// Native render parameters for this key.
  ///
  /// [cacheKey] is derived from the same request, so the cache identity
  /// changes exactly when the rendered output can change.
  CPDFPageThumbnailRenderRequest get renderRequest {
    return CPDFPageThumbnailRenderRequest(
      pageIndex: pageIndex,
      width: width,
      height: height,
      backgroundColor: options.backgroundColor,
      drawAnnot: options.drawAnnot,
      drawForm: options.drawForm,
      compression: options.compression,
      jpegQuality: options.jpegQuality,
    );
  }

  /// Version of the [cacheKey] format.
  ///
  /// Version 1 keys (3.2.x and earlier) contained `jpegQuality`, but the
  /// native encoder always used quality 85, so their cached JPEG bytes do not
  /// match the requested quality. Bumping the version makes those entries
  /// unreachable instead of serving them for a new request.
  static const int cacheKeyVersion = 2;

  /// String used by in-flight maps and disk cache files.
  String get cacheKey {
    final request = renderRequest;
    return [
      'v$cacheKeyVersion',
      sourceScope,
      request.pageIndex,
      request.width,
      request.height,
      rotation,
      _colorToArgb(request.backgroundColor),
      request.drawAnnot ? 1 : 0,
      request.drawForm ? 1 : 0,
      request.compression.name,
      if (request.usesJpegQuality) request.jpegQuality,
    ].join('_');
  }

  /// Hashed directory name used by disk cache.
  String get diskDirectoryName => _hash(sourceScope);

  /// Hashed file name used by disk cache.
  String get diskFileName => _hash(cacheKey);

  @override
  bool operator ==(Object other) {
    return other is CPDFPageThumbnailKey && other.cacheKey == cacheKey;
  }

  @override
  int get hashCode => cacheKey.hashCode;

  String _colorToArgb(Color color) {
    final alpha = (color.a * 255).round() & 0xff;
    final red = (color.r * 255).round() & 0xff;
    final green = (color.g * 255).round() & 0xff;
    final blue = (color.b * 255).round() & 0xff;
    final value = alpha << 24 | red << 16 | green << 8 | blue;
    return value.toRadixString(16).padLeft(8, '0');
  }

  String _hash(String value) {
    final offsetBasis = BigInt.parse('cbf29ce484222325', radix: 16);
    final prime = BigInt.parse('00000100000001b3', radix: 16);
    final mask = BigInt.parse('ffffffffffffffff', radix: 16);

    var hash = offsetBasis;
    for (final unit in value.codeUnits) {
      hash ^= BigInt.from(unit);
      hash = (hash * prime) & mask;
    }
    return hash.toRadixString(16).padLeft(16, '0');
  }
}

/// Parameters passed to `CPDFDocument.renderPage` for one thumbnail.
class CPDFPageThumbnailRenderRequest {
  /// Page index.
  final int pageIndex;

  /// Render width in pixels.
  final int width;

  /// Render height in pixels.
  final int height;

  /// Background color used by the native page renderer.
  final Color backgroundColor;

  /// Whether annotations are drawn.
  final bool drawAnnot;

  /// Whether form widgets are drawn.
  final bool drawForm;

  /// Encoded image format.
  final CPDFPageCompression compression;

  /// JPEG quality from 1 to 100. Only used for [CPDFPageCompression.jpeg].
  final int jpegQuality;

  /// Creates a render request.
  const CPDFPageThumbnailRenderRequest({
    required this.pageIndex,
    required this.width,
    required this.height,
    required this.backgroundColor,
    required this.drawAnnot,
    required this.drawForm,
    required this.compression,
    required this.jpegQuality,
  });

  /// Whether [jpegQuality] affects the encoded output.
  bool get usesJpegQuality => compression == CPDFPageCompression.jpeg;
}
