// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

part of '../document_business_example.dart';

extension _BusinessComponents on _WebDocumentBusinessExampleState {
  Widget _advanced(String title, List<Widget> children) => ExpansionTile(
      title: Text(title,
          style:
              const TextStyle(fontSize: 12, color: WebExampleDesign.textMuted)),
      tilePadding: EdgeInsets.zero,
      children: [_workflow(children)]);
  CPDFDocumentAnnotation? get _selectedAnnotation => switch (_tools) {
        _AnnotationTools.notes || _AnnotationTools.replies => _note,
        _AnnotationTools.freeText => _freeText,
        _ => _shape,
      };

  Widget _workflow(List<Widget> children) {
    final groups = <Widget>[];
    WebPanelSectionHeading? heading;
    var contents = <Widget>[];
    void flush() {
      if (contents.isNotEmpty) {
        groups.add(heading == null
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (var i = 0; i < contents.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  contents[i],
                ]
              ])
            : WebPanelSection(heading: heading, children: contents));
      }
      contents = <Widget>[];
    }

    for (final child in children) {
      if (child is WebPanelSectionHeading) {
        flush();
        heading = child;
      } else {
        contents.add(child);
      }
    }
    flush();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < groups.length; i++) ...[
        if (i > 0) const SizedBox(height: 12),
        groups[i],
      ],
    ]);
  }

  Widget _heading(String title, [String? description]) =>
      WebPanelSectionHeading(title: title, description: description);

  Widget _property(String name, String value) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
            width: 72,
            child: Text(name,
                style: const TextStyle(
                    color: WebExampleDesign.textMuted,
                    fontSize: 12,
                    height: 1.5))),
        const SizedBox(width: 8),
        Expanded(
            child: SelectableText(value,
                style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: WebExampleDesign.text))),
      ]);

  Widget _details(String title, String value, {bool expanded = false}) =>
      ExpansionTile(
        key: ValueKey(
            'details-$title-${_selectedAnnotation?.annotation.uuid ?? _field?.widget.title ?? ''}'),
        initiallyExpanded: expanded,
        tilePadding: EdgeInsets.zero,
        dense: true,
        visualDensity: VisualDensity.compact,
        iconColor: WebExampleDesign.textMuted,
        collapsedIconColor: WebExampleDesign.textMuted,
        title: Text(title,
            style: const TextStyle(
                fontSize: 12, color: WebExampleDesign.textMuted)),
        children: [
          Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 240),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: WebExampleDesign.surfaceMuted,
                  borderRadius: BorderRadius.circular(6)),
              child: SingleChildScrollView(
                  child: SelectableText(value,
                      style: const TextStyle(fontSize: 12, height: 1.5))))
        ],
      );

  Widget _objectList(String title, List<Widget> items) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: WebExampleDesign.textMuted)),
          const SizedBox(height: 8),
          Container(
              constraints: const BoxConstraints(maxHeight: 240),
              decoration: BoxDecoration(
                  border: Border.all(color: WebExampleDesign.border),
                  borderRadius: BorderRadius.circular(6)),
              clipBehavior: Clip.antiAlias,
              child: ListTileTheme(
                  data: const ListTileThemeData(
                      minTileHeight: 48,
                      horizontalTitleGap: 8,
                      titleTextStyle: TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: WebExampleDesign.text),
                      subtitleTextStyle: TextStyle(
                          fontSize: 11.5,
                          height: 1.4,
                          color: WebExampleDesign.textMuted)),
                  child: SingleChildScrollView(
                      child: Column(children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0)
                        const Divider(
                            height: 1, color: WebExampleDesign.border),
                      items[i],
                    ],
                  ])))),
        ],
      );

  List<Widget> _pageControls(bool canOperate) => [
        _heading('Document'),
        DropdownButtonFormField<int>(
          key: ValueKey((_pageCount, _pageIndex)),
          initialValue: _pageCount == 0 ? null : _pageIndex,
          decoration: webControlInputDecoration(label: 'Annotation page'),
          style: const TextStyle(fontSize: 13, color: WebExampleDesign.text),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              size: 18, color: WebExampleDesign.textMuted),
          isExpanded: true,
          items: [
            for (var page = 0; page < _pageCount; page++)
              DropdownMenuItem(value: page, child: Text('Page ${page + 1}'))
          ],
          onChanged: !canOperate || _busy
              ? null
              : (page) {
                  if (page == null || page == _pageIndex) {
                    return;
                  }
                  unawaited(_run(() async {
                    await _reader!.setCurrentPageIndex(page);
                    _pageIndex = page;
                    _clearObjectHandles();
                    return _query();
                  }));
                },
        ),
        if (widget.kind == WebDocumentBusinessKind.xfdf)
          _button('Read annotations', _query,
              capability: CPDFDocumentOperation.readAnnotations),
      ];
}
