// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/annotation/cpdf_note_annotation.dart';
import 'package:compdfkit_flutter/document/cpdf_document_session.dart';
import 'package:compdfkit_flutter/document/cpdf_outline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Verifies all 26 nodes, including duplicate titles and twelve nested levels.
/// Identity is established by tree position, never by a title or native UUID.
Future<void> verifyM2DeepOutlines(CPDFDocumentSession current) async {
  final roots = await current.getOutlines();
  expect(roots, hasLength(2));
  void check(CPDFOutline node, String title, int level, int page) {
    expect(node.title, title);
    expect(node.level, level);
    expect(node.destination?.pageIndex, page);
  }

  check(roots.first, 'Repeated title', 0, 0);
  check(roots.last, 'Repeated title', 0, 2);
  expect(roots.last.childList, isEmpty);
  expect(roots.first.childList, hasLength(1));
  var node = roots.first.childList.single;
  for (var depth = 1; depth <= 12; depth++) {
    check(node, 'Depth ${depth.toString().padLeft(2, '0')}', depth, depth % 3);
    expect(node.childList, hasLength(depth == 12 ? 1 : 2));
    final sibling = node.childList.first;
    check(sibling, 'Repeated title', depth + 1, (depth + 1) % 3);
    expect(sibling.childList, isEmpty);
    if (depth < 12) {
      node = node.childList.last;
    }
  }
}

/// Checks fields shared by SDK-produced Web, Android and iOS XFDF fixtures.
/// Native UUIDs are session-local handles; PDF names are checked in XML/Web.
Future<void> verifyM2XfdfExchange(CPDFDocumentSession current,
    {bool creationTimeKnown = true, bool modificationTimeKnown = false}) async {
  final note = (await current.annotations.getPage(0))
      .singleWhere((value) => value.annotation.content == 'M2 XFDF audit');
  // Native UUIDs are session-local pointer handles, unlike XFDF names.
  expect(note.annotation.uuid, isNotEmpty);
  expect(note.annotation.page, 0);
  expect(note.annotation.title, 'Guest');
  expect(note.annotation.createDate?.toUtc(),
      creationTimeKnown ? DateTime.utc(2026, 10, 13, 11, 53, 33) : null);
  expect(note.annotation.modifyDate?.toUtc(),
      modificationTimeKnown ? DateTime.utc(2026, 10, 13, 11, 53, 33) : null);
  expect((note.annotation as CPDFNoteAnnotation).alpha, closeTo(255, 0.1));
  expect(
      (note.annotation as CPDFNoteAnnotation).color, const Color(0xFFFF0000));
  expect(note.annotation.rect.left, closeTo(100, 0.1));
  expect(note.annotation.rect.top, closeTo(100, 0.1));
  expect(note.annotation.rect.right, closeTo(124, 0.1));
  expect(note.annotation.rect.bottom, closeTo(124, 0.1));
  final replies = await current.annotations.getReplies(note);
  expect(replies, hasLength(1));
  expect(replies.single.content, 'M2 XFDF audit reply');
  expect(replies.single.author, 'Reviewer');
  expect(replies.single.parentId, note.annotation.uuid);
  expect(replies.single.pageIndex, 0);
}
