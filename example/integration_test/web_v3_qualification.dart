// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:compdfkit_flutter_example/examples/web/shared/web_example_environment.dart';
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

CPDFWebReaderController? active;
final events = <String>[];
late web.HTMLDivElement host;

Future<JSString> command(JSString input) async {
  final args = jsonDecode(input.toDart) as Map<String, dynamic>;
  final action = args['action'];
  try {
    Object? result;
    if (action == 'create') {
      events.clear();
      final cancellation = Completer<void>();
      if (args['cancelMs'] is int) {
        Timer(Duration(milliseconds: args['cancelMs']), cancellation.complete);
      }
      active = await CPDFWebReaderController.create(
        container: host,
        license: args['invalidLicense'] == true
            ? 'invalid-license-qualification'
            : WebExampleEnvironment.license,
        source: CPDFWebDocumentSource.url(
            args['url'] ?? WebExampleEnvironment.sampleDocumentUrl),
        configuration: CPDFWebViewerConfiguration(
          assetBaseUrl: 'compdfkit-webviewer',
          loadTimeout: Duration(milliseconds: args['timeoutMs'] ?? 15000),
          isReadOnly: args['readOnly'] == true,
        ),
        onError: (e) => events.add('$e'),
        cancellationSignal:
            args['cancelMs'] is int ? cancellation.future : null,
      );
      result = {'pages': await active!.getPageCount()};
    } else if (action == 'close') {
      final previous = active;
      active = null;
      await previous?.close();
      await previous?.close();
      result = {'closed': true};
    } else if (action == 'read') {
      result = {
        'pages': await active!.getPageCount(),
        'changes': await active!.hasChange()
      };
    } else if (action == 'load') {
      await active!.loadDocument(CPDFWebDocumentSource.url(args['url']));
      result = {'pages': await active!.getPageCount()};
    } else if (action == 'note') {
      final n =
          await active!.document.annotations.createNote(CPDFNoteAnnotation(
        page: 0,
        content: 'qualification permission note',
        rect: const CPDFRectF(left: 40, top: 40, right: 64, bottom: 64),
        color: Colors.orange,
      ));
      result = {
        'content': n.annotation.content,
        'changes': await active!.hasChange()
      };
    } else if (action == 'export') {
      final bytes = await active!.exportPdf();
      web.window.setProperty('qualificationPdf'.toJS, bytes.toJS);
      result = {
        'bytes': bytes.length,
        'header': utf8.decode(bytes.sublist(0, 5))
      };
    } else if (action == 'search') {
      final found = await active!.search('a');
      if (found.isNotEmpty) await active!.selectSearchResult(found.first);
      result = {
        'count': found.length,
        'page': await active!.getCurrentPageIndex()
      };
    } else if (action == 'permissions') {
      final frame =
          web.document.querySelector('iframe') as web.HTMLIFrameElement;
      final instance =
          (frame.contentWindow! as JSObject)['instance'] as JSObject;
      final viewer =
          (instance['Core'] as JSObject)['documentViewer'] as JSObject;
      final document = viewer.callMethod<JSObject>('getDocument'.toJS);
      final permissions = await document
          .callMethod<JSPromise<JSObject>>('getPermissions'.toJS)
          .toDart;
      result = {
        for (final k in ['commenting', 'documentChanges', 'formFilling'])
          k: permissions.getProperty<JSAny?>(k.toJS)?.dartify()
      };
    } else {
      throw ArgumentError('Unknown command');
    }
    return jsonEncode({
      'ok': true,
      'result': result,
      'events': [...events]
    }).toJS;
  } catch (e) {
    return jsonEncode({
      'ok': false,
      'error': '$e',
      'code': e is CPDFWebViewerException ? e.code.name : null,
      'stage': e is CPDFWebViewerException ? e.stage.name : null,
      'sdkCode': e is CPDFWebViewerException ? e.webSdkCode : null,
      'events': [...events]
    }).toJS;
  }
}

void main() {
  runApp(const MaterialApp(
      home: Scaffold(body: Text('WebViewer qualification harness'))));
  host = web.HTMLDivElement()..id = 'qualification-host';
  host.style.cssText =
      'position:fixed;left:0;top:40px;width:100vw;height:calc(100vh - 40px);z-index:100';
  web.document.body!.append(host);
  web.window.setProperty('qualificationCommand'.toJS,
      ((JSString input) => command(input).toJS).toJS);
}
