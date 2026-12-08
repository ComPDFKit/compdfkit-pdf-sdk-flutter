// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:flutter/material.dart';

import '../../app/web_example_design.dart';
import '../../constants/asset_paths.dart';
import 'web_example_runtime.dart';

/// Runnable Web-only ComPDFKit WebViewer example.
class WebViewerExample extends StatefulWidget {
  const WebViewerExample({super.key});

  @override
  State<WebViewerExample> createState() => _WebViewerExampleState();
}

class _WebViewerExampleState extends State<WebViewerExample> {
  Object? _error;

  String _formatError(Object error) {
    if (error is CPDFWebViewerException) {
      return '[${error.code.name}/${error.stage.name}] ${error.message}';
    }
    return error.toString();
  }

  void _showError(Object error) {
    if (!mounted) {
      return;
    }
    setState(() {
      _error = error;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('WebViewer error: ${_formatError(error)}')),
    );
  }

  @override
  void initState() {
    super.initState();
    if (compdfkitWebExampleLicense.isNotEmpty) {
      ComPDFKitWeb.initialize(compdfkitWebExampleLicense);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (compdfkitWebExampleLicense.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: SelectableText(
              'A Web license is required. Start the example with '
              '--dart-define-from-file=<your local JSON file> containing '
              'COMPDFKIT_WEB_LICENSE. Never commit the license file.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final documentUrl =
        Uri.base.resolve('assets/${AppAssets.pdfDocument}').toString();
    return Scaffold(
      backgroundColor: WebExampleDesign.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            const _ViewerContextHeader(),
            Expanded(
              child: CPDFReaderWidget(
                document: CPDFWebDocumentSource.url(documentUrl),
                configuration: CPDFWebViewerConfiguration(
                  assetBaseUrl: compdfkitWebAssetBaseUrl.isEmpty
                      ? 'compdfkit-webviewer'
                      : compdfkitWebAssetBaseUrl,
                ),
                onCreated: (_) {},
                onError: _showError,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _error == null
          ? null
          : Material(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  'WebViewer error: ${_formatError(_error!)}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
    );
  }
}

class _ViewerContextHeader extends StatelessWidget {
  const _ViewerContextHeader();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WebExampleDesign.surface,
      child: Container(
        height: 56,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: WebExampleDesign.border)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: <Widget>[
              IconButton(
                tooltip: 'Back to examples',
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back, size: 18),
                color: WebExampleDesign.textMuted,
              ),
              const SizedBox(width: 8),
              const Text(
                'Basic Viewer',
                style: TextStyle(
                  color: WebExampleDesign.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
