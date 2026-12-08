// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _OutlineControls on _WebDocumentBusinessExampleState {
  List<Widget> _outlineControls(bool canOperate) => [
        _heading('Outline tree',
            'Select an entry to go to its page. Expand a branch to see its children.'),
        _button('Refresh outlines', _readOutlines,
            capability: CPDFDocumentOperation.readOutlines),
        if (!_outlinesRead)
          const Text('Outline not loaded.')
        else if (_outlines.isEmpty)
          const Text('This document has no outline entries.')
        else
          _objectList('Outlines (${_outlines.length})', [
            for (final entry in _outlines)
              if (_outlineVisible(entry.label.split(' ').first))
                Padding(
                    padding: EdgeInsets.only(
                        left: ((entry.label.split(' ').first.split('.').length - 1) * 8.0)
                            .clamp(0, 24)),
                    child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        selected: _outline?.label == entry.label,
                        selectedTileColor: WebExampleDesign.primarySoft,
                        leading: entry.outline.childList.isEmpty
                            ? const SizedBox(width: 32)
                            : SizedBox(
                                width: 32,
                                child: IconButton(
                                    tooltip: _outlineExpansion[entry.label.split(' ').first] == true
                                        ? 'Collapse branch'
                                        : 'Expand branch',
                                    padding: EdgeInsets.zero,
                                    icon: Icon(
                                        _outlineExpansion[entry.label.split(' ').first] == true
                                            ? Icons.expand_more
                                            : Icons.chevron_right,
                                        size: 18),
                                    onPressed: () => _updateUi(() {
                                          final path =
                                              entry.label.split(' ').first;
                                          _outlineExpansion[path] =
                                              !(_outlineExpansion[path] ??
                                                  false);
                                        }))),
                        title: Tooltip(
                            message: entry.label,
                            child: Text(
                                entry.outline.title.isEmpty
                                    ? '(untitled)'
                                    : entry.outline.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis)),
                        onTap: canOperate && !_busy
                            ? () => unawaited(_run(() async {
                                  _outline = entry;
                                  final page = _outlinePage;
                                  if (page == null) {
                                    return 'This outline has no valid page target.';
                                  }
                                  await _reader!.setCurrentPageIndex(page);
                                  _pageIndex = page;
                                  return 'Navigated to page ${page + 1}.';
                                }))
                            : null)),
          ]),
        if (_outline == null)
          const Text('Select an outline entry to navigate.')
        else ...[
          _advanced('Advanced / Destination', [
            _property(
                'Title',
                _outline!.outline.title.isEmpty
                    ? '(untitled)'
                    : _outline!.outline.title),
            _property('Path', _outline!.label.split(' ').first),
            _property(
                'Target page',
                _outlinePage == null
                    ? 'No valid page target'
                    : '${_outlinePage! + 1}'),
            _details('Destination details',
                describeWebDocumentOutlines([_outline!.outline])),
            const Text(
                'Page navigation only. External links, position and zoom are not applied.'),
          ]),
        ],
      ];

  bool _outlineVisible(String path) {
    final levels = path.split('.');
    for (var i = 1; i < levels.length; i++) {
      if (_outlineExpansion[levels.take(i).join('.')] != true) {
        return false;
      }
    }
    return true;
  }
}
