// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/document/cpdf_document_session.dart';

/// Shows annotation metadata without substituting one timestamp for another.
String describeWebDocumentAnnotation(CPDFDocumentAnnotation value) {
  final annotation = value.annotation;
  final title = annotation.title.isEmpty ? '' : 'Title: ${annotation.title}\n';
  final created =
      annotation.createDate?.toUtc().toIso8601String() ?? 'unavailable';
  final modified =
      annotation.modifyDate?.toUtc().toIso8601String() ?? 'unavailable';
  return 'Page ${annotation.page + 1} · ${value.rawType}\n'
      '${annotation.content.isEmpty ? '(no contents)' : annotation.content}\n'
      '${title}Created: $created\nModified: $modified\n'
      'Mark: ${value.markState?.name ?? 'unavailable'}\n'
      'Review: ${value.reviewState?.name ?? 'unavailable'}';
}
