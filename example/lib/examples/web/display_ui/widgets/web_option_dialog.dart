// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

/// A labeled value displayed by [showWebOptionDialog].
class WebOptionItem<T> {
  /// Creates a selectable option.
  const WebOptionItem({required this.value, required this.label});

  /// Value returned when the option is selected.
  final T value;

  /// User-facing option label.
  final String label;
}

/// Displays a compact option dialog above the WebViewer iframe.
///
/// [PointerInterceptor] prevents option clicks from reaching WebViewer. The
/// returned Future completes with null when the dialog is cancelled.
Future<T?> showWebOptionDialog<T>({
  required BuildContext context,
  required String title,
  required T selectedValue,
  required List<WebOptionItem<T>> options,
}) {
  return showDialog<T>(
    context: context,
    builder: (context) => PointerInterceptor(
      child: AlertDialog(
        title: Text(title),
        contentPadding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
        content: SizedBox(
          width: 360,
          child: ListView(
            shrinkWrap: true,
            children: <Widget>[
              for (final option in options)
                ListTile(
                  minTileHeight: 48,
                  title: Text(option.label),
                  trailing: option.value == selectedValue
                      ? Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.pop(context, option.value),
                ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    ),
  );
}
