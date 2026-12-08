// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:async';
import 'dart:convert';

import 'package:compdfkit_flutter/annotation/cpdf_ink_annotation.dart';
import 'package:compdfkit_flutter/annotation/cpdf_polygon_annotation.dart';

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:compdfkit_flutter/document/action/cpdf_goto_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';

import 'shared/web_annotation_summary.dart';
import 'shared/web_example_environment.dart';
import 'shared/web_example_workspace.dart';
import 'shared/web_example_panel.dart';
import 'document_business_scenario.dart';
import 'controller/widgets/web_control_components.dart';
import 'controller/widgets/web_operation_feedback.dart';
import 'controller/web_viewer_session_controller.dart'
    show WebOperationFeedback, WebOperationPhase;
import '../../app/web_example_design.dart';
import 'shared/web_form_summary.dart';
import 'shared/web_form_persistence.dart';
import 'shared/web_outline_summary.dart';

export 'document_business_scenario.dart' show WebDocumentBusinessKind;

part 'document_business/business_components.dart';
part 'document_business/annotation_controls.dart';
part 'document_business/annotation_markup_controls.dart';
part 'document_business/annotation_links_controls.dart';
part 'document_business/annotation_shapes_controls.dart';
part 'document_business/annotation_replies_controls.dart';
part 'document_business/annotation_free_text_controls.dart';
part 'document_business/annotation_notes_controls.dart';
part 'document_business/form_controls.dart';
part 'document_business/xfdf_controls.dart';
part 'document_business/outline_controls.dart';
part 'document_business/persistence_verification.dart';
part 'document_business/business_usage.dart';

enum _AnnotationTools { notes, freeText, shapes, replies, links, markup }

/// Focused document business examples using the unified document session API.
class WebDocumentBusinessExample extends StatefulWidget {
  /// Creates an example for the requested document workflow.
  const WebDocumentBusinessExample({super.key, required this.kind});

  /// Workflow that determines the document fixture and available controls.
  final WebDocumentBusinessKind kind;
  @override
  State<WebDocumentBusinessExample> createState() =>
      _WebDocumentBusinessExampleState();
}

class _WebDocumentBusinessExampleState
    extends State<WebDocumentBusinessExample> {
  CPDFWebReaderController? _web;
  CPDFReaderController? _reader;
  CPDFAnnotationReviewState _reviewState = CPDFAnnotationReviewState.accepted;
  CPDFAnnotationReviewState? _actualReviewState;
  CPDFAnnotationMarkState? _actualMarkState;
  String _newShapeType = 'Rectangle';
  String _newMarkupType = 'Highlight';
  String _newLinkType = 'Web link';
  String? _resultDetails;
  bool _formsRead = false;
  bool _outlinesRead = false;
  final _outlineExpansion = <String, bool>{};
  CPDFAnnotationMarkState _markState = CPDFAnnotationMarkState.marked;
  final _fields = <CPDFDocumentForm>[];
  CPDFDocumentForm? _field;
  bool? _checkedValue;
  int? _choiceIndex;
  final _fieldValue = TextEditingController(text: 'M2 field value');
  CPDFDocumentAnnotation? _note;
  final _notes = <CPDFDocumentAnnotation>[];
  CPDFDocumentReply? _reply;
  final _replies = <CPDFDocumentReply>[];
  CPDFDocumentAnnotation? _shape;
  String? _xfdf;
  final _xfdfInput = TextEditingController();
  bool _importingXfdf = false;
  final _outlines = <({String label, CPDFOutline outline})>[];
  ({String label, CPDFOutline outline})? _outline;
  final _shapes = <CPDFDocumentAnnotation>[];
  final _freeTexts = <CPDFDocumentAnnotation>[];
  CPDFDocumentAnnotation? _freeText;
  final _noteContents = TextEditingController(text: 'Document note');
  final _freeTextContents = TextEditingController(text: 'Free text');
  final _replyContents = TextEditingController(text: 'M2 reply');
  String _status = 'Loading document...';
  String? _error;
  bool _busy = false;
  Set<CPDFDocumentOperation> _availableOperations = const {};
  String? _capabilityError;
  int _pageIndex = 0;
  int _pageCount = 0;
  int _annotationSequence = 0;
  _AnnotationTools _tools = _AnnotationTools.notes;
  CPDFDocumentSession get _document => _reader!.document;

  @override
  void initState() {
    super.initState();
    unawaited(WebExampleEnvironment.initialize());
  }

  void _updateUi(VoidCallback action) {
    if (mounted) {
      setState(action);
    }
  }

  Future<void> _run(Future<String> Function() operation) async {
    setState(() {
      _busy = true;
      _error = null;
      _status = 'Working...';
      _resultDetails = null;
    });
    try {
      final status = await operation();
      if (mounted) {
        setState(() {
          _status = status.split('\n').first;
          _resultDetails =
              status.contains('\n') || status.length > 180 ? status : null;
          if (_status.length > 180) {
            _status = 'Operation completed. See operation details.';
          }
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _resultDetails = error.toString();
          _error = error is CPDFReaderException
              ? switch (error.code) {
                  'permission_denied' => 'This document or field is read-only.',
                  'capability_unavailable' =>
                    'This operation is unavailable for the current object or runtime.',
                  'stale_document' =>
                    'The document changed. Reopen this example and try again.',
                  'invalid_argument' =>
                    'Check the input values. See advanced details for the reason.',
                  _ =>
                    'The operation could not be verified. Refresh the current data before trying again.',
                }
              : 'The operation could not be completed. See advanced details.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Widget _button(String title, Future<String> Function() operation,
      {bool enabled = true,
      bool primary = false,
      String? disabledReason,
      CPDFDocumentOperation? capability}) {
    final onPressed = _reader == null ||
            !_document.isCurrent ||
            _busy ||
            _capabilityError != null ||
            !enabled ||
            (capability != null && !_availableOperations.contains(capability))
        ? null
        : () => _run(operation);
    final reason = _reader == null
        ? 'Wait for the document to load.'
        : !_document.isCurrent
            ? 'Document unavailable. Reopen this example.'
            : _busy
                ? 'Wait for the current operation.'
                : _capabilityError != null
                    ? 'Retry the capability check.'
                    : capability != null &&
                            !_availableOperations.contains(capability)
                        ? 'This operation is unavailable in this runtime.'
                        : !enabled
                            ? disabledReason ??
                                'Select a ${_tools == _AnnotationTools.replies ? 'parent note or reply' : _tools == _AnnotationTools.notes ? 'note' : 'compatible object'} first.'
                            : null;
    final emphasize = primary ||
        (title.startsWith('Create ') && _selectedAnnotation == null) ||
        title == 'Update field value' ||
        title == 'Add reply' ||
        title == 'Go to target page';
    final icon = title.startsWith('Create ') || title == 'Add reply'
        ? Icons.add_rounded
        : title.startsWith('Delete ')
            ? Icons.delete_outline_rounded
            : title.startsWith('Update ')
                ? Icons.edit_outlined
                : title.startsWith('Set ')
                    ? Icons.check_rounded
                    : title.startsWith('Export ') ||
                            title.startsWith('Download ')
                        ? Icons.file_download_outlined
                        : title.startsWith('Import ')
                            ? Icons.file_upload_outlined
                            : title.startsWith('Open ')
                                ? Icons.folder_open_outlined
                                : title.startsWith('Go ')
                                    ? Icons.arrow_forward_rounded
                                    : Icons.refresh_rounded;
    final button = emphasize
        ? FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 16),
            label: Text(title, textAlign: TextAlign.center))
        : OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 16),
            style: title.startsWith('Delete ')
                ? OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFAE4545))
                : null,
            label: Text(title, textAlign: TextAlign.center));
    return reason == null
        ? button
        : Tooltip(
            message: reason,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  button,
                  if (capability != null &&
                      _reader != null &&
                      !_busy &&
                      !_availableOperations.contains(capability))
                    Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(reason,
                            style: const TextStyle(
                                fontSize: 12,
                                color: WebExampleDesign.textMuted))),
                ]));
  }

  Widget _contentsInput(String label, TextEditingController controller,
      {bool enabled = true}) {
    return SizedBox(
        width: double.infinity,
        child: TextField(
          controller: controller,
          onChanged: (_) => _updateUi(() {}),
          style: const TextStyle(fontSize: 13, color: WebExampleDesign.text),
          enabled: _reader != null &&
              _document.isCurrent &&
              !_busy &&
              _capabilityError == null &&
              enabled,
          minLines: 1,
          maxLines: 2,
          decoration: webControlInputDecoration(label: label),
        ));
  }

  Widget _selector<T>(String label, List<T> values, T? selected,
      String Function(T) describe, ValueChanged<T?> onChanged,
      {String hint = 'Read or create objects to select',
      bool numbered = true,
      String Function(T)? describeSelected}) {
    return SizedBox(
      width: double.infinity,
      child: InputDecorator(
        decoration: webControlInputDecoration(label: label),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            isExpanded: true,
            isDense: true,
            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                size: 18, color: WebExampleDesign.textMuted),
            style: const TextStyle(fontSize: 13, color: WebExampleDesign.text),
            value: values.contains(selected) ? selected : null,
            hint: Text(hint, maxLines: 2, overflow: TextOverflow.ellipsis),
            selectedItemBuilder: describeSelected == null
                ? null
                : (_) => [
                      for (final value in values)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Tooltip(
                            message: describe(value),
                            child: Text(describeSelected(value),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        )
                    ],
            items: [
              for (var index = 0; index < values.length; index++)
                DropdownMenuItem(
                    value: values[index],
                    child: Text(
                        numbered
                            ? '${index + 1}. ${describe(values[index])}'
                            : describe(values[index]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis))
            ],
            onChanged: _reader == null ||
                    !_document.isCurrent ||
                    _busy ||
                    _capabilityError != null
                ? null
                : onChanged,
          ),
        ),
      ),
    );
  }

  int? get _outlinePage {
    final value = _outline?.outline;
    final page = value?.destination?.pageIndex ??
        (switch (value?.action) {
          CPDFGoToAction(pageIndex: final page) => page,
          _ => null,
        });
    return page != null && page >= 0 && page < _pageCount ? page : null;
  }

  String _linkTarget(CPDFDocumentAnnotation value) {
    final action = (value.annotation as CPDFLinkAnnotation).action;
    return switch (action) {
      CPDFUriAction() => action.uri,
      CPDFGoToAction() => 'Page ${action.pageIndex + 1}',
      _ => 'Unavailable target',
    };
  }

  Future<String> _readOutlines() async {
    final values = await _document.getOutlines();
    _replaceOutlines(values);
    _outlinesRead = true;
    return 'Outlines: ${_outlines.length}. Select an entry to go to its page.';
  }

  void _replaceOutlines(List<CPDFOutline> values, {String? selectedLabel}) {
    _outlines.clear();
    _outline = null;
    void append(List<CPDFOutline> entries, String prefix) {
      for (var index = 0; index < entries.length; index++) {
        final entry = entries[index];
        final path = '$prefix${index + 1}';
        _outlines.add((
          label: '$path ${entry.title.isEmpty ? '(untitled)' : entry.title}',
          outline: entry
        ));
        append(entry.childList, '$path.');
      }
    }

    append(values, '');
    for (final entry in _outlines) {
      if (entry.label == selectedLabel) {
        _outline = entry;
        break;
      }
    }
  }

  Future<String> _query() async {
    if (widget.kind == WebDocumentBusinessKind.forms) {
      final fields = await _readForms();
      _fields
        ..clear()
        ..addAll(fields);
      _field = null;
      _formsRead = true;
      if (fields.isNotEmpty) {
        _selectField(fields.first);
      }
      return 'Fields: ${fields.length}. Select a field to inspect or edit.';
    }
    final values = await _document.annotations.getPage(_pageIndex);
    final selectedId = _note?.annotation.uuid;
    _notes.clear();
    _notes.addAll(
        values.where((value) => value.annotation is CPDFNoteAnnotation));
    final matches =
        _notes.where((value) => value.annotation.uuid == selectedId).toList();
    _note = matches.length == 1 ? matches.single : null;
    if (_note != null) {
      _noteContents.text = _note!.annotation.content;
    }
    _reply = null;
    _replies.clear();
    _actualReviewState = null;
    _actualMarkState = null;
    final shapeId = _shape?.annotation.uuid;
    _shapes.clear();
    _shapes.addAll(values.where((value) =>
        value.annotation is CPDFSquareAnnotation ||
        value.annotation is CPDFCircleAnnotation ||
        value.annotation is CPDFLineAnnotation ||
        value.annotation is CPDFInkAnnotation ||
        value.annotation is CPDFPolygonAnnotation ||
        value.annotation is CPDFLinkAnnotation ||
        value.annotation is CPDFMarkupAnnotation));
    final shapeMatches =
        _shapes.where((value) => value.annotation.uuid == shapeId).toList();
    _shape = shapeMatches.length == 1 ? shapeMatches.single : null;
    final freeTextId = _freeText?.annotation.uuid;
    _freeTexts.clear();
    _freeTexts.addAll(
        values.where((value) => value.annotation is CPDFFreeTextAnnotation));
    final textMatches = _freeTexts
        .where((value) => value.annotation.uuid == freeTextId)
        .toList();
    _freeText = textMatches.length == 1 ? textMatches.single : null;
    if (_freeText != null) {
      _freeTextContents.text = _freeText!.annotation.content;
    }
    return 'Page ${_pageIndex + 1} annotations: ${values.length}. Select an object to edit.\n\n${values.map(describeWebDocumentAnnotation).join('\n\n')}';
  }

  void _clearObjectHandles() {
    _formsRead = false;
    _actualReviewState = null;
    _actualMarkState = null;
    _fields.clear();
    _field = null;
    _note = null;
    _notes.clear();
    _reply = null;
    _replies.clear();
    _shapes.clear();
    _shape = null;
    _freeTexts.clear();
    _freeText = null;
  }

  Future<int> _annotationCount() async {
    var count = 0;
    for (var page = 0; page < await _reader!.getPageCount(); page++) {
      count += (await _document.annotations.getPage(page)).length;
    }
    return count;
  }

  Future<String> _importXfdfText(String text) async {
    final forms = widget.kind == WebDocumentBusinessKind.forms;
    final before = forms ? null : await _annotationCount();
    final session = _document;
    final revision = session.handleRevision;
    try {
      await session.xfdf.import(text, forms: forms);
    } finally {
      // Only dispatched imports invalidate handles; preflight keeps selection.
      if (!session.isCurrent || session.handleRevision != revision) {
        _clearObjectHandles();
        if (session.isCurrent) {
          try {
            await _query();
          } catch (_) {
            // Retain the original import error; stale selections stay cleared.
          }
        }
      }
    }
    final after = forms ? null : await _annotationCount();
    return forms
        ? 'SDK form import completed. Read fields again.'
        : 'SDK XFDF import completed. Annotation count before import: $before; after import: $after.\n'
            'Imports may append duplicate IDs. Query annotations and replies again.';
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final documentCurrent = _reader != null && _document.isCurrent;
    // Read SDK availability once per build and keep malformed data out of rendering.
    _availableOperations = const {};
    _capabilityError = null;
    if (documentCurrent) {
      try {
        _availableOperations = _document.operations;
      } catch (error) {
        _capabilityError = 'Document capabilities could not be read: $error';
      }
    }
    final canOperate = documentCurrent && _capabilityError == null;
    final scenario = kind.example;
    return WebExamplePage(
      title: scenario.title,
      child: WebExampleWorkspace(
        code: _usageCode,
        panelBuilder: (bounded) => WebExamplePanel(
          title: scenario.title,
          groupedControls: true,
          icon: switch (kind) {
            WebDocumentBusinessKind.annotations => Icons.edit_note_rounded,
            WebDocumentBusinessKind.forms => Icons.list_alt_rounded,
            WebDocumentBusinessKind.xfdf => Icons.swap_horiz_rounded,
            WebDocumentBusinessKind.outlines => Icons.account_tree_outlined,
          },
          description: scenario.description,
          sourcePath: kind == WebDocumentBusinessKind.annotations
              ? 'lib/examples/web/document_business/annotation_${_tools == _AnnotationTools.freeText ? 'free_text' : _tools.name}_controls.dart'
              : scenario.sourcePath,
          apis: kind == WebDocumentBusinessKind.annotations
              ? _taskApis
              : scenario.apis,
          bounded: bounded,
          feedback: WebOperationFeedbackView(
              feedback: WebOperationFeedback(
            phase: _capabilityError != null || _error != null
                ? WebOperationPhase.error
                : _busy
                    ? WebOperationPhase.running
                    : _reader == null
                        ? WebOperationPhase.idle
                        : WebOperationPhase.success,
            title: _busy
                ? 'Working'
                : _error != null || _capabilityError != null
                    ? 'Operation failed'
                    : 'Document status',
            message: _capabilityError ?? _error ?? _status,
          )),
          controls: _workflow([
            if (kind == WebDocumentBusinessKind.annotations)
              ..._pageControls(canOperate),
            ...switch (kind) {
              WebDocumentBusinessKind.annotations =>
                _annotationControls(canOperate),
              WebDocumentBusinessKind.forms => _formControls(canOperate),
              WebDocumentBusinessKind.xfdf => _xfdfControls(),
              WebDocumentBusinessKind.outlines => _outlineControls(canOperate),
            },
            if (kind != WebDocumentBusinessKind.outlines) ...[
              _heading('Keep a copy'),
              _button('Download PDF', () async {
                final bytes = await _document.exportPdf();
                await FilePicker.platform
                    .saveFile(fileName: 'edited-document.pdf', bytes: bytes);
                return 'PDF download requested. The current document stays open.';
              }, capability: CPDFDocumentOperation.exportPdf),
              _advanced('Advanced / Verification', [
                const Text(
                    'Optional checks for SDK integration. Editing does not require reopening the PDF.'),
                _button('Export and reopen', _reopen,
                    capability: CPDFDocumentOperation.exportPdf),
                _button('Check changes',
                    () async => 'Has changes: ${await _document.hasChanges()}',
                    capability: CPDFDocumentOperation.hasChanges),
              ]),
            ],
            if (_resultDetails != null)
              _details('Advanced / Operation details', _resultDetails!),
            if (_capabilityError != null)
              OutlinedButton(
                  onPressed: _busy ? null : () => setState(() {}),
                  child: const Text('Retry capability check')),
            if (!documentCurrent && _reader != null)
              const Text(
                  'Document unavailable. Reopen this example to recover.'),
          ]),
        ),
        viewer: WebExampleViewerSurface(
            child: CPDFReaderWidget(
          document: CPDFWebDocumentSource.url(kind ==
                  WebDocumentBusinessKind.forms
              ? Uri.base.resolve('assets/assets/m2_form_sample.pdf').toString()
              : WebExampleEnvironment.sampleDocumentUrl),
          configuration: WebExampleEnvironment.configuration(
              webFontUrl: 'compdfkit-fonts/'),
          onPageChanged: (page) {
            if (mounted && !_busy && page != _pageIndex) {
              setState(() {
                _pageIndex = page;
                if (kind == WebDocumentBusinessKind.annotations ||
                    kind == WebDocumentBusinessKind.xfdf) {
                  _clearObjectHandles();
                }
              });
              if (kind == WebDocumentBusinessKind.annotations) {
                unawaited(_run(_query));
              }
            }
          },
          onCreated: (controller) async {
            if (!mounted) {
              return;
            }
            setState(() {
              _web = controller;
              _reader = CPDFReaderController(CPDFWebReaderBackend(controller));
              _status = 'Reading page count...';
            });
            await _run(() async {
              _pageCount = await _reader!.getPageCount();
              if (kind == WebDocumentBusinessKind.forms ||
                  kind == WebDocumentBusinessKind.annotations) {
                return _query();
              }
              if (kind == WebDocumentBusinessKind.outlines) {
                return _readOutlines();
              }
              return 'Ready. Document APIs available.';
            });
          },
          onError: (error) {
            if (mounted) {
              setState(() => _error = error.toString());
            }
          },
        )),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_reader?.close());
    _fieldValue.dispose();
    _noteContents.dispose();
    _freeTextContents.dispose();
    _replyContents.dispose();
    _xfdfInput.dispose();
    super.dispose();
  }
}
