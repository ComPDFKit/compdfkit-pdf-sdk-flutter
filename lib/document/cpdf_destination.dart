// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

/// An in-document page target using the originating SDK's destination units.
/// This legacy model does not encode PDF destination modes such as XYZ/Fit.
/// Missing SDK coordinates/zoom retain their legacy numeric zero defaults.
/// Availability flags distinguish known zero values from unavailable Web data;
/// legacy maps may omit those flags. Do not infer a destination mode from zero.
class CPDFDestination {
  /// Zero-based page index. Validate it against the current document before
  /// navigation; a model alone does not guarantee that the page exists.
  final int pageIndex;

  /// SDK destination zoom; zero represents unspecified or unavailable zoom.
  /// Web SDK 2.9.4 outline queries do not expose this value; check [isZoomKnown].
  final double zoom;

  /// Horizontal destination coordinate in SDK units, defaulting to zero.
  /// Check [isPositionXKnown] before interpreting a Web snapshot's zero value.
  final double positionX;

  /// Vertical destination coordinate in SDK units, defaulting to zero.
  /// Check [isPositionYKnown] for availability. Do not reuse annotation-space
  /// conversion without checking its contract.
  final double positionY;

  /// Whether horizontal coordinates were reported by the snapshot backend.
  /// True includes an SDK-reported zero; false means [positionX] is a compatibility
  /// fallback. Null means availability was not reported by a legacy caller or
  /// backend. This flag does not establish the PDF destination mode or units.
  /// **Since:** 3.3.0
  final bool? isPositionXKnown;

  /// Whether vertical coordinates were reported by the snapshot backend.
  /// True includes an SDK-reported zero; false means [positionY] is a compatibility
  /// fallback. Null means availability was not reported. Each axis is tracked
  /// independently so a known coordinate is retained when the other is missing.
  /// **Since:** 3.3.0
  final bool? isPositionYKnown;

  /// Whether the snapshot backend obtained an explicit zoom value.
  /// False means [zoom] is an unspecified/unavailable compatibility fallback;
  /// null means availability was not reported. WebViewer 2.9.4 outline queries
  /// set this false. Neither true nor zero identifies an XYZ/Fit mode.
  /// **Since:** 3.3.0
  final bool? isZoomKnown;

  /// Creates a page target without performing reader navigation.
  /// Numeric arguments do not automatically set availability flags.
  const CPDFDestination({
    required this.pageIndex,
    this.zoom = 0.0,
    this.positionX = 0.0,
    this.positionY = 0.0,
    this.isPositionXKnown,
    this.isPositionYKnown,
    this.isZoomKnown,
  });

  /// Decodes a legacy map with a required page index; absent coordinates and
  /// zoom default to zero. Missing flags remain null; non-boolean flags are
  /// rejected rather than inferred from the numeric values.
  factory CPDFDestination.fromJson(Map<String, dynamic> json) {
    return CPDFDestination(
      pageIndex: json['pageIndex'],
      zoom: (json['zoom'] as num?)?.toDouble() ?? 0,
      positionX: (json['positionX'] as num?)?.toDouble() ?? 0,
      positionY: (json['positionY'] as num?)?.toDouble() ?? 0,
      isPositionXKnown: json['isPositionXKnown'] as bool?,
      isPositionYKnown: json['isPositionYKnown'] as bool?,
      isZoomKnown: json['isZoomKnown'] as bool?,
    );
  }

  /// Encodes numeric targets and reported availability; null flags are omitted
  /// to retain legacy map shape. Destination mode is not represented.
  Map<String, dynamic> toJson() {
    return {
      'pageIndex': pageIndex,
      'zoom': zoom,
      'positionX': positionX,
      'positionY': positionY,
      if (isPositionXKnown != null) 'isPositionXKnown': isPositionXKnown,
      if (isPositionYKnown != null) 'isPositionYKnown': isPositionYKnown,
      if (isZoomKnown != null) 'isZoomKnown': isZoomKnown,
    };
  }
}
