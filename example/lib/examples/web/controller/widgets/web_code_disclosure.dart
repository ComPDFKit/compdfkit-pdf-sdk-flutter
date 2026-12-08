// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WebCodeDisclosure extends StatefulWidget {
  const WebCodeDisclosure({super.key, required this.code});

  final String code;

  @override
  State<WebCodeDisclosure> createState() => _WebCodeDisclosureState();
}

class _WebCodeDisclosureState extends State<WebCodeDisclosure> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF172033),
      borderRadius: BorderRadius.circular(6),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Semantics(
            button: true,
            expanded: _expanded,
            child: InkWell(
              key: const ValueKey<String>('web-code-disclosure'),
              onTap: () => setState(() => _expanded = !_expanded),
              child: SizedBox(
                height: 48,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.code,
                        size: 18,
                        color: Color(0xFFD9E7FF),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Flutter usage',
                          style: TextStyle(
                            color: Color(0xFFE4EBF5),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.keyboard_arrow_down,
                          color: Color(0xFFD9E7FF),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: _expanded
                ? Container(
                    key: const ValueKey<String>('web-code-content'),
                    width: double.infinity,
                    constraints: const BoxConstraints(maxHeight: 260),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Color(0xFF2B3850)),
                      ),
                    ),
                    child: Stack(
                      children: <Widget>[
                        SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 16, 56, 18),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SelectableText(
                              widget.code,
                              style: const TextStyle(
                                color: Color(0xFFD9E7FF),
                                fontFamily: 'monospace',
                                fontSize: 13,
                                height: 1.55,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton(
                            tooltip: 'Copy code',
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: widget.code),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Code copied')),
                              );
                            },
                            icon: const Icon(Icons.copy_outlined, size: 18),
                            color: const Color(0xFFE4EBF5),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
