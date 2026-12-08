// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:convert';

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../constants/asset_paths.dart';
import '../web_viewer_session_controller.dart';
import '../widgets/web_control_components.dart';

class CustomUiExtensionsControls extends StatefulWidget {
  const CustomUiExtensionsControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  State<CustomUiExtensionsControls> createState() =>
      _CustomUiExtensionsControlsState();
}

class _CustomUiExtensionsControlsState
    extends State<CustomUiExtensionsControls> {
  CPDFWebActionLocation _actionLocation = CPDFWebActionLocation.header;
  CPDFWebPanelSide _panelSide = CPDFWebPanelSide.right;

  Future<void> _configureStamps() async {
    try {
      final image = await rootBundle.load(AppAssets.stampApproved);
      final bytes = image.buffer.asUint8List(
        image.offsetInBytes,
        image.lengthInBytes,
      );
      await widget.session.configureCustomStamps(
        <String>['data:image/png;base64,${base64Encode(bytes)}'],
      );
    } catch (error) {
      widget.session.reportLocalError('Load stamp asset', error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final actionAdded = session.customActionLocations.contains(_actionLocation);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        WebControlSection(
          title: 'Custom action',
          description:
              'Choose one location at a time. Popup actions become visible only when that popup is active.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              DropdownButtonFormField<CPDFWebActionLocation>(
                initialValue: _actionLocation,
                isExpanded: true,
                decoration: webControlInputDecoration(
                  label: 'Action location',
                  prefixIcon: const Icon(Icons.touch_app_outlined, size: 19),
                ),
                items: CPDFWebActionLocation.values
                    .map(
                      (location) => DropdownMenuItem<CPDFWebActionLocation>(
                        value: location,
                        child: Text(_actionLocationLabel(location)),
                      ),
                    )
                    .toList(growable: false),
                onChanged: session.isBusy
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _actionLocation = value);
                        }
                      },
              ),
              const SizedBox(height: 8),
              WebCommandButton(
                label: actionAdded ? 'Remove action' : 'Add action',
                icon: actionAdded ? Icons.remove_circle_outline : Icons.add,
                primary: !actionAdded,
                onPressed: session.canRun
                    ? () => actionAdded
                        ? session.removeCustomAction(_actionLocation)
                        : session.addCustomAction(_actionLocation)
                    : null,
              ),
              const SizedBox(height: 8),
              Text(_actionHint(_actionLocation)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        WebControlSection(
          title: 'Text panel',
          description:
              'The custom ID help becomes the runtime element flutter-panel-help.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              DropdownButtonFormField<CPDFWebPanelSide>(
                initialValue: _panelSide,
                isExpanded: true,
                decoration: webControlInputDecoration(
                  label: 'Panel side',
                  prefixIcon:
                      const Icon(Icons.vertical_split_outlined, size: 19),
                ),
                items: CPDFWebPanelSide.values
                    .map(
                      (side) => DropdownMenuItem<CPDFWebPanelSide>(
                        value: side,
                        child: Text(side == CPDFWebPanelSide.left
                            ? 'Left side'
                            : 'Right side'),
                      ),
                    )
                    .toList(growable: false),
                onChanged: session.isBusy
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _panelSide = value);
                        }
                      },
              ),
              const SizedBox(height: 8),
              WebCommandButton(
                label: session.customPanelAdded
                    ? 'Update and open panel'
                    : 'Add and open panel',
                icon: Icons.view_sidebar_outlined,
                primary: !session.customPanelAdded,
                onPressed: session.canRun
                    ? () => session.setCustomHelpPanel(_panelSide)
                    : null,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: session.canRun && session.customPanelAdded
                        ? () => session.setCustomHelpPanelOpen(
                              !session.customPanelOpen,
                            )
                        : null,
                    icon: Icon(
                      session.customPanelOpen
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 18,
                    ),
                    label: Text(session.customPanelOpen ? 'Close' : 'Open'),
                  ),
                  OutlinedButton.icon(
                    onPressed: session.canRun && session.customPanelAdded
                        ? session.removeCustomHelpPanel
                        : null,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Remove'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        WebControlSection(
          title: 'Viewer resources',
          description:
              'These calls configure existing SDK UI. They do not insert content into the PDF.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              WebCommandButton(
                label: session.customStampsConfigured
                    ? 'Clear custom stamps'
                    : 'Add Approved stamp',
                icon: Icons.approval_outlined,
                onPressed: session.canRun
                    ? () => session.customStampsConfigured
                        ? session.configureCustomStamps(const <String>[])
                        : _configureStamps()
                    : null,
              ),
              const SizedBox(height: 8),
              WebCommandButton(
                label: session.customFontsConfigured
                    ? 'Editor fonts configured'
                    : 'Configure editor fonts',
                icon: Icons.font_download_outlined,
                onPressed: session.canRun && !session.customFontsConfigured
                    ? session.configureCustomFonts
                    : null,
              ),
              const SizedBox(height: 6),
              const Text(
                'Font sizes apply to Content Editor. Free Text uses its own SDK list.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        WebControlSection(
          title: 'Form highlighting',
          description:
              'Toggle the visual highlight for fields in the bundled form PDF.',
          child: SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Highlight form fields'),
            subtitle: Text(
              session.formHighlightEnabled == null
                  ? 'Not configured in this Viewer session.'
                  : session.formHighlightEnabled!
                      ? 'Enabled by the latest command.'
                      : 'Disabled by the latest command.',
            ),
            value: session.formHighlightEnabled ?? false,
            onChanged: session.canRun ? session.setFormHighlightEnabled : null,
          ),
        ),
      ],
    );
  }
}

String _actionLocationLabel(CPDFWebActionLocation location) =>
    switch (location) {
      CPDFWebActionLocation.header => 'Header',
      CPDFWebActionLocation.textPopup => 'Text selection popup',
      CPDFWebActionLocation.annotationPopup => 'Annotation popup',
      CPDFWebActionLocation.contentEditorPopup => 'Content Editor popup',
      CPDFWebActionLocation.cropPagePopup => 'Crop Page popup',
    };

String _actionHint(CPDFWebActionLocation location) => switch (location) {
      CPDFWebActionLocation.header =>
        'The action appears immediately in the Viewer header.',
      CPDFWebActionLocation.textPopup =>
        'Select PDF text to open the text popup and test the action.',
      CPDFWebActionLocation.annotationPopup =>
        'Select an annotation to open the annotation popup.',
      CPDFWebActionLocation.contentEditorPopup =>
        'Enter Content Editor and select editable content.',
      CPDFWebActionLocation.cropPagePopup =>
        'Enter Crop Page mode to open the crop popup.',
    };
