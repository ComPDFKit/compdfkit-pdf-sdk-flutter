// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _RepliesControls on _WebDocumentBusinessExampleState {
  List<Widget> _repliesControls(bool canOperate) => [
        _heading(
            'Replies', 'Choose a parent note, then read or edit its replies.'),
        if (canOperate &&
            !_availableOperations.contains(CPDFDocumentOperation.readReplies))
          const Text('Reply operations are unavailable in this runtime.'),
        if (_note == null)
          const Text(
              'Read annotations and select a parent note before managing replies.'),
        _contentsInput('Reply contents', _replyContents,
            enabled: canOperate &&
                (_availableOperations
                        .contains(CPDFDocumentOperation.createReply) ||
                    _availableOperations
                        .contains(CPDFDocumentOperation.updateReply))),
        _selector(
            'Selected note reply',
            _replies,
            _reply,
            (value) => '${value.author}: ${value.content}',
            (value) => _updateUi(() {
                  _reply = value;
                  if (value != null) {
                    _replyContents.text = value.content;
                  }
                })),
        _button('Add reply', () async {
          _reply = await _document.annotations
              .addReply(_note!, _replyContents.text, author: 'Reviewer');
          _replies.add(_reply!);
          return 'Created reply: ${_reply!.id}';
        },
            enabled: _note != null,
            capability: CPDFDocumentOperation.createReply),
        _button('Query replies', () async {
          final selectedId = _reply?.id;
          final replies = await _document.annotations.getReplies(_note!);
          _replies.clear();
          _replies.addAll(replies);
          final matches =
              replies.where((value) => value.id == selectedId).toList();
          _reply = matches.length == 1 ? matches.single : null;
          if (_reply != null) {
            _replyContents.text = _reply!.content;
          }
          return 'Replies: ${replies.length}';
        },
            enabled: _note != null,
            capability: CPDFDocumentOperation.readReplies),
        _button('Update reply', () async {
          final index = _replies.indexOf(_reply!);
          _reply = await _document.annotations
              .updateReply(_reply!, _replyContents.text);
          _replies[index] = _reply!;
          return 'Updated reply contents.';
        },
            enabled: _reply != null,
            capability: CPDFDocumentOperation.updateReply),
        _button('Delete reply', () async {
          await _document.annotations.deleteReply(_reply!);
          _replies.remove(_reply);
          _reply = null;
          return 'Deleted reply.';
        },
            enabled: _reply != null,
            capability: CPDFDocumentOperation.deleteReply),
        _advanced('Review & mark state', [
          _heading('Review & mark state',
              'Read actual states separately from pending values.'),
          _selector<CPDFAnnotationReviewState>(
              'Review state',
              CPDFAnnotationReviewState.values
                  .where((s) => s != CPDFAnnotationReviewState.error)
                  .toList(),
              _reviewState,
              (s) => s.name,
              (s) => _updateUi(() {
                    if (s != null) {
                      _reviewState = s;
                    }
                  }),
              numbered: false),
          _button('Set review state', () async {
            _actualReviewState = null;
            final state = await _document.annotations
                .setReviewState(_note!, _reviewState);
            _actualReviewState = state;
            return 'Review state: ${state.name}';
          },
              enabled: _note != null,
              capability: CPDFDocumentOperation.updateAnnotationReviewState),
          _selector<CPDFAnnotationMarkState>(
              'Mark state',
              CPDFAnnotationMarkState.values,
              _markState,
              (s) => s.name,
              (s) => _updateUi(() {
                    if (s != null) {
                      _markState = s;
                    }
                  }),
              numbered: false),
          _button('Set mark state', () async {
            _actualMarkState = null;
            final state =
                await _document.annotations.setMarkState(_note!, _markState);
            _actualMarkState = state;
            return 'Mark state: ${state.name}';
          },
              enabled: _note != null,
              capability: CPDFDocumentOperation.updateAnnotationMarkState),
          _button('Read annotation states', () async {
            _actualReviewState = null;
            _actualMarkState = null;
            final review = await _document.annotations.getReviewState(_note!);
            final mark = await _document.annotations.getMarkState(_note!);
            _actualReviewState = review;
            _actualMarkState = mark;
            return 'Review state: ${review.name}; Mark state: ${mark.name}';
          },
              enabled: _note != null,
              capability: CPDFDocumentOperation.readAnnotationReviewState),
          Text(
              'Last read review: ${_actualReviewState?.name ?? 'Not read'}; mark: ${_actualMarkState?.name ?? 'Not read'}'),
          const Text('State records are separate from plain replies. '
              'Missing or multiple states are reported explicitly.'),
        ]),
      ];
}
