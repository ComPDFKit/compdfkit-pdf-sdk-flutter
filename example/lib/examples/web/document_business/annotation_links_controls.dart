// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _LinksControls on _WebDocumentBusinessExampleState {
  List<Widget> _linksControls() => [
        _heading('Links'),
        _selector<String>('Link type', const ['Web link', 'Last page'],
            _newLinkType, (v) => v, (v) => _updateUi(() => _newLinkType = v!),
            numbered: false),
        _selector(
            'Page ${_pageIndex + 1} link',
            _shapes.where((v) => v.annotation is CPDFLinkAnnotation).toList(),
            _shape,
            _linkTarget,
            (value) => _updateUi(() => _shape = value)),
        if (_newLinkType == 'Web link')
          _button('Create web link', () async {
            final link = await _document.annotations.createUriLink(
                CPDFLinkAnnotation(
                    title: '',
                    page: _pageIndex,
                    content: '',
                    rect: const CPDFRectF(
                        left: 80, top: 180, right: 220, bottom: 220),
                    action: CPDFUriAction(
                        uri:
                            'https://example.com/m2-link-${++_annotationSequence}')));
            _shapes.add(link);
            _shape = link;
            return 'Created web link: ${link.annotation.uuid}';
          }, capability: CPDFDocumentOperation.createUriLink),
        if (_newLinkType == 'Last page')
          _button('Create link to last page', () async {
            final link = await _document.annotations.createPageLink(
                CPDFLinkAnnotation(
                    title: '',
                    page: _pageIndex,
                    content: '',
                    rect: const CPDFRectF(
                        left: 80, top: 240, right: 220, bottom: 280),
                    action: CPDFGoToAction(pageIndex: _pageCount - 1)));
            _shapes.add(link);
            _shape = link;
            return 'Created page link: ${_linkTarget(link)}. '
                'Download PDF to keep a copy.';
          }, capability: CPDFDocumentOperation.createPageLink),
        _button('Open page link sample', () async {
          if (await _document.hasChanges()) {
            return 'This document has changes. Keep this session open, or reopen the example to switch samples.';
          }
          await _web!.loadDocument(CPDFWebDocumentSource.url(
              Uri.base.resolve('assets/assets/m2_page_links.pdf').toString()));
          _clearObjectHandles();
          _pageCount = await _reader!.getPageCount();
          _pageIndex = 0;
          await _query();
          _shape = _shapes
              .singleWhere((value) => value.annotation.uuid == 'goto-last');
          return 'Opened page link sample: ${_linkTarget(_shape!)}. '
              'Only the target page is exposed; position and zoom are unavailable.';
        }),
        if (_shape?.annotation is CPDFLinkAnnotation)
          Text('Link target: ${_linkTarget(_shape!)}'),
        const Text(
            'Creation does not open the destination. Link target and geometry editing are unavailable.'),
        _button('Delete link', () async {
          await _document.annotations.delete(_shape!);
          _shapes.remove(_shape);
          _shape = null;
          return 'Deleted link.';
        },
            enabled: _shape?.annotation is CPDFLinkAnnotation,
            capability: CPDFDocumentOperation.deleteAnnotation),
      ];
}
