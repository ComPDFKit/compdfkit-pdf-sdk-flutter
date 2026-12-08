// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

class WebPickedPdf {
  WebPickedPdf({required this.fileName, required Uint8List bytes})
      : bytes = Uint8List.fromList(bytes);

  final String fileName;
  final Uint8List bytes;
}

abstract interface class WebPdfFilePicker {
  Future<WebPickedPdf?> pickPdf();
}

class FilePickerWebPdfFilePicker implements WebPdfFilePicker {
  const FilePickerWebPdfFilePicker();

  @override
  Future<WebPickedPdf?> pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>['pdf'],
      withData: true,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) {
      return null;
    }
    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      throw StateError('The selected PDF did not provide readable bytes.');
    }
    return WebPickedPdf(fileName: file.name, bytes: bytes);
  }
}
