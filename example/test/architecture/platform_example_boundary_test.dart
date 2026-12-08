// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:collection';
import 'dart:io';

import 'package:compdfkit_flutter_example/examples/web/controller/documents/web_document_catalog.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/web_controller_scenario.dart';
import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  group('Example platform composition', () {
    test('App and HomePage select implementations at compile time', () {
      final appFacade = _read('lib/app/example_app.dart');
      final homeFacade = _read('lib/app/home_page.dart');
      final initializerFacade =
          _read('lib/app/global_initializer_platform.dart');

      for (final facade in <String>[
        appFacade,
        homeFacade,
        initializerFacade,
      ]) {
        expect(facade, contains('if (dart.library.js_interop)'));
      }
    });

    test('Web dependency closure does not include Native APIs or examples', () {
      final webClosure = _collectDependencyClosure(<String>[
        'lib/app/example_app_web.dart',
        'lib/app/home_page_web.dart',
        'lib/app/global_initializer_platform_web.dart',
        'lib/examples/web/registry.dart',
        'lib/examples/web/viewer/basic_viewer_example.dart',
      ]);

      expect(webClosure.files.length, greaterThan(5));
      expect(
        webClosure.directives,
        contains('package:compdfkit_flutter/compdfkit_web.dart'),
      );
      expect(
        webClosure.files.any(
          (file) => file.endsWith(
            '/examples/web/controller/web_viewer_session_controller.dart',
          ),
        ),
        isTrue,
      );
      expect(
        webClosure.directives,
        isNot(contains('package:compdfkit_flutter/compdfkit_native.dart')),
      );
      expect(
        webClosure.directives,
        isNot(contains('package:compdfkit_flutter/compdfkit.dart')),
      );
      expect(
        webClosure.directives.any(
          (directive) => directive.startsWith('package:compdf_viewer/'),
        ),
        isFalse,
      );
      expect(webClosure.directives, isNot(contains('dart:io')));
      expect(
        webClosure.files.any(
          (file) => file.endsWith('/examples/native_registry.dart'),
        ),
        isFalse,
      );
      expect(
        webClosure.files
            .any((file) => file.endsWith('/app/settings_page.dart')),
        isFalse,
      );
    });

    test('Native dependency closure does not include Web APIs or examples', () {
      final nativeClosure = _collectDependencyClosure(<String>[
        'lib/app/example_app_native.dart',
        'lib/app/home_page_native.dart',
        'lib/app/global_initializer_platform_native.dart',
        'lib/examples/native_registry.dart',
      ]);

      expect(nativeClosure.files.length, greaterThan(20));
      expect(
        nativeClosure.directives,
        isNot(contains('package:compdfkit_flutter/compdfkit_web.dart')),
      );
      expect(
        nativeClosure.directives,
        isNot(contains('package:pointer_interceptor/pointer_interceptor.dart')),
      );
      expect(
        nativeClosure.files.any((file) => file.contains('/lib/web/')),
        isFalse,
      );
      expect(
        nativeClosure.files.any((file) => file.contains('/examples/web/')),
        isFalse,
      );
    });

    test('Web scenario source metadata points to real Dart classes', () {
      for (final scenario in webControllerScenarios) {
        final file = File(scenario.dartSourcePath);
        expect(file.existsSync(), isTrue, reason: scenario.id);
        final source = file.readAsStringSync();
        final declaration = RegExp(
          r'class\s+' + RegExp.escape(scenario.dartClassName) + r'\b',
        );
        expect(declaration.hasMatch(source), isTrue, reason: scenario.id);
      }
    });

    test('Web document presets point to bundled PDF assets', () {
      for (final preset in webDocumentPresets) {
        expect(preset.fileName, endsWith('.pdf'), reason: preset.id);
        expect(File(preset.assetPath).existsSync(), isTrue, reason: preset.id);
      }
    });
  });
}

({Set<String> files, Set<String> directives}) _collectDependencyClosure(
  Iterable<String> roots,
) {
  final files = <String>{};
  final directives = <String>{};
  final pending = Queue<String>.of(
    roots.map((path) => File(path).absolute.path),
  );
  final directivePattern = RegExp(
    r'^\s*(?:import|export)\s+([^;]+);',
    multiLine: true,
  );
  final uriPattern = RegExp("['\"]([^'\"]+)['\"]");

  while (pending.isNotEmpty) {
    final path = pending.removeFirst();
    if (!files.add(path)) {
      continue;
    }
    final source = File(path).readAsStringSync();
    for (final directiveMatch in directivePattern.allMatches(source)) {
      final directive = directiveMatch.group(1)!;
      for (final uriMatch in uriPattern.allMatches(directive)) {
        final target = uriMatch.group(1)!;
        directives.add(target);
        final resolved = _resolveProjectDartFile(path, target);
        if (resolved != null && File(resolved).existsSync()) {
          pending.add(resolved);
        }
      }
    }
  }

  return (files: files, directives: directives);
}

String? _resolveProjectDartFile(String sourcePath, String target) {
  if (target.startsWith('package:compdfkit_flutter_example/')) {
    final relative = target.substring(
      'package:compdfkit_flutter_example/'.length,
    );
    return File('lib/$relative').absolute.path;
  }
  if (target.startsWith('package:compdfkit_flutter/')) {
    final relative = target.substring('package:compdfkit_flutter/'.length);
    return File('../lib/$relative').absolute.path;
  }
  if (target.startsWith('dart:') || target.startsWith('package:')) {
    return null;
  }
  return File(sourcePath).parent.uri.resolve(target).toFilePath();
}
