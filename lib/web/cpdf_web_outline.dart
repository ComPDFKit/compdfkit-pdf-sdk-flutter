// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

/// Immutable document outline snapshot without native handles.
///
/// example:
/// ```dart
/// Iterable<CPDFWebOutline> walk(List<CPDFWebOutline> entries) sync* {
///   for (final entry in entries) {
///     yield entry;
///     yield* walk(entry.children);
///   }
/// }
///
/// Future<void> openFirstDestination(CPDFWebReaderController controller) async {
///   final entries = await controller.getOutlines();
///   final pageCount = await controller.getPageCount();
///   for (final entry in walk(entries)) {
///     final page = entry.pageIndex;
///     if (page != null && page >= 0 && page < pageCount) {
///       await controller.setCurrentPageIndex(page);
///       return;
///     }
///   }
/// }
/// ```
///
/// **Since:** 3.3.0
class CPDFWebOutline {
  /// Creates a snapshot, defensively copying [children] into an immutable list.
  ///
  /// Values are not validated here. Use [fromJson] to validate SDK data; callers
  /// constructing snapshots must supply zero-based pages and finite coordinates.
  /// **Since:** 3.3.0
  CPDFWebOutline({
    required this.title,
    this.pageIndex,
    this.url,
    this.destinationX,
    this.destinationY,
    List<CPDFWebOutline> children = const [],
  }) : children = List.unmodifiable(children);

  /// Display title, which may be empty.
  final String title;

  /// Zero-based page destination, or null for external/actionless entries.
  final int? pageIndex;

  /// External destination. Callers must validate schemes before opening it.
  final String? url;

  /// Raw SDK destination coordinates, not browser scroll offsets.
  ///
  /// WebViewer 3.0.0 reports these through
  /// `Core.Bookmark.getDestinationPosition()`, in PDF page coordinates with a
  /// bottom-left origin and without applying page rotation. The destination
  /// mode and the XYZ zoom are still not exposed, so they cannot be recovered
  /// here.
  final double? destinationX;

  /// Raw vertical SDK destination coordinate, not a browser scroll offset.
  final double? destinationY;

  /// Immutable child snapshots in document order; empty for leaf entries.
  final List<CPDFWebOutline> children;

  /// Converts WebViewer's one-based destination to a zero-based page index.
  ///
  /// Requires a string title. Optional pageNumber must be a positive finite
  /// integer; posX/posY must be finite numbers, url a string, and children a list
  /// of string-keyed maps. Missing/null children become an empty list. Unknown
  /// keys are ignored. Throws [FormatException] for invalid field values and
  /// a type error for child maps with non-string keys. URLs are not validated,
  /// and page bounds are not checked against a loaded document.
  /// **Since:** 3.3.0
  factory CPDFWebOutline.fromJson(Map<String, dynamic> json) {
    final title = json['title'];
    final page = json['pageNumber'];
    final url = json['url'];
    final children = json['children'];
    final x = json['posX'];
    final y = json['posY'];
    if (title is! String ||
        (page != null &&
            (page is! num ||
                !page.isFinite ||
                page < 1 ||
                page != page.truncate())) ||
        (url != null && url is! String) ||
        (children != null && children is! List) ||
        (x != null && (x is! num || !x.isFinite)) ||
        (y != null && (y is! num || !y.isFinite))) {
      throw const FormatException('Invalid WebViewer outline data.');
    }
    return CPDFWebOutline(
      title: title,
      pageIndex: page == null ? null : (page as num).toInt() - 1,
      url: url as String?,
      destinationX: (x as num?)?.toDouble(),
      destinationY: (y as num?)?.toDouble(),
      children: (children as List? ?? []).map((child) {
        if (child is! Map) {
          throw const FormatException('Invalid WebViewer outline child.');
        }
        return CPDFWebOutline.fromJson(Map<String, dynamic>.from(child));
      }).toList(),
    );
  }
}
