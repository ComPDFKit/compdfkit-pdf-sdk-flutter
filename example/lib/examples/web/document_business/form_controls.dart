// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _FormControls on _WebDocumentBusinessExampleState {
  Future<List<CPDFDocumentForm>> _readForms() async {
    final fields = <CPDFDocumentForm>[];
    for (var page = 0; page < await _reader!.getPageCount(); page++) {
      fields.addAll(await _document.forms.getPage(page));
    }
    return fields;
  }

  void _selectField(CPDFDocumentForm? field) {
    _updateUi(() {
      _field = field;
      final value = field?.value;
      _fieldValue.text = switch (value) {
        CPDFDocumentTextValue(:final text) => text,
        _ => '',
      };
      _checkedValue = value is CPDFDocumentCheckValue ? value.checked : null;
      _choiceIndex = value is CPDFDocumentChoiceValue ? value.index : null;
    });
  }

  List<CPDFWidgetItem> get _fieldOptions => switch (_field?.widget) {
        CPDFComboBoxWidget(:final options) ||
        CPDFListBoxWidget(:final options) =>
          options ?? const [],
        _ => const [],
      };

  Future<String> _writeField() async {
    final field = _field!;
    final input = _fieldValue.text;
    final CPDFDocumentFormValue value;
    switch (field.widget.type) {
      case CPDFFormType.textField:
        value = CPDFDocumentFormValue.text(input);
      case CPDFFormType.checkBox:
      case CPDFFormType.radioButton:
        if (_checkedValue == null) {
          throw ArgumentError('Choose a checked value.');
        }
        value = CPDFDocumentFormValue.checked(_checkedValue!);
      case CPDFFormType.comboBox:
      case CPDFFormType.listBox:
        final index = _choiceIndex;
        if (index == null) {
          throw ArgumentError('Choose an option.');
        }
        value = CPDFDocumentFormValue.selection(index);
      default:
        throw UnsupportedError('This field type has no editable value.');
    }
    final updated = await _document.forms.updateValue(field, value);
    final index = _fields.indexOf(field);
    if (index >= 0) {
      _fields[index] = updated;
    }
    _field = updated;
    return 'Field value updated in the current document.\n'
        '${describeWebDocumentForm(updated)}';
  }

  List<Widget> _formControls(bool canOperate) => [
        _heading('Fields', 'Choose a field, edit its value and apply.'),
        _button('Refresh fields', _query,
            capability: CPDFDocumentOperation.readForms),
        if (!_formsRead)
          const Text('Fields not loaded.')
        else if (_fields.isEmpty)
          const Text('This document has no form fields.')
        else ...[
          _objectList('Fields (${_fields.length})', [
            for (final field in _fields)
              ListTile(
                  dense: true,
                  selected: identical(_field, field),
                  selectedTileColor: WebExampleDesign.primarySoft,
                  title: Text(
                      field.widget.title.isEmpty
                          ? 'Unnamed field'
                          : field.widget.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  subtitle: Text('Page ${field.widget.page + 1}'),
                  onTap: canOperate && !_busy
                      ? () => unawaited(_run(() async {
                            await _reader!
                                .setCurrentPageIndex(field.widget.page);
                            _pageIndex = field.widget.page;
                            _selectField(field);
                            return 'Selected ${field.widget.title.isEmpty ? 'unnamed field' : field.widget.title} on page ${field.widget.page + 1}.';
                          }))
                      : null),
          ]),
          if (_field == null)
            const Text(
                'Select a field above to enable compatible editing controls.'),
        ],
        if (_field != null) ...[
          _heading('Selected field'),
          Text(_field!.widget.title,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          if (_field!.isReadOnly == true)
            const Text('This field is read-only.'),
          if (_field!.widget is CPDFCheckBoxWidget ||
              _field!.widget is CPDFRadioButtonWidget)
            _selector<bool>(
                'New checked value',
                const [false, true],
                _checkedValue,
                (v) => v ? 'Checked' : 'Unchecked',
                (v) => _updateUi(() => _checkedValue = v),
                numbered: false,
                hint: 'Choose checked or unchecked')
          else if (_field!.widget is CPDFComboBoxWidget ||
              _field!.widget is CPDFListBoxWidget)
            _selector<int>(
                'New option',
                List.generate(_fieldOptions.length, (i) => i),
                _choiceIndex,
                (i) => _fieldOptions[i].text,
                (v) => _updateUi(() => _choiceIndex = v),
                numbered: false,
                hint: 'Choose an option')
          else if (_field!.widget is CPDFTextWidget)
            _contentsInput('Text value', _fieldValue,
                enabled: _field!.isReadOnly != true)
          else
            const Text(
                'This field type has no editable value in this example.'),
          if ([
            CPDFFormType.textField,
            CPDFFormType.checkBox,
            CPDFFormType.radioButton,
            CPDFFormType.comboBox,
            CPDFFormType.listBox
          ].contains(_field!.widget.type))
            _button('Update field value', _writeField,
                enabled: _field!.isReadOnly != true &&
                    (![CPDFFormType.checkBox, CPDFFormType.radioButton]
                            .contains(_field!.widget.type) ||
                        _checkedValue != null) &&
                    (![CPDFFormType.comboBox, CPDFFormType.listBox]
                            .contains(_field!.widget.type) ||
                        _choiceIndex != null),
                disabledReason: _field!.isReadOnly == true
                    ? 'This field is read-only.'
                    : 'Enter or choose a value first.',
                capability: CPDFDocumentOperation.updateFormValue),
          _details('Field details & validation',
              '${describeWebDocumentForm(_field!)}\nRequired, length and group validation belong to the host application.'),
        ],
        _advanced('Advanced / Form data', [
          _button('Open choice field sample', () async {
            if (await _document.hasChanges()) {
              return 'This document has changes. Keep this session open, or reopen the example to use another sample.';
            }
            _clearObjectHandles();
            _xfdf = null;
            await _web!.loadDocument(CPDFWebDocumentSource.url(Uri.base
                .resolve('assets/assets/m2_choice_values.pdf')
                .toString()));
            _pageIndex = 0;
            _pageCount = await _reader!.getPageCount();
            return _query();
          }, capability: CPDFDocumentOperation.readForms),
          _button('Export XFDF', () async {
            _xfdf = await _document.xfdf.export(forms: true);
            return 'Exported ${_xfdf!.length} XFDF characters.';
          }, capability: CPDFDocumentOperation.exportFormXfdf),
          if (_xfdf != null) ..._xfdfPreview(),
          const Text(
              'Form XFDF import is unavailable in this runtime. Multi-select XFDF values are not verified across platforms.'),
        ]),
      ];
}
