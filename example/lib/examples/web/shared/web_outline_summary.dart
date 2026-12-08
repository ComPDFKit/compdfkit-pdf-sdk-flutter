// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:convert';

import 'package:compdfkit_flutter/document/cpdf_outline.dart';
import 'package:compdfkit_flutter/document/action/cpdf_uri_action.dart';
import 'package:compdfkit_flutter/document/action/cpdf_goto_action.dart';

/// Describes the entire tree in document order, including actionless entries.
/// Coordinates use SDK units; WebViewer 3.0.0 reports the target position but
/// still omits the destination mode and XYZ zoom.
String describeWebDocumentOutlines(List<CPDFOutline> entries) {
  final lines = <String>[];
  void walk(List<CPDFOutline> values, String prefix) {
    for (var index = 0; index < values.length; index++) {
      final value = values[index];
      final number = '$prefix${index + 1}';
      final destination = value.destination;
      final target = destination == null
          ? switch (value.action) {
              CPDFUriAction(uri: final uri) => 'external URI: $uri',
              CPDFGoToAction(pageIndex: final page) =>
                'page ${page + 1} (action; coordinates unavailable)',
              null => 'no page destination',
              _ =>
                'action: ${value.action!.actionType.name} (no page destination)',
            }
          : 'page ${destination.pageIndex + 1}, '
              'x=${_coordinate(destination.positionX, destination.isPositionXKnown)}, '
              'y=${_coordinate(destination.positionY, destination.isPositionYKnown)}';
      lines.add(
          '$number ${value.title.isEmpty ? '(untitled)' : value.title}: $target');
      walk(value.childList, '$number.');
    }
  }

  walk(entries, '');
  return 'Outlines: ${lines.length} (${entries.length} top-level)\n'
      '${lines.isEmpty ? 'No outlines.' : lines.join('\n')}\n'
      'Destination mode and zoom are unavailable in WebViewer 3.0.0.';
}

/// Captures an ordered outline tree for the Demo's PDF export/reopen check.
/// Preserves titles (including duplicates/empty titles), levels, child order,
/// available destinations and actions. Session-local UUIDs/tags are excluded.
/// This checks queried data only; missing SDK action/zoom/mode metadata is not
/// evidence that the corresponding PDF information persisted correctly.
String captureWebOutlinePersistence(List<CPDFOutline> entries) {
  Map<String, dynamic> capture(CPDFOutline entry) => {
        'title': entry.title,
        'level': entry.level,
        'destination': entry.destination?.toJson(),
        'action': entry.action?.toJson(),
        'children': entry.childList.map(capture).toList(),
      };
  return jsonEncode(entries.map(capture).toList());
}

/// Rejects changed ordered tree snapshots after PDF export/reopen.
/// Inputs must come from [captureWebOutlinePersistence]. Failure does not undo
/// document replacement; query the current tree again before deciding to retry.
void verifyWebOutlinePersistence(String before, String after) {
  if (before != after) {
    throw StateError('Outline snapshot changed after PDF export/reopen. '
        'Read outlines again to inspect the current SDK data.');
  }
}

String _coordinate(double value, bool? known) => switch (known) {
      true => value.toString(),
      false => 'unavailable',
      null => '$value (availability unreported)',
    };
