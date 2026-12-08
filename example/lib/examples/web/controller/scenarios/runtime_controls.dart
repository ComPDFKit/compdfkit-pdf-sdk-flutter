// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../../../app/web_example_design.dart';
import '../web_viewer_session_controller.dart';
import '../widgets/web_control_components.dart';
import '../../web_example_runtime.dart';

class ViewerConfigurationControls extends StatefulWidget {
  const ViewerConfigurationControls({
    super.key,
    required this.session,
    this.runtimeOnly = false,
  });

  final WebViewerSessionController session;
  final bool runtimeOnly;

  @override
  State<ViewerConfigurationControls> createState() =>
      _ViewerConfigurationControlsState();
}

class _ViewerConfigurationControlsState
    extends State<ViewerConfigurationControls> {
  late bool _showToolbar = widget.session.showToolbar;
  late CPDFWebViewerTheme _theme = widget.session.theme;
  late CPDFWebLanguage _language =
      widget.session.initialLanguage ?? CPDFWebLanguage.en;
  late CPDFWebToolbarGroup _toolbarGroup =
      widget.session.initialToolbarGroup ?? CPDFWebToolbarGroup.view;
  late CPDFWebSidebar _sidebar =
      widget.session.initialSidebar ?? CPDFWebSidebar.thumbnails;
  late CPDFWebViewerTool _viewerTool =
      widget.session.initialViewerTool ?? CPDFWebViewerTool.textSelection;
  late bool _readOnly = widget.session.initialReadOnly ?? false;
  late CPDFWebSpreadMode _spread = widget.session.spreadMode;
  late CPDFWebScrollMode _scroll = widget.session.scrollMode;
  late int _timeout = widget.session.timeoutSeconds;
  late bool _keepWorker = widget.session.keepWorkerOnDispose;
  late final TextEditingController _assetController = TextEditingController(
    text: widget.session.assetBaseUrl,
  );

  @override
  void dispose() {
    _assetController.dispose();
    super.dispose();
  }

  void _apply() {
    widget.session.applyConfiguration(
      showToolbar: _showToolbar,
      theme: _theme,
      timeoutSeconds: _timeout,
      assetBaseUrl: _assetController.text,
      initialSpreadMode: _spread,
      initialScrollMode: _scroll,
      initialLanguage: _language,
      initialReadOnly: _readOnly,
      initialToolbarGroup: _toolbarGroup,
      initialSidebar: _sidebar,
      initialViewerTool: _viewerTool,
      keepWorkerOnDispose: _keepWorker,
    );
  }

  @override
  Widget build(BuildContext context) {
    return WebControlSection(
      title: 'Configuration draft',
      description: 'Changes are applied together and recreate WebViewer once.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (!widget.runtimeOnly) ...[
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Show Viewer toolbar'),
              value: _showToolbar,
              onChanged: widget.session.isBusy
                  ? null
                  : (value) => setState(() => _showToolbar = value),
            ),
            const SizedBox(height: 8),
            SegmentedButton<CPDFWebViewerTheme>(
              segments: const <ButtonSegment<CPDFWebViewerTheme>>[
                ButtonSegment<CPDFWebViewerTheme>(
                  value: CPDFWebViewerTheme.light,
                  icon: Icon(Icons.light_mode_outlined, size: 17),
                  label: Text('Light'),
                ),
                ButtonSegment<CPDFWebViewerTheme>(
                  value: CPDFWebViewerTheme.dark,
                  icon: Icon(Icons.dark_mode_outlined, size: 17),
                  label: Text('Dark'),
                ),
              ],
              selected: <CPDFWebViewerTheme>{_theme},
              onSelectionChanged: widget.session.isBusy
                  ? null
                  : (selection) => setState(() => _theme = selection.first),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<CPDFWebSpreadMode>(
              initialValue: _spread,
              decoration:
                  webControlInputDecoration(label: 'Initial page spread'),
              items: CPDFWebSpreadMode.values
                  .map((value) =>
                      DropdownMenuItem(value: value, child: Text(value.name)))
                  .toList(growable: false),
              onChanged: widget.session.isBusy
                  ? null
                  : (value) => setState(() => _spread = value!),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<CPDFWebScrollMode>(
              initialValue: _scroll,
              decoration: webControlInputDecoration(label: 'Initial scrolling'),
              items: CPDFWebScrollMode.values
                  .map((value) =>
                      DropdownMenuItem(value: value, child: Text(value.name)))
                  .toList(growable: false),
              onChanged: widget.session.isBusy
                  ? null
                  : (value) => setState(() => _scroll = value!),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<CPDFWebLanguage>(
              initialValue: _language,
              decoration: webControlInputDecoration(label: 'Initial language'),
              items: CPDFWebLanguage.values
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.label),
                      ))
                  .toList(growable: false),
              onChanged: widget.session.isBusy
                  ? null
                  : (value) => setState(() => _language = value!),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<CPDFWebToolbarGroup>(
              initialValue: _toolbarGroup,
              decoration:
                  webControlInputDecoration(label: 'Initial toolbar group'),
              items: CPDFWebToolbarGroup.values
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.label),
                      ))
                  .toList(growable: false),
              onChanged: widget.session.isBusy
                  ? null
                  : (value) => setState(() => _toolbarGroup = value!),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<CPDFWebSidebar>(
              initialValue: _sidebar,
              decoration: webControlInputDecoration(label: 'Initial sidebar'),
              items: CPDFWebSidebar.values
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.name),
                      ))
                  .toList(growable: false),
              onChanged: widget.session.isBusy
                  ? null
                  : (value) => setState(() => _sidebar = value!),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<CPDFWebViewerTool>(
              initialValue: _viewerTool,
              decoration:
                  webControlInputDecoration(label: 'Initial Viewer tool'),
              items: CPDFWebViewerTool.values
                  .take(3)
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.name),
                      ))
                  .toList(growable: false),
              onChanged: widget.session.isBusy
                  ? null
                  : (value) => setState(() => _viewerTool = value!),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Initial read-only mode'),
              value: _readOnly,
              onChanged: widget.session.isBusy
                  ? null
                  : (value) => setState(() => _readOnly = value),
            ),
          ],
          if (widget.runtimeOnly) ...[
            TextField(
              controller: _assetController,
              decoration: webControlInputDecoration(
                label: 'Asset base URL',
                hint: 'compdfkit-webviewer',
                prefixIcon: const Icon(Icons.folder_outlined, size: 18),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _timeout,
              decoration: webControlInputDecoration(label: 'Load timeout'),
              items: const <DropdownMenuItem<int>>[
                DropdownMenuItem(value: 15, child: Text('15 seconds')),
                DropdownMenuItem(value: 45, child: Text('45 seconds')),
                DropdownMenuItem(value: 90, child: Text('90 seconds')),
              ],
              onChanged: widget.session.isBusy
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => _timeout = value);
                      }
                    },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Keep PDF worker after dispose'),
              subtitle: const Text(
                  'WebViewer 3.0.0 keeps the worker alive so the next Viewer '
                  'skips start-up.'),
              value: _keepWorker,
              onChanged: widget.session.isBusy
                  ? null
                  : (value) => setState(() => _keepWorker = value),
            ),
          ],
          const SizedBox(height: 16),
          WebCommandButton(
            label: 'Apply configuration',
            icon: Icons.refresh,
            primary: true,
            onPressed: widget.session.isBusy ? null : _apply,
          ),
        ],
      ),
    );
  }
}

class RuntimeConfigurationControls extends StatelessWidget {
  const RuntimeConfigurationControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('License source'),
            subtitle: Text(session.widgetLicense == null
                ? 'Global initialization'
                : 'Widget override'),
            children: [LicenseSourceControls(session: session)],
          ),
          const SizedBox(height: 24),
          WebControlSection(
            title: 'License bootstrap',
            description:
                'The demo reads COMPDFKIT_WEB_LICENSE from --dart-define before creating the Viewer.',
            child: WebCommandButton(
              label: 'Check initialized license',
              icon: Icons.verified_outlined,
              onPressed: session.isBusy
                  ? null
                  : () {
                      try {
                        ComPDFKitWeb.requireLicense();
                        session.reportLocalStatus(
                          'License check',
                          'License is initialized and ready.',
                        );
                      } catch (error) {
                        session.reportLocalError('License check', error);
                      }
                    },
            ),
          ),
          const SizedBox(height: 12),
          ViewerConfigurationControls(session: session, runtimeOnly: true),
        ],
      );
}

class LicenseSourceControls extends StatelessWidget {
  const LicenseSourceControls({super.key, required this.session});
  final WebViewerSessionController session;
  static const widgetLicense =
      String.fromEnvironment('COMPDFKIT_WEB_WIDGET_LICENSE');

  Future<bool> _confirm(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => PointerInterceptor(
            child: AlertDialog(
          title: const Text('Discard unsaved changes?'),
          content: const Text(
              'Changing the license source recreates the Viewer and opens the default document.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep document')),
            TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Discard and recreate')),
          ],
        )),
      ) ??
      false;

  @override
  Widget build(BuildContext context) => WebControlSection(
        title: 'License source',
        description:
            'A source change recreates the Viewer. License values are never shown here.',
        child: Column(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                  'Current source: ${session.widgetLicense == null ? 'Global initialization' : 'Widget override'}'),
              const Text(
                  'Configure COMPDFKIT_WEB_WIDGET_LICENSE in your local --dart-define-from-file to enable Widget override.'),
              OutlinedButton(
                  onPressed: session.canChangeLicenseSource &&
                          widgetLicense.trim().isNotEmpty
                      ? () => session.applyWidgetLicense(
                          widgetLicense, () => _confirm(context))
                      : null,
                  child: const Text('Apply Widget override')),
              OutlinedButton(
                  onPressed: session.canChangeLicenseSource &&
                          compdfkitWebExampleLicense.trim().isNotEmpty
                      ? () => session.applyWidgetLicense(
                          null, () => _confirm(context))
                      : null,
                  child: const Text('Apply global initialization')),
            ]),
      );
}

class LifecycleControls extends StatelessWidget {
  const LifecycleControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        WebControlSection(
          title: 'Viewer lifecycle',
          description:
              'Recreate the Viewer and inspect callback order. CPDFReaderWidget owns controller creation and disposal; do not dispose its controller manually.',
          child: Row(
            children: <Widget>[
              Expanded(
                child: WebCommandButton(
                  label: 'Recreate',
                  icon: Icons.refresh,
                  primary: true,
                  onPressed: session.isBusy ? null : session.recreate,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: 'Clear event log',
                onPressed: session.events.isEmpty ? null : session.clearEvents,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Recent events',
          style: TextStyle(
            color: WebExampleDesign.text,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        if (session.events.isEmpty)
          const Text(
            'No lifecycle events yet.',
            style: TextStyle(color: WebExampleDesign.textMuted, fontSize: 12),
          )
        else
          ...session.events.take(8).map(
                (event) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Icon(
                          Icons.circle,
                          size: 7,
                          color: WebExampleDesign.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              event.name,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              event.details,
                              style: const TextStyle(
                                color: WebExampleDesign.textMuted,
                                fontSize: 11.5,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _formatTime(event.occurredAt),
                        style: const TextStyle(
                          color: WebExampleDesign.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(time.hour)}:${twoDigits(time.minute)}:${twoDigits(time.second)}';
  }
}
