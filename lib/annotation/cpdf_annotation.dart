// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:convert';

import 'package:compdfkit_flutter/annotation/cpdf_annotation_state.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:compdfkit_flutter/util/cpdf_rectf.dart';

/// Base annotation model.
///
/// This model describes the common properties shared by all PDF annotations.
/// Concrete annotation types (e.g. ink, highlight, stamp) extend this class to
/// provide type-specific fields.
///
/// Key properties:
/// - [type]: The annotation type.
/// - [title]: The annotation title/subject.
/// - [page]: The page index where the annotation is located.
/// - [content]: The annotation content.
/// - [uuid]: The backend handle of this annotation in the current document.
/// - [createDate]: The creation time, if available.
/// - [markState]: The annotation mark state.
/// - [reviewState]: The annotation review state.
/// - [rect]: The annotation bounds in page coordinates.
///
/// Serialization:
/// - Use [CPDFAnnotation.fromJson] to parse common fields from a JSON map.
/// - Use [toJson] to convert this instance to a JSON map.
///
/// For polymorphic parsing into concrete subclasses, use
/// [CPDFAnnotationRegistry.fromJson].
///
/// {@category annotations}
class CPDFAnnotation {
  final CPDFAnnotationType type;

  String title;

  final int page;

  String content;

  /// Backend identity for current-document operations. Native backends return
  /// session-local handles; Web names can repeat after XFDF import. This value
  /// is not a portable identity across document reopen or platform exchange.
  final String uuid;

  /// SDK-reported creation time; null when unavailable.
  /// The current iOS SDK dependency has no public creation-time getter; on iOS,
  /// this field retains the legacy modification-time fallback for 3.2.1
  /// compatibility. Prefer [modifyDate] when reading modification timestamps.
  final DateTime? createDate;

  /// SDK-reported last modification time, independent of [createDate].
  /// Null when the backend does not expose a reliable modification timestamp.
  /// Browser Web 2.9.4 does not report this timestamp through its public snapshot.
  /// **Since:** 3.3.0
  final DateTime? modifyDate;

  final CPDFAnnotationMarkState markState;

  final CPDFAnnotationReviewState reviewState;

  final CPDFRectF rect;

  CPDFAnnotation({
    required this.type,
    this.title = "",
    required this.page,
    this.content = "",
    required this.uuid,
    this.createDate,
    this.modifyDate,
    this.markState = CPDFAnnotationMarkState.unmarked,
    this.reviewState = CPDFAnnotationReviewState.none,
    required this.rect,
  });

  factory CPDFAnnotation.fromJson(Map<String, dynamic> json) {
    return CPDFAnnotation(
      type: CPDFAnnotationType.fromString(json['type']),
      title: json['title'] ?? '',
      page: json['page'] ?? 0,
      content: json['content'] ?? '',
      uuid: json['uuid'] ?? '',
      createDate: json['createDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['createDate'])
          : null,
      modifyDate: json['modifyDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['modifyDate'])
          : null,
      markState:
          CPDFAnnotationMarkState.fromString(json['markState'] as String?),
      reviewState:
          CPDFAnnotationReviewState.fromString(json['reviewState'] as String?),
      rect: CPDFRectF.fromJson(Map<String, dynamic>.from(json['rect'] ?? {})),
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'title': title,
        'page': page,
        'content': content,
        'uuid': uuid,
        'createDate': createDate?.millisecondsSinceEpoch,
        'modifyDate': modifyDate?.millisecondsSinceEpoch,
        'markState': markState.name,
        'reviewState': reviewState.name,
        'rect': rect.toJson()
      };

  @override
  String toString() => jsonEncode(toJson());
}
