// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _AnnotationControls on _WebDocumentBusinessExampleState {
  List<Widget> _annotationControls(bool canOperate) {
    return [
      _selector<_AnnotationTools>(
          'Task',
          _AnnotationTools.values,
          _tools,
          (value) => switch (value) {
                _AnnotationTools.notes => 'Notes',
                _AnnotationTools.freeText => 'Free text',
                _AnnotationTools.shapes => 'Shapes',
                _AnnotationTools.replies => 'Comments & review',
                _AnnotationTools.links => 'Links',
                _AnnotationTools.markup => 'Markup',
              },
          (value) => _updateUi(() {
                if (value == null) {
                  return;
                }
                _tools = value;
                final isLink = _shape?.annotation is CPDFLinkAnnotation;
                final isMarkup = _shape?.annotation is CPDFMarkupAnnotation;
                if ((_tools == _AnnotationTools.links && !isLink) ||
                    (_tools == _AnnotationTools.shapes &&
                        (isLink || isMarkup)) ||
                    (_tools == _AnnotationTools.markup && !isMarkup)) {
                  _shape = null;
                }
              }),
          numbered: false),
      _button('Refresh annotations', _query,
          capability: CPDFDocumentOperation.readAnnotations),
      if (_tools == _AnnotationTools.notes ||
          _tools == _AnnotationTools.replies)
        _heading(
            _tools == _AnnotationTools.replies ? 'Parent note' : 'Notes',
            _tools == _AnnotationTools.replies
                ? 'Select the note you want to review.'
                : 'Create a note, or select one to edit its contents.'),
      if (_tools == _AnnotationTools.notes)
        _contentsInput('Note contents', _noteContents),
      if (_tools == _AnnotationTools.notes ||
          _tools == _AnnotationTools.replies)
        _selector(
            'Page ${_pageIndex + 1} note',
            _notes,
            _note,
            (value) => value.annotation.content.isEmpty
                ? 'Untitled note'
                : value.annotation.content,
            (value) => _updateUi(() {
                  _note = value;
                  _actualReviewState = null;
                  _actualMarkState = null;
                  if (value != null) {
                    _noteContents.text = value.annotation.content;
                  }
                  _reply = null;
                  _replies.clear();
                })),
      if (_tools == _AnnotationTools.notes)
        _button('Create note', _create,
            capability: CPDFDocumentOperation.createNote),
      if (_tools == _AnnotationTools.markup) ..._markupControls(),
      if (_tools == _AnnotationTools.links) ..._linksControls(),
      if (_tools == _AnnotationTools.shapes) ..._shapesControls(),
      if (_tools == _AnnotationTools.replies) ..._repliesControls(canOperate),
      if (_tools == _AnnotationTools.freeText) ..._freeTextControls(),
      if (_tools == _AnnotationTools.notes) ..._notesControls(),
      if (_selectedAnnotation != null)
        _details('Selected object',
            describeWebDocumentAnnotation(_selectedAnnotation!)),
      if (_tools == _AnnotationTools.replies && _replies.isNotEmpty)
        _details('Reply list (${_replies.length})',
            _replies.map((r) => '${r.author}: ${r.content}').join('\n')),
    ];
  }
}
