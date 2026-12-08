// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _XfdfControls on _WebDocumentBusinessExampleState {
  List<Widget> _xfdfControls() => [
        _heading('Annotation data'),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Export')),
            ButtonSegment(value: true, label: Text('Import')),
          ],
          selected: {_importingXfdf},
          onSelectionChanged: _busy
              ? null
              : (value) => _updateUi(() => _importingXfdf = value.single),
        ),
        if (!_importingXfdf) ...[
          _heading('Export annotations',
              'Exports annotation data from the whole document.'),
          _button('Export XFDF', () async {
            _xfdf = await _document.xfdf.export(forms: false);
            return 'Annotation XFDF exported.';
          },
              primary: true,
              capability: CPDFDocumentOperation.exportAnnotationXfdf),
          if (_xfdf != null) ..._xfdfPreview(),
          _advanced('Add sample data', [
            _contentsInput('Note contents', _noteContents),
            _button('Create note', _create,
                capability: CPDFDocumentOperation.createNote),
          ]),
        ] else ...[
          _heading('Import annotations',
              'Choose a file or paste XFDF text. Existing annotations may be merged or duplicated.'),
          _button('Choose XFDF file', () async {
            final result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['xfdf', 'xml'],
                withData: true);
            if (result == null) {
              return 'File selection cancelled.';
            }
            final bytes = result.files.single.bytes;
            if (bytes == null) {
              throw StateError('The selected file has no readable data.');
            }
            _xfdfInput.text = utf8.decode(bytes);
            return 'Loaded XFDF text. Review it, then import.';
          }),
          if (_xfdf != null)
            _button('Use exported XFDF', () async {
              _xfdfInput.text = _xfdf!;
              return 'Exported text copied into the import editor.';
            }),
          TextField(
            controller: _xfdfInput,
            enabled: !_busy,
            minLines: 4,
            maxLines: 8,
            decoration: webControlInputDecoration(label: 'XFDF text'),
            style: const TextStyle(fontSize: 12, height: 1.5),
            onChanged: (_) => _updateUi(() {}),
          ),
          _button('Import XFDF', () => _importXfdfText(_xfdfInput.text),
              primary: true,
              enabled: _xfdfInput.text.trim().isNotEmpty,
              disabledReason: 'Choose a file or paste XFDF text first.',
              capability: CPDFDocumentOperation.importAnnotationXfdf),
          const Text(
              'Object lists refresh after import. If import fails after starting, inspect the document before retrying.'),
          _advanced('Advanced / Error example', [
            const Text('This intentionally submits an unsupported element.'),
            _button(
                'Import unknown sample',
                () => _importXfdfText(
                    '<xfdf xmlns="http://ns.adobe.com/xfdf/"><annots>'
                    '<m2-unsupported page="$_pageIndex" name="m2-unknown-${++_annotationSequence}" '
                    'rect="80,100,104,124"/></annots></xfdf>'),
                capability: CPDFDocumentOperation.importAnnotationXfdf),
          ]),
        ],
      ];

  List<Widget> _xfdfPreview() => [
        _property('XFDF data', '${_xfdf!.length} characters'),
        _details('View XFDF', _xfdf!),
        OutlinedButton.icon(
            icon: const Icon(Icons.copy_outlined, size: 18),
            label: const Text('Copy XFDF'),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _xfdf!));
              _updateUi(() => _status = 'XFDF copied.');
            }),
      ];
}
