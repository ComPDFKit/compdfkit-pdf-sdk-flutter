// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

/// A reusable search dialog displayed above the WebViewer platform view.
///
/// [PointerInterceptor] prevents the underlying WebViewer iframe from
/// consuming pointer events intended for this Flutter dialog.
class WebViewerSearchDialog extends StatefulWidget {
  const WebViewerSearchDialog({super.key});

  /// Displays the dialog and returns a trimmed, non-empty search query.
  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const WebViewerSearchDialog(),
    );
  }

  @override
  State<WebViewerSearchDialog> createState() => _WebViewerSearchDialogState();
}

class _WebViewerSearchDialogState extends State<WebViewerSearchDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _canSubmit = false;

  void _handleQueryChanged(String value) {
    final canSubmit = value.trim().isNotEmpty;
    if (canSubmit != _canSubmit) {
      setState(() {
        _canSubmit = canSubmit;
      });
    }
  }

  void _submit() {
    final query = _controller.text.trim();
    if (query.isNotEmpty) {
      Navigator.of(context).pop(query);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PointerInterceptor(
      child: AlertDialog(
        title: const Text('Search PDF'),
        content: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(hintText: 'Search text'),
          onChanged: _handleQueryChanged,
          onSubmitted: (_) => _submit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _canSubmit ? _submit : null,
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }
}
