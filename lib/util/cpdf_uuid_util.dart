/*
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 *
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 *
 */

/// Generates opaque identifiers for standalone native document channels.
class CpdfUuidUtil {
  static int _lastId = 0;

  /// Returns a numeric identifier unique within this Dart isolate.
  /// A time-seeded logical counter prevents reuse during rapid creation and
  /// clock rollback. The value is an opaque handle, not an event timestamp.
  static String generateShortUniqueId() {
    final now = DateTime.now().millisecondsSinceEpoch;
    _lastId = now > _lastId ? now : _lastId + 1;
    return _lastId.toString();
  }
}
