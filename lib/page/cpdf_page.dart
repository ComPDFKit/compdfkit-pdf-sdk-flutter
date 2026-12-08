// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/channel/cpdf_channel_contract.dart';
import 'package:compdfkit_flutter/channel/cpdf_method_spec.dart';
import 'package:compdfkit_flutter/annotation/cpdf_annotation.dart';
import 'package:compdfkit_flutter/annotation/cpdf_markup_annotation.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_widget.dart';
import 'package:compdfkit_flutter/page/cpdf_text_line.dart';
import 'package:compdfkit_flutter/page/cpdf_text_range.dart';
import 'package:compdfkit_flutter/util/cpdf_rectf.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../annotation/cpdf_annotation_registry.dart';
import '../annotation/form/cpdf_widget_registry.dart';

/// Page-level APIs for working with annotations, widgets, and page properties.
///
/// {@category page}
class CPDFPage {
  final MethodChannel _channel;

  final int pageIndex;

  CPDFPage(this._channel, this.pageIndex);

  /// Retrieves all annotations on the current page.
  ///
  /// This method fetches all annotations present on the current page of the PDF document
  /// and returns a list of corresponding CPDFAnnotation instances.
  ///
  /// The returned annotations can include different types, such as:
  /// - Basic annotations: [CPDFAnnotation]
  /// - Markup annotations:
  ///   - Highlight: [CPDFMarkupAnnotation]
  ///   - Underline: [CPDFMarkupAnnotation]
  ///   - Strikeout: [CPDFMarkupAnnotation]
  ///   - Squiggly: [CPDFMarkupAnnotation]
  ///
  /// example:
  /// ```dart
  /// int pageIndex = 0;
  /// CPDFPage page = controller.document.pageAtIndex(pageIndex);
  /// List<CPDFAnnotation> annotations = await page.getAnnotations();
  /// ```
  ///  Returns a list of [CPDFAnnotation] objects for the current page. If no annotations
  /// are found, an empty list is returned. If an error occurs during parsing, it logs the error
  /// and skips the invalid annotation data.
  ///
  /// **Note**: The list is filtered to exclude any invalid or malformed annotations.
  Future<List<CPDFAnnotation>> getAnnotations() async {
    final rawList = await _channel.invokeSpec(
      CPDFDocumentMethods.getAnnotations,
      pageIndex,
    );
    if (rawList is! List) return [];
    return rawList
        .whereType<Map>()
        .map((item) {
          try {
            final map = Map<String, dynamic>.from(item);
            return CPDFAnnotationRegistry.fromJson(map);
          } catch (e, stack) {
            debugPrint('CPDFAnnotation parse error: $e\n$stack');
            return null;
          }
        })
        .whereType<CPDFAnnotation>()
        .toList();
  }

  /// Queries the widgets on this page.
  /// With [strict] enabled, malformed results fail with [FormatException]
  /// rather than silently dropping records. Unknown subtypes retain common data.
  /// The default preserves the legacy behavior of skipping malformed records.
  /// **Since:** strict mode introduced in 3.3.0.
  Future<List<CPDFWidget>> getWidgets({bool strict = false}) async {
    final rawList = await _channel.invokeSpec(
      CPDFDocumentMethods.getWidgets,
      pageIndex,
    );
    if (rawList is! List) {
      if (strict) {
        throw const FormatException('Invalid widget list result.');
      }
      return [];
    }
    final widgets = <CPDFWidget>[];
    for (var index = 0; index < rawList.length; index++) {
      final item = rawList[index];
      if (item is! Map) {
        if (strict) {
          throw FormatException('Invalid widget record at index $index.');
        }
        continue;
      }
      try {
        widgets
            .add(CPDFWidgetRegistry.fromJson(Map<String, dynamic>.from(item)));
      } catch (error, stack) {
        if (strict) {
          throw FormatException(
              'Malformed widget record at index $index: $error');
        }
        debugPrint('CPDFWidget parse error: $error\n$stack');
      }
    }
    return widgets;
  }

  /// Removes an annotation from the current page.
  ///
  /// example:
  /// ```dart
  /// bool result = page.removeAnnotation(annotation);
  /// ```
  Future<bool> removeAnnotation(CPDFAnnotation annotation) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.removeAnnotation, {
      CPDFChannelKeys.pageIndex: pageIndex,
      CPDFChannelKeys.uuid: annotation.uuid,
    });
  }

  /// Removes a widget from the current page.
  ///
  /// example:
  /// ```dart
  /// bool result = page.removeWidget(widget);
  /// ```
  Future<bool> removeWidget(CPDFWidget widget) async {
    return await _channel.invokeSpec(CPDFDocumentMethods.removeWidget, {
      CPDFChannelKeys.pageIndex: pageIndex,
      CPDFChannelKeys.uuid: widget.uuid,
    });
  }

  /// Get the rotation angle of the current page
  ///
  /// example:
  /// ```dart
  /// int rotation = await page.getRotation();
  /// ```
  /// return 0, 90, 180, or 270 degrees.
  Future<int> getRotation() async {
    return await _channel.invokeSpec(
      CPDFDocumentMethods.getPageRotation,
      pageIndex,
    );
  }

  /// Set the rotation angle of the current page.
  /// Rotation on a page. Must be 0, 90, 180 or 270 (negative rotations will be "normalized" to one of 0, 90, 180 or 270).
  /// Some PDF's have an inherent rotation and so -[rotation] may be non-zero when a PDF is first opened.
  /// example:
  /// ```dart
  /// bool result = await page.setRotation(90);
  /// ```
  Future<bool> setRotation(int rotation) async {
    const validRotations = [0, 90, 180, 270];
    if (rotation == 360) {
      rotation = 0;
    }
    if (!validRotations.contains(rotation)) {
      throw ArgumentError(
        'Invalid rotation value: $rotation. Must be one of 0, 90, 180, or 270.',
      );
    }
    return await _channel.invokeSpec(CPDFDocumentMethods.setPageRotation, {
      CPDFChannelKeys.pageIndex: pageIndex,
      CPDFChannelKeys.rotation: rotation,
    });
  }

  /// Retrieves a text snippet from the current PDF page based on the specified range.
  ///
  /// This method calls the native side to extract a substring of text from the page,
  /// starting at the given `location` and reading `length` number of characters.
  ///
  /// Typically used with a [CPDFTextRange], which can be adjusted using the `expanded`
  /// method to include surrounding context for better readability in search results.
  ///
  /// Parameters:
  /// - [range]: A CPDFTextRange object that specifies the pageIndex, start location, and length.
  ///
  /// Returns:
  /// A [String] containing the extracted text. Returns an empty string if no result is found.
  ///
  /// Usage Example:
  /// ```dart
  /// final searcher = cpdfDocument.getTextSearcher();
  /// List<CPDFTextRange> results = await searcher.searchText(
  ///  'keywords', searchOptions: CPDFSearchOptions.caseInsensitive);
  ///
  /// // then: select the first result
  /// CPDFTextRange range = searcher.searchResults[0];
  ///
  /// // With context (before and after)
  /// final expandedRange = range.expanded(before: 20, after: 20);
  /// final contextText = await page.getText(expandedRange);
  /// print("Text with context: $contextText");
  /// ```
  Future<String> getText(CPDFTextRange range) async {
    final result =
        await _channel.invokeSpec(CPDFDocumentMethods.getSearchText, {
      CPDFChannelKeys.pageIndex: pageIndex,
      CPDFChannelKeys.location: range.location,
      CPDFChannelKeys.length: range.length,
    });
    return result ?? '';
  }

  /// Retrieves all text on the current page.
  ///
  /// Returns an empty string if the page has no text content.
  ///
  /// example:
  /// ```dart
  /// final int pageIndex = await controller.getCurrentPageIndex();
  /// final CPDFPage page = controller.document.pageAtIndex(pageIndex);
  /// final String text = await page.getAllText();
  /// print(text);
  /// ```
  ///
  /// Since v2.6.8
  Future<String> getAllText() async {
    final result = await _channel.invokeSpec(CPDFDocumentMethods.getPageText, {
      CPDFChannelKeys.pageIndex: pageIndex,
    });
    return result ?? '';
  }

  /// Retrieves text inside the specified rectangle on the current page.
  ///
  /// **Parameters:**<br/>
  ///   [rect] - The page-space rectangle used to extract bounded text.
  ///
  /// **Returns:** Text contained in the rectangle, or an empty string.
  ///
  /// example:
  /// ```dart
  /// final CPDFPage page = controller.document.pageAtIndex(0);
  /// const CPDFRectF rect = CPDFRectF(
  ///   left: 40,
  ///   top: 760,
  ///   right: 560,
  ///   bottom: 680,
  /// );
  /// final String text = await page.getTextInRect(rect);
  /// print(text);
  /// ```
  ///
  /// Since v2.6.8
  Future<String> getTextInRect(CPDFRectF rect) async {
    final result = await _channel.invokeSpec(
      CPDFDocumentMethods.getPageTextInRect,
      {
        CPDFChannelKeys.pageIndex: pageIndex,
        CPDFChannelKeys.rect: rect.toJson(),
      },
    );
    return result ?? '';
  }

  /// Retrieves all text lines on the current page.
  ///
  /// Each [CPDFTextLine] contains the line range and bounds in page
  /// coordinates. Use [getTextByLine] to retrieve the text for a line.
  ///
  /// example:
  /// ```dart
  /// final CPDFPage page = controller.document.pageAtIndex(0);
  /// final List<CPDFTextLine> lines = await page.getTextLines();
  /// for (final CPDFTextLine line in lines) {
  ///   final String lineText = await page.getTextByLine(line);
  ///   print('line ${line.lineIndex}: $lineText');
  /// }
  /// ```
  ///
  /// Since v2.6.8
  Future<List<CPDFTextLine>> getTextLines() async {
    final rawList = await _channel.invokeSpec(
      CPDFDocumentMethods.getPageTextLines,
      {CPDFChannelKeys.pageIndex: pageIndex},
    );
    if (rawList is! List) return [];
    return rawList
        .whereType<Map>()
        .map((item) => CPDFTextLine.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  /// Retrieves text for a line returned by [getTextLines].
  ///
  /// example:
  /// ```dart
  /// final CPDFPage page = controller.document.pageAtIndex(0);
  /// final List<CPDFTextLine> lines = await page.getTextLines();
  /// if (lines.isNotEmpty) {
  ///   final CPDFTextLine firstLine = lines.first;
  ///   final String text = await page.getTextByLine(firstLine);
  ///   await controller.setDisplayPageIndex(
  ///     pageIndex: firstLine.pageIndex,
  ///     rectList: [firstLine.rect],
  ///   );
  ///   print(text);
  /// }
  /// ```
  ///
  /// Since v2.6.8
  Future<String> getTextByLine(CPDFTextLine line) async {
    if (line.pageIndex != pageIndex) {
      throw ArgumentError(
        'The line pageIndex (${line.pageIndex}) does not match this pageIndex ($pageIndex).',
      );
    }
    return getText(
      CPDFTextRange(
        pageIndex: pageIndex,
        location: line.location,
        length: line.length,
      ),
    );
  }
}

class CPDFPageSize {
  final int width;
  final int height;
  final String name;
  final bool isCustom;

  const CPDFPageSize._(
    this.name,
    this.width,
    this.height, {
    this.isCustom = false,
  });

  CPDFPageSize withOrientation(Orientation orientation) {
    if (orientation == Orientation.landscape) {
      return CPDFPageSize._(name, height, width, isCustom: isCustom);
    }
    return this;
  }

  static const letter = CPDFPageSize._('letter', 612, 792);
  static const note = CPDFPageSize._('note', 540, 720);
  static const legal = CPDFPageSize._('legal', 612, 1008);
  static const a0 = CPDFPageSize._('a0', 2380, 3368);
  static const a1 = CPDFPageSize._('a1', 1684, 2380);
  static const a2 = CPDFPageSize._('a2', 1190, 1684);
  static const a3 = CPDFPageSize._('a3', 842, 1190);
  static const a4 = CPDFPageSize._('a4', 595, 842);
  static const a5 = CPDFPageSize._('a5', 421, 595);
  static const a6 = CPDFPageSize._('a6', 297, 421);
  static const a7 = CPDFPageSize._('a7', 210, 297);
  static const a8 = CPDFPageSize._('a8', 148, 210);
  static const a9 = CPDFPageSize._('a9', 105, 148);
  static const a10 = CPDFPageSize._('a10', 74, 105);
  static const b0 = CPDFPageSize._('b0', 2836, 4008);
  static const b1 = CPDFPageSize._('b1', 2004, 2836);
  static const b2 = CPDFPageSize._('b2', 1418, 2004);
  static const b3 = CPDFPageSize._('b3', 1002, 1418);
  static const b4 = CPDFPageSize._('b4', 709, 1002);
  static const b5 = CPDFPageSize._('b5', 501, 709);
  static const archE = CPDFPageSize._('archE', 2592, 3456);
  static const archD = CPDFPageSize._('archD', 1728, 2592);
  static const archC = CPDFPageSize._('archC', 1296, 1728);
  static const archB = CPDFPageSize._('archB', 864, 1296);
  static const archA = CPDFPageSize._('archA', 648, 864);
  static const flsa = CPDFPageSize._('flsa', 612, 936);
  static const flse = CPDFPageSize._('flse', 612, 936);
  static const halfLetter = CPDFPageSize._('halfLetter', 396, 612);
  static const s11x17 = CPDFPageSize._('11x17', 792, 1224);
  static const ledger = CPDFPageSize._('ledger', 1224, 792);

  static const values = [
    letter,
    note,
    legal,
    a0,
    a1,
    a2,
    a3,
    a4,
    a5,
    a6,
    a7,
    a8,
    a9,
    a10,
    b0,
    b1,
    b2,
    b3,
    b4,
    b5,
    archE,
    archD,
    archC,
    archB,
    archA,
    flsa,
    flse,
    halfLetter,
    s11x17,
    ledger,
  ];

  factory CPDFPageSize.custom(int width, int height) {
    return CPDFPageSize._('custom', width, height, isCustom: true);
  }

  @override
  String toString() => isCustom ? 'custom($width x $height)' : name;
}
