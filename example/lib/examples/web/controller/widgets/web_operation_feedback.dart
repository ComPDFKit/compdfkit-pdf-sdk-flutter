// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';

import '../../../../app/web_example_design.dart';
import '../web_viewer_session_controller.dart';

class WebOperationFeedbackView extends StatelessWidget {
  const WebOperationFeedbackView({super.key, required this.feedback});

  final WebOperationFeedback feedback;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, border, icon) = switch (feedback.phase) {
      WebOperationPhase.idle => (
          WebExampleDesign.surfaceMuted,
          WebExampleDesign.textMuted,
          WebExampleDesign.border,
          Icons.circle_outlined,
        ),
      WebOperationPhase.running => (
          WebExampleDesign.primarySoft,
          WebExampleDesign.primary,
          const Color(0xFFDCE5FF),
          null,
        ),
      WebOperationPhase.success => (
          const Color(0xFFF3F9F5),
          const Color(0xFF347453),
          const Color(0xFFDDEBE2),
          Icons.check_circle_outline,
        ),
      WebOperationPhase.error => (
          const Color(0xFFFFF5F5),
          const Color(0xFFAA3A3A),
          const Color(0xFFF1DADA),
          Icons.error_outline,
        ),
    };
    return Container(
      key: const ValueKey<String>('web-operation-feedback'),
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (icon == null)
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: foreground,
              ),
            )
          else
            Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  feedback.title,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Semantics(
                  label: feedback.message,
                  liveRegion: true,
                  excludeSemantics: feedback.phase != WebOperationPhase.error,
                  child: feedback.phase == WebOperationPhase.error
                      ? Material(
                          color: Colors.transparent,
                          child: ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            title: Text('Operation failed. View details',
                                style:
                                    TextStyle(color: foreground, fontSize: 12)),
                            children: [
                              SizedBox(
                                  height: 120,
                                  child: SingleChildScrollView(
                                      child: SelectableText(feedback.message,
                                          style: TextStyle(
                                              color: foreground,
                                              fontSize: 12))))
                            ],
                          ))
                      : SelectableText(
                          feedback.message,
                          style: TextStyle(
                            color: foreground,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
