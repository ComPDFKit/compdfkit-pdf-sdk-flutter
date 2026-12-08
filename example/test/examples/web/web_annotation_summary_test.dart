// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/annotation/cpdf_note_annotation.dart';
import 'package:compdfkit_flutter/document/cpdf_document_session.dart';
import 'package:compdfkit_flutter/util/cpdf_rectf.dart';
import 'package:compdfkit_flutter_example/examples/web/shared/web_annotation_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('missing creation time is not replaced by a known modification time',
      () {
    final note = CPDFDocumentAnnotation(
        rawType: 'text',
        annotation: CPDFNoteAnnotation(
          page: 0,
          content: 'Imported note',
          title: 'Reviewer',
          color: Colors.red,
          rect: const CPDFRectF(left: 1, top: 2, right: 24, bottom: 25),
          modifyDate: DateTime.parse('2026-10-13T19:53:33+08:00'),
        ));
    final text = describeWebDocumentAnnotation(note);
    expect(text, contains('Page 1 · text'));
    expect(text, contains('Title: Reviewer'));
    expect(text, contains('Created: unavailable'));
    expect(text, contains('Mark: unavailable'));
    expect(text, contains('Review: unavailable'));
    expect(note.markState, isNull);
    expect(note.reviewState, isNull);
    expect(text, contains('Modified: 2026-10-13T11:53:33.000Z'));
  });
}
