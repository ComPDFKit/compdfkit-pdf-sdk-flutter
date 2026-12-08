// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../../../app/web_example_design.dart';
import '../documents/web_document_catalog.dart';
import '../documents/web_document_info.dart';
import '../documents/web_pdf_file_picker.dart';
import '../web_viewer_session_controller.dart';
import '../widgets/web_control_components.dart';

enum _UrlDocumentMode { sample, customUrl }

enum _BytesDocumentMode { bundledSample, localFile }

Future<bool> _confirmDiscardChanges(BuildContext context) async {
  if (!context.mounted) {
    return false;
  }
  return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => PointerInterceptor(
                child: AlertDialog(
                  title: const Text('Discard unsaved changes?'),
                  content: const Text(
                      'Loading another document replaces this Viewer document. Save or export your changes first.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('Keep document')),
                    TextButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text('Discard and load')),
                  ],
                ),
              )) ??
      false;
}

class UrlDocumentControls extends StatefulWidget {
  const UrlDocumentControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  State<UrlDocumentControls> createState() => _UrlDocumentControlsState();
}

class _UrlDocumentControlsState extends State<UrlDocumentControls> {
  _UrlDocumentMode _mode = _UrlDocumentMode.sample;
  WebDocumentPreset _preset = webDocumentPresets.first;
  late final TextEditingController _urlController = TextEditingController(
    text: widget.session.sampleDocumentUrl,
  );

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_mode == _UrlDocumentMode.sample) {
      await widget.session.loadUrl(
        _preset.resolveUrl(Uri.base),
        displayName: _preset.title,
        confirmDiscard: () => _confirmDiscardChanges(context),
      );
      return;
    }
    await widget.session.loadUrl(_urlController.text,
        confirmDiscard: () => _confirmDiscardChanges(context));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        WebControlSection(
          title: 'Document source',
          description:
              'Switch between bundled URLs or a CORS-enabled public PDF.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SegmentedButton<_UrlDocumentMode>(
                key: const ValueKey<String>('url-document-mode-selector'),
                style: _documentSourceSegmentedButtonStyle(),
                segments: const <ButtonSegment<_UrlDocumentMode>>[
                  ButtonSegment<_UrlDocumentMode>(
                    value: _UrlDocumentMode.sample,
                    label: Text('Sample'),
                  ),
                  ButtonSegment<_UrlDocumentMode>(
                    value: _UrlDocumentMode.customUrl,
                    label: Text('Custom URL'),
                  ),
                ],
                selected: <_UrlDocumentMode>{_mode},
                showSelectedIcon: false,
                onSelectionChanged: widget.session.isBusy
                    ? null
                    : (selection) => setState(() => _mode = selection.first),
              ),
              const SizedBox(height: 14),
              if (_mode == _UrlDocumentMode.sample)
                _PresetSelector(
                  value: _preset,
                  enabled: !widget.session.isBusy,
                  onChanged: (preset) => setState(() => _preset = preset),
                )
              else
                TextField(
                  key: const ValueKey<String>('custom-document-url'),
                  controller: _urlController,
                  enabled: !widget.session.isBusy,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.go,
                  decoration: webControlInputDecoration(
                    label: 'Document URL',
                    hint: 'https://example.com/document.pdf',
                    prefixIcon: const Icon(Icons.link, size: 18),
                  ),
                  onSubmitted: widget.session.canRun ? (_) => _load() : null,
                ),
              const SizedBox(height: 14),
              WebCommandButton(
                label: _mode == _UrlDocumentMode.sample
                    ? 'Load sample document'
                    : 'Load URL',
                icon: Icons.link,
                primary: true,
                onPressed: widget.session.canRun ? _load : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _CurrentDocumentSummary(info: widget.session.currentDocument),
      ],
    );
  }
}

class BytesDocumentControls extends StatefulWidget {
  const BytesDocumentControls({
    super.key,
    required this.session,
    this.filePicker = const FilePickerWebPdfFilePicker(),
  });

  final WebViewerSessionController session;
  final WebPdfFilePicker filePicker;

  @override
  State<BytesDocumentControls> createState() => _BytesDocumentControlsState();
}

class _BytesDocumentControlsState extends State<BytesDocumentControls> {
  _BytesDocumentMode _mode = _BytesDocumentMode.bundledSample;
  WebDocumentPreset _preset = webDocumentPresets.first;
  WebPickedPdf? _pickedPdf;
  bool _choosingFile = false;
  bool _readingAsset = false;

  Future<void> _choosePdf() async {
    setState(() => _choosingFile = true);
    try {
      final picked = await widget.filePicker.pickPdf();
      if (picked != null && mounted) {
        setState(() => _pickedPdf = picked);
      }
    } catch (error) {
      widget.session.reportLocalError('Unable to select PDF', error);
    } finally {
      if (mounted) {
        setState(() => _choosingFile = false);
      }
    }
  }

  Future<void> _load() async {
    if (_mode == _BytesDocumentMode.localFile) {
      final picked = _pickedPdf;
      if (picked == null) {
        widget.session.reportLocalError(
          'Select a PDF first',
          'Choose a local PDF before loading bytes.',
        );
        return;
      }
      await widget.session.loadBytes(
        picked.bytes,
        fileName: picked.fileName,
        displayName: picked.fileName,
        confirmDiscard: () => _confirmDiscardChanges(context),
      );
      return;
    }

    setState(() => _readingAsset = true);
    try {
      final data = await rootBundle.load(_preset.assetPath);
      final bytes = Uint8List.view(
        data.buffer,
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await widget.session.loadBytes(
        bytes,
        fileName: _preset.fileName,
        displayName: _preset.title,
        confirmDiscard: () => _confirmDiscardChanges(context),
      );
    } catch (error) {
      widget.session.reportLocalError('Unable to read sample PDF', error);
    } finally {
      if (mounted) {
        setState(() => _readingAsset = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localFileReady = _pickedPdf != null;
    final canLoad = widget.session.canRun &&
        !_readingAsset &&
        !_choosingFile &&
        (_mode == _BytesDocumentMode.bundledSample || localFileReady);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        WebControlSection(
          title: 'Byte source',
          description:
              'Load a bundled asset or a PDF selected from this device.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SegmentedButton<_BytesDocumentMode>(
                key: const ValueKey<String>('bytes-document-mode-selector'),
                style: _documentSourceSegmentedButtonStyle(),
                segments: const <ButtonSegment<_BytesDocumentMode>>[
                  ButtonSegment<_BytesDocumentMode>(
                    value: _BytesDocumentMode.bundledSample,
                    label: Text('Sample'),
                  ),
                  ButtonSegment<_BytesDocumentMode>(
                    value: _BytesDocumentMode.localFile,
                    label: Text('Local PDF'),
                  ),
                ],
                selected: <_BytesDocumentMode>{_mode},
                showSelectedIcon: false,
                onSelectionChanged: widget.session.isBusy
                    ? null
                    : (selection) => setState(() => _mode = selection.first),
              ),
              const SizedBox(height: 14),
              if (_mode == _BytesDocumentMode.bundledSample)
                _PresetSelector(
                  value: _preset,
                  enabled: !widget.session.isBusy,
                  onChanged: (preset) => setState(() => _preset = preset),
                )
              else
                _LocalPdfSelector(
                  pickedPdf: _pickedPdf,
                  choosing: _choosingFile,
                  enabled: !widget.session.isBusy,
                  onChoose: _choosePdf,
                ),
              const SizedBox(height: 14),
              WebCommandButton(
                label: _readingAsset
                    ? 'Reading sample...'
                    : _mode == _BytesDocumentMode.bundledSample
                        ? 'Load sample as bytes'
                        : 'Load selected PDF',
                icon: Icons.memory,
                primary: true,
                onPressed: canLoad ? _load : null,
              ),
              if (_mode == _BytesDocumentMode.localFile) ...<Widget>[
                const SizedBox(height: 10),
                const Text(
                  'The complete file is held in browser memory while loading.',
                  style: TextStyle(fontSize: 11.5, height: 1.4),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        _CurrentDocumentSummary(info: widget.session.currentDocument),
      ],
    );
  }
}

class _PresetSelector extends StatelessWidget {
  const _PresetSelector({
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final WebDocumentPreset value;
  final bool enabled;
  final ValueChanged<WebDocumentPreset> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DropdownButtonFormField<WebDocumentPreset>(
          key: const ValueKey<String>('sample-document-selector'),
          initialValue: value,
          isExpanded: true,
          style: const TextStyle(
            color: WebExampleDesign.text,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
          decoration: webControlInputDecoration(label: 'Sample document'),
          items: webDocumentPresets
              .map(
                (preset) => DropdownMenuItem<WebDocumentPreset>(
                  value: preset,
                  child: Text(preset.title, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(growable: false),
          onChanged: enabled
              ? (preset) {
                  if (preset != null) {
                    onChanged(preset);
                  }
                }
              : null,
        ),
        const SizedBox(height: 7),
        Text(
          '${value.description} · ${value.sizeLabel}',
          style: const TextStyle(fontSize: 11.5, height: 1.4),
        ),
      ],
    );
  }
}

ButtonStyle _documentSourceSegmentedButtonStyle() {
  return ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
      return states.contains(WidgetState.selected)
          ? WebExampleDesign.primarySoft
          : WebExampleDesign.surface;
    }),
    foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
      return states.contains(WidgetState.selected)
          ? WebExampleDesign.primary
          : WebExampleDesign.textMuted;
    }),
    overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.pressed)) {
        return WebExampleDesign.primary.withValues(alpha: 0.16);
      }
      if (states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused)) {
        return WebExampleDesign.primary.withValues(alpha: 0.08);
      }
      return Colors.transparent;
    }),
    textStyle: const WidgetStatePropertyAll<TextStyle>(
      TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}

class _LocalPdfSelector extends StatelessWidget {
  const _LocalPdfSelector({
    required this.pickedPdf,
    required this.choosing,
    required this.enabled,
    required this.onChoose,
  });

  final WebPickedPdf? pickedPdf;
  final bool choosing;
  final bool enabled;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        OutlinedButton.icon(
          key: const ValueKey<String>('choose-local-pdf'),
          onPressed: enabled && !choosing ? onChoose : null,
          icon: const Icon(Icons.upload_file_outlined, size: 18),
          label: Text(choosing ? 'Choosing PDF...' : 'Choose PDF'),
        ),
        const SizedBox(height: 10),
        ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          leading: const Icon(Icons.description_outlined, size: 22),
          title: Text(pickedPdf?.fileName ?? 'No local PDF selected'),
          subtitle: pickedPdf == null
              ? const Text('PDF files only')
              : Text(_formatByteCount(pickedPdf!.bytes.length)),
        ),
      ],
    );
  }
}

class _CurrentDocumentSummary extends StatelessWidget {
  const _CurrentDocumentSummary({required this.info});

  final WebDocumentInfo info;

  @override
  Widget build(BuildContext context) {
    final detail = switch (info.sourceKind) {
      WebDocumentSourceKind.url => 'URL · ${info.url ?? ''}',
      WebDocumentSourceKind.bytes =>
        'Bytes · ${_formatByteCount(info.byteCount ?? 0)}',
    };
    return WebControlSection(
      title: 'Current document',
      child: ListTile(
        key: const ValueKey<String>('current-document-summary'),
        contentPadding: EdgeInsets.zero,
        dense: true,
        leading: const Icon(Icons.picture_as_pdf_outlined, size: 22),
        title: Text(
          info.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          detail,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

String _formatByteCount(int bytes) {
  if (bytes >= 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MiB';
  }
  if (bytes >= 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KiB';
  }
  return '$bytes bytes';
}
