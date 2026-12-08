// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/document/cpdf_destination.dart';
import 'package:compdfkit_flutter/document/cpdf_outline.dart';
import 'package:compdfkit_flutter/document/action/cpdf_uri_action.dart';
import 'package:compdfkit_flutter_example/examples/web/shared/web_outline_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<CPDFOutline> tree() => [
        CPDFOutline(
            uuid: 'root',
            tag: 'temporary',
            title: 'Repeated',
            level: 0,
            childList: [
              CPDFOutline(
                  uuid: 'child',
                  title: '',
                  level: 1,
                  destination: const CPDFDestination(
                      pageIndex: 2, positionX: 10, positionY: 20))
            ]),
        CPDFOutline(
            uuid: 'peer',
            title: 'Repeated',
            level: 0,
            action: CPDFUriAction(uri: 'https://example.com/outline')),
      ];

  test('outline persistence ignores ephemeral IDs and tags', () {
    final before = tree();
    final after = before
        .map((entry) => CPDFOutline.fromJson({
              ...entry.toJson(),
              'uuid': 'new',
              'tag': 'new-tag',
              'childList': [
                for (final child in entry.childList)
                  {
                    ...child.toJson(),
                    'uuid': 'new-child',
                    'tag': 'new-child-tag'
                  }
              ],
            }))
        .toList();
    verifyWebOutlinePersistence(captureWebOutlinePersistence(before),
        captureWebOutlinePersistence(after));
  });

  test('outline persistence rejects order, hierarchy, title and target loss',
      () {
    final before = captureWebOutlinePersistence(tree());
    final changes = <void Function(List<CPDFOutline>)>[
      (values) => values[0].title = 'Changed',
      (values) {
        final first = values.removeAt(0);
        values.add(first);
      },
      (values) => values[0].childList.clear(),
      (values) => values[0].childList[0].destination = null,
      (values) =>
          values[1].action = CPDFUriAction(uri: 'https://example.com/changed'),
      (values) => values.add(CPDFOutline(uuid: '', title: '', level: 0)),
    ];
    for (final change in changes) {
      final after = tree();
      change(after);
      expect(
          () => verifyWebOutlinePersistence(
              before, captureWebOutlinePersistence(after)),
          throwsStateError);
    }
  });

  test('unknown outline targets remain distinct from page zero', () {
    final values = [CPDFOutline(uuid: '', title: '', level: 0)];
    final unknown = captureWebOutlinePersistence(values);
    values.single.destination =
        const CPDFDestination(pageIndex: 0, positionX: 0, positionY: 0);
    expect(
        () => verifyWebOutlinePersistence(
            unknown, captureWebOutlinePersistence(values)),
        throwsStateError);
  });

  test('outline feedback preserves actual zero and marks missing axes', () {
    final text = describeWebDocumentOutlines([
      CPDFOutline(
          uuid: '',
          title: 'Partial',
          level: 0,
          destination: const CPDFDestination(
              pageIndex: 0, isPositionXKnown: true, isPositionYKnown: false)),
      CPDFOutline(
          uuid: '',
          title: 'Legacy',
          level: 0,
          destination: const CPDFDestination(pageIndex: 0)),
    ]);
    expect(text, contains('x=0.0, y=unavailable'));
    expect(text, contains('availability unreported'));
  });

  test('URI outline feedback preserves the target without implying a page', () {
    final text = describeWebDocumentOutlines([
      CPDFOutline(
          uuid: '',
          title: 'Website',
          level: 0,
          action: CPDFUriAction(uri: 'https://example.com/m2?source=outline')),
    ]);
    expect(
        text, contains('external URI: https://example.com/m2?source=outline'));
    expect(text, isNot(contains('no page destination')));
  });

  test(
      'outline feedback includes descendants and distinguishes missing targets',
      () {
    final text = describeWebDocumentOutlines([
      CPDFOutline(uuid: '', title: 'Parent', level: 0, childList: [
        CPDFOutline(
            uuid: '',
            title: 'Child',
            level: 1,
            destination: const CPDFDestination(
                pageIndex: 2,
                positionX: 48,
                positionY: 720,
                isPositionXKnown: true,
                isPositionYKnown: true)),
      ]),
      CPDFOutline(uuid: '', title: '', level: 0),
    ]);
    expect(text, contains('Outlines: 3 (2 top-level)'));
    expect(text, contains('1 Parent: no page destination'));
    expect(text, contains('1.1 Child: page 3, x=48.0, y=720.0'));
    expect(text, contains('2 (untitled): no page destination'));
    expect(text, contains('zoom are unavailable'));
    expect(describeWebDocumentOutlines([]), contains('No outlines.'));
  });
}
