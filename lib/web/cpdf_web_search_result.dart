// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

/// The axis-aligned bounds of a matched text quadrilateral on a PDF page.
///
/// Bounds enclose all four SDK Quad points, including rotated text.
/// Coordinates use the WebViewer PDF page coordinate space. They are not
/// Flutter Widget coordinates and must be transformed before drawing in a
/// Flutter overlay.
///
/// **Since:** 3.3.0
class CPDFWebTextQuad {
  /// The left page coordinate of the matched text.
  final double left;

  /// The top page coordinate of the matched text.
  final double top;

  /// The right page coordinate of the matched text.
  final double right;

  /// The bottom page coordinate of the matched text.
  final double bottom;

  /// Creates a WebViewer text quadrilateral.
  const CPDFWebTextQuad({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });
}

/// A typed text-search match returned by ComPDFKit WebViewer.
///
/// Page indexes are zero-based at the Dart API boundary, even though the
/// underlying WebViewer search API uses one-based page numbers.
///
/// **Since:** 3.3.0
class CPDFWebSearchResult {
  /// Zero-based index of the page containing the match.
  final int pageIndex;

  /// Unmodifiable page-coordinate regions occupied by the matched text.
  final List<CPDFWebTextQuad> quads;

  /// Context text returned by WebViewer for the match.
  final String content;

  /// Zero-based index of this match among results on the same page.
  final int pageResultIndex;

  /// Search text associated with this result.
  final String query;

  /// Creates a typed WebViewer search result.
  CPDFWebSearchResult({
    required this.pageIndex,
    List<CPDFWebTextQuad> quads = const <CPDFWebTextQuad>[],
    this.content = '',
    this.pageResultIndex = 0,
    this.query = '',
  }) : quads = List<CPDFWebTextQuad>.unmodifiable(quads);
}
