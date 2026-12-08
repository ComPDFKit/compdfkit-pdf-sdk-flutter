/*
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 *
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 *
 */

import 'package:compdfkit_flutter/document/action/cpdf_action.dart';
import 'package:compdfkit_flutter/document/cpdf_destination.dart';

/// A detached outline entry with ordered descendants and an optional action.
/// Document-session queries normalize top-level [level] to zero; the legacy
/// outline-root API may include a synthetic root. Reading an entry does not
/// execute its action or navigate the reader.
class CPDFOutline {
  /// SDK identifier, or an empty string when the backend exposes no identity.
  /// Web outline entries must not be matched or edited solely by this value.
  final String uuid;

  /// Optional SDK tag; an empty value does not imply a document destination.
  String? tag;

  /// Display title, which may be empty and need not be unique.
  String title;

  /// Depth reported by the query API; see the class-level root convention.
  int level;

  /// In-document target when the SDK exposes one. Coordinates retain SDK
  /// destination units; this is not an annotation rectangle or viewport point.
  CPDFDestination? destination;

  /// Immediate children in document order, including actionless entries.
  List<CPDFOutline> childList;

  /// Optional action, such as an external URI or an in-document GoTo action.
  /// A missing [destination] does not mean that this entry has no action.
  CPDFAction? action;

  /// Creates a detached entry; mutating it does not update the SDK document.
  CPDFOutline(
      {required this.uuid,
      this.tag = '',
      required this.title,
      required this.level,
      this.destination,
      this.childList = const [],
      this.action});

  /// Decodes the legacy outline map, including nested children and actions.
  factory CPDFOutline.fromJson(Map<String, dynamic> json) {
    return CPDFOutline(
        uuid: json['uuid'] ?? '',
        tag: json['tag'] ?? '',
        title: json['title'] ?? '',
        level: json['level'] ?? 0,
        destination: json['destination'] != null
            ? CPDFDestination.fromJson(
                Map<String, dynamic>.from(json['destination'] ?? {}))
            : null,
        childList: (json['childList'] as List<dynamic>? ?? [])
            .map((e) => CPDFOutline.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        action: json['action'] != null
            ? CPDFAction.fromJson(
                Map<String, dynamic>.from(json['action'] ?? {}))
            : null);
  }

  /// Encodes the detached tree without executing or persisting its actions.
  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'tag': tag,
      'title': title,
      'level': level,
      'destination': destination?.toJson(),
      'childList': childList.map((e) => e.toJson()).toList(),
      'action': action?.toJson(),
    };
  }
}
