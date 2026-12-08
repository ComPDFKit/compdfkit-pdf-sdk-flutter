// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _NotesControls on _WebDocumentBusinessExampleState {
  List<Widget> _notesControls() => [
        _button('Update note', () async {
          final previous = _note!;
          final index = _notes.indexOf(previous);
          _note = await _document.annotations
              .updateContent(previous, _noteContents.text);
          if (index >= 0) {
            _notes[index] = _note!;
          }
          return 'Updated note contents.';
        },
            enabled: _note != null,
            primary: true,
            capability: CPDFDocumentOperation.updateAnnotationContent),
        _button('Delete note', () async {
          await _document.annotations.delete(_note!);
          _notes.remove(_note);
          _note = null;
          _actualReviewState = null;
          _actualMarkState = null;
          _reply = null;
          _replies.clear();
          return 'Deleted note.';
        },
            enabled: _note != null,
            capability: CPDFDocumentOperation.deleteAnnotation),
      ];
  Future<String> _create() async {
    _note = await _document.annotations.createNote(CPDFNoteAnnotation(
        page: _pageIndex,
        content: _noteContents.text,
        color: Colors.red,
        rect: const CPDFRectF(left: 100, top: 100, right: 124, bottom: 124)));
    _notes.add(_note!);
    _actualReviewState = null;
    _actualMarkState = null;
    _reply = null;
    _replies.clear();
    return 'Created note: ${_note!.annotation.uuid}';
  }
}
