// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:flutter/material.dart';

import '../../../../app/web_example_design.dart';
import '../web_viewer_api.dart';
import '../web_viewer_session_controller.dart';
import '../widgets/web_control_components.dart';

class RuntimeViewerSettingsControls extends StatefulWidget {
  const RuntimeViewerSettingsControls({super.key, required this.session});
  final WebViewerSessionController session;

  @override
  State<RuntimeViewerSettingsControls> createState() => _RuntimeSettingsState();
}

class _RuntimeSettingsState extends State<RuntimeViewerSettingsControls> {
  CPDFWebLanguage _language = CPDFWebLanguage.en;
  CPDFWebToolbarGroup _group = CPDFWebToolbarGroup.view;
  CPDFWebSidebar _sidebar = CPDFWebSidebar.thumbnails;
  bool? _readOnly;
  bool? _sidebarOpen;
  bool _readCommandCompleted = false;
  bool _panelCommandCompleted = false;
  String _lastLanguage = 'Not set';
  String _lastGroup = 'Not set';
  bool _initialReadScheduled = false;

  @override
  void initState() {
    super.initState();
    _scheduleInitialRead();
  }

  @override
  void didUpdateWidget(covariant RuntimeViewerSettingsControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleInitialRead();
  }

  void _scheduleInitialRead() {
    if (!_initialReadScheduled && widget.session.canRun) {
      _initialReadScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.session.canRun) {
          _read();
        } else {
          _initialReadScheduled = false;
        }
      });
    }
  }

  Future<void> _read({bool? value}) async {
    setState(() {
      _readOnly = null;
      _readCommandCompleted = false;
    });
    bool? actual;
    final ok =
        await widget.session.runDemoOperation('Read-only mode', (api) async {
      if (value != null) {
        await api.setReadOnly(value);
        if (mounted) {
          setState(() => _readCommandCompleted = true);
        }
      }
      actual = await api.isReadOnly();
      return 'SDK read-only state: $actual';
    });
    if (mounted && ok) {
      setState(() => _readOnly = actual);
    }
  }

  Future<void> _panel({bool? open}) async {
    final target = _sidebar;
    setState(() {
      _sidebarOpen = null;
      _panelCommandCompleted = false;
    });
    bool? actual;
    final ok =
        await widget.session.runDemoOperation('Sidebar state', (api) async {
      if (open == true) {
        await api.showSidebar(target);
      } else if (open == false) {
        await api.hideSidebar(target);
      }
      if (open != null && mounted) {
        setState(() => _panelCommandCompleted = true);
      }
      actual = await api.isSidebarOpen(target);
      return 'Containing panel open: $actual (not the active tab).';
    });
    if (mounted && ok && target == _sidebar) {
      setState(() => _sidebarOpen = actual);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.session.canRun;
    return WebControlSection(
      title: 'Runtime Viewer settings',
      description:
          'Apply changes to this Viewer without recreating it. State reads can fail after a successful command; refresh unknown states.',
      child: Column(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SettingsHeading('Language'),
            DropdownButtonFormField<CPDFWebLanguage>(
              initialValue: _language,
              isExpanded: true,
              decoration: webControlInputDecoration(label: 'Language'),
              items: CPDFWebLanguage.values
                  .map((v) => DropdownMenuItem(value: v, child: Text(v.label)))
                  .toList(),
              onChanged: enabled ? (v) => setState(() => _language = v!) : null,
            ),
            OutlinedButton(
                onPressed: enabled
                    ? () async {
                        final value = _language;
                        final ok = await widget.session
                            .runDemoOperation('Set language', (api) async {
                          await api.setLanguage(value);
                          return 'Language command completed: ${value.label}';
                        });
                        if (mounted && ok) {
                          setState(() => _lastLanguage = value.label);
                        }
                      }
                    : null,
                child: const Text('Apply language')),
            Text('Last successful language: $_lastLanguage'),
            const SizedBox(height: 8),
            const _SettingsHeading('Toolbar'),
            DropdownButtonFormField<CPDFWebToolbarGroup>(
              initialValue: _group,
              isExpanded: true,
              decoration: webControlInputDecoration(label: 'Toolbar group'),
              items: CPDFWebToolbarGroup.values
                  .map((v) => DropdownMenuItem(value: v, child: Text(v.label)))
                  .toList(),
              onChanged: enabled ? (v) => setState(() => _group = v!) : null,
            ),
            OutlinedButton(
                onPressed: enabled
                    ? () async {
                        final value = _group;
                        final ok = await widget.session
                            .runDemoOperation('Set toolbar group', (api) async {
                          await api.setToolbarGroup(value);
                          return 'Toolbar command completed: ${value.label}';
                        });
                        if (mounted && ok) {
                          setState(() => _lastGroup = value.label);
                        }
                      }
                    : null,
                child: const Text('Apply toolbar group')),
            Text('Last successful toolbar group: $_lastGroup'),
            const SizedBox(height: 8),
            const _SettingsHeading('Document interaction'),
            SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Read-only mode'),
                subtitle: Text(
                    'SDK state: ${_readOnly ?? 'Unknown'}. Disabling does not change PDF permissions.'),
                value: _readOnly ?? false,
                onChanged: enabled ? (v) => _read(value: v) : null),
            OutlinedButton(
                onPressed: enabled ? () => _read() : null,
                child: const Text('Refresh read-only state')),
            if (enabled && _readOnly == null && _readCommandCompleted)
              const Text('Setting sent; state read failed. Refresh to retry.'),
            const SizedBox(height: 8),
            const _SettingsHeading('Sidebar'),
            DropdownButtonFormField<CPDFWebSidebar>(
              initialValue: _sidebar,
              isExpanded: true,
              decoration: webControlInputDecoration(label: 'Sidebar'),
              items: CPDFWebSidebar.values
                  .map((v) => DropdownMenuItem(value: v, child: Text(v.label)))
                  .toList(),
              onChanged: enabled
                  ? (v) => setState(() {
                        _sidebar = v!;
                        _sidebarOpen = null;
                        _panelCommandCompleted = false;
                      })
                  : null,
            ),
            Text('Containing panel open: ${_sidebarOpen ?? 'Unknown'}'),
            if (enabled && _sidebarOpen == null && _panelCommandCompleted)
              const Text(
                  'Command completed; state read failed. Refresh to retry.'),
            Wrap(spacing: 8, runSpacing: 8, children: [
              OutlinedButton(
                  onPressed: enabled ? () => _panel(open: true) : null,
                  child: const Text('Open sidebar')),
              OutlinedButton(
                  onPressed: enabled ? () => _panel(open: false) : null,
                  child: const Text('Close sidebar')),
              OutlinedButton(
                  onPressed: enabled ? () => _panel() : null,
                  child: const Text('Refresh sidebar state')),
            ]),
          ]),
    );
  }
}

class ViewerElementControls extends StatefulWidget {
  const ViewerElementControls({super.key, required this.session});
  final WebViewerSessionController session;
  @override
  State<ViewerElementControls> createState() => _ViewerElementState();
}

class _ViewerElementState extends State<ViewerElementControls> {
  final _ids = TextEditingController(text: 'header');
  CPDFWebViewerElement _element = CPDFWebViewerElement.leftPanel;
  List<String> _hidden = [];

  @override
  void dispose() {
    _ids.dispose();
    super.dispose();
  }

  Future<void> _visible(bool visible, {bool restore = false}) async {
    final ids = restore
        ? List<String>.of(_hidden)
        : _ids.text
            .split(RegExp(r'[,\n]'))
            .map((v) => v.trim())
            .where((v) => v.isNotEmpty)
            .toSet()
            .toList();
    if (ids.isEmpty) {
      widget.session.reportLocalError(
          'Element IDs', ArgumentError('Enter at least one ID.'));
      return;
    }
    final ok = await widget.session.runDemoOperation('Element visibility',
        (api) async {
      await api.setElementsVisible(ids, visible: visible);
      return 'Command completed for ${ids.join(', ')}. Unknown IDs may be ignored.';
    });
    if (mounted && ok) {
      setState(() {
        if (!visible) {
          _hidden = {..._hidden, ...ids}.toList();
        } else {
          _hidden.removeWhere(ids.contains);
        }
      });
    }
  }

  Future<void> _open(bool open) async {
    final target = _element;
    await widget.session.runDemoOperation('Built-in element',
        (WebViewerApi api) async {
      if (open) {
        await api.openViewerElement(target);
      } else {
        await api.closeViewerElement(target);
      }
      return '${open ? 'Open' : 'Close'} command completed: ${target.name}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.session.canRun;
    return Column(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<CPDFWebViewerElement>(
            initialValue: _element,
            isExpanded: true,
            decoration: webControlInputDecoration(label: 'Built-in element'),
            items: const [
              CPDFWebViewerElement.leftPanel,
              CPDFWebViewerElement.pageModePanel
            ]
                .map((v) => DropdownMenuItem(value: v, child: Text(v.name)))
                .toList(),
            onChanged: enabled ? (v) => setState(() => _element = v!) : null,
          ),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton(
                onPressed: enabled ? () => _open(true) : null,
                child: const Text('Open element')),
            OutlinedButton(
                onPressed: enabled ? () => _open(false) : null,
                child: const Text('Close element')),
          ]),
          const Divider(height: 24),
          const _SettingsHeading('Typed visibility'),
          const Text(
              'Send a visibility command for the header. These buttons do not represent live state.'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton(
                onPressed: enabled
                    ? () => widget.session.setHeaderVisible(false)
                    : null,
                child: const Text('Hide header')),
            OutlinedButton(
                onPressed: enabled
                    ? () => widget.session.setHeaderVisible(true)
                    : null,
                child: const Text('Show header')),
          ]),
          ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 16),
              title: const Text('Advanced: runtime IDs'),
              children: [
                const SizedBox(height: 8),
                TextField(
                    controller: _ids,
                    enabled: enabled,
                    decoration: webControlInputDecoration(
                        label: 'Runtime IDs', hint: 'header, leftPanel')),
                const SizedBox(height: 8),
                const Text(
                    'Visibility differs from opening a panel. Unknown IDs may be ignored.'),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  OutlinedButton(
                      onPressed: enabled ? () => _visible(false) : null,
                      child: const Text('Hide IDs')),
                  OutlinedButton(
                      onPressed: enabled ? () => _visible(true) : null,
                      child: const Text('Show IDs')),
                  OutlinedButton(
                      onPressed: enabled && _hidden.isNotEmpty
                          ? () => _visible(true, restore: true)
                          : null,
                      child: const Text('Restore hidden elements')),
                ]),
              ]),
        ]);
  }
}

class _SettingsHeading extends StatelessWidget {
  const _SettingsHeading(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Text(title,
      style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: WebExampleDesign.text));
}
