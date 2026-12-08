// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

// Integration test: renderPage JPEG quality and page thumbnails on a real
// device, using the native ComPDFKit renderer.
// Usage: flutter test integration_test/compdfkit_page_render_quality_integration_test.dart -d <deviceId>

import 'dart:io';
import 'dart:ui' as ui;

import 'package:compdfkit_flutter/compdfkit.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:compdfkit_flutter/document/cpdf_document.dart';
import 'package:compdfkit_flutter/util/cpdf_file_util.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> initializeComPDFKitSDK() async {
  final licenseFile =
      await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
  final ok = await ComPDFKit.initWithPath(licenseFile.path);
  if (!ok) {
    fail('ComPDFKit SDK initialization failed (license: ${licenseFile.path}).');
  }
}

bool isJpeg(Uint8List bytes) =>
    bytes.length > 3 && bytes[0] == 0xff && bytes[1] == 0xd8;

bool isPng(Uint8List bytes) =>
    bytes.length > 8 &&
    bytes[0] == 0x89 &&
    bytes[1] == 0x50 &&
    bytes[2] == 0x4e &&
    bytes[3] == 0x47;

/// Android returns exactly the requested pixels. iOS `CPDFPage.thumbnail(of:)`
/// returns an image at the screen scale (an existing behavior unrelated to
/// JPEG quality), so iOS is checked for a whole-number multiple instead.
void expectRenderedSize(ui.Image image, int width, int height) {
  if (Platform.isIOS) {
    expect(image.width % width, 0, reason: 'width ${image.width}');
    final scale = image.width ~/ width;
    expect(image.height, closeTo(height * scale, scale));
  } else {
    expect(image.width, width);
    expect(image.height, height);
  }
}

Future<ui.Image> decode(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  return frame.image;
}

/// Records every key the native renderer is asked to render.
class CountingRenderer implements CPDFPageThumbnailRenderer {
  final CPDFPageThumbnailRenderer delegate =
      const CPDFDocumentPageThumbnailRenderer();
  final List<int> renderedQualities = <int>[];

  @override
  Future<CPDFPageThumbnailPageMetrics> getPageMetrics(
    CPDFPageThumbnailSource source,
    int pageIndex,
  ) {
    return delegate.getPageMetrics(source, pageIndex);
  }

  @override
  Future<Uint8List> render(CPDFPageThumbnailKey key) {
    renderedQualities.add(key.renderRequest.jpegQuality);
    return delegate.render(key);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late String pdfPath;
  late CPDFDocument document;
  late int width;
  late int height;
  late double pageAspect;
  late Directory cacheDirectory;

  setUpAll(() async {
    await initializeComPDFKitSDK();
    pdfPath = (await CPDFFileUtil.extractAsset('pdfs/PDF_Document.pdf')).path;
    document = await CPDFDocument.createInstance();
    final error = await document.open(pdfPath);
    expect(error, CPDFDocumentError.success);
    final pageSize = await document.getPageSize(0);
    pageAspect = pageSize.height / pageSize.width;
    width = 600;
    height = (600 * pageSize.height / pageSize.width).round();
  });

  tearDownAll(() async {
    await document.close();
  });

  setUp(() async {
    final temp = await ComPDFKit.getTemporaryDirectory();
    cacheDirectory = Directory('${temp.path}/render_quality_it');
    if (cacheDirectory.existsSync()) {
      cacheDirectory.deleteSync(recursive: true);
    }
    cacheDirectory.createSync(recursive: true);
  });

  Future<Uint8List> render(
    CPDFPageCompression compression, {
    int? jpegQuality,
  }) {
    if (jpegQuality == null) {
      return document.renderPage(
        pageIndex: 0,
        width: width,
        height: height,
        compression: compression,
      );
    }
    return document.renderPage(
      pageIndex: 0,
      width: width,
      height: height,
      compression: compression,
      jpegQuality: jpegQuality,
    );
  }

  testWidgets('JPEG quality changes the encoded bytes', (tester) async {
    final q10 = await render(CPDFPageCompression.jpeg, jpegQuality: 10);
    final q50 = await render(CPDFPageCompression.jpeg, jpegQuality: 50);
    final q95 = await render(CPDFPageCompression.jpeg, jpegQuality: 95);
    debugPrint('RENDER_QUALITY size=${width}x$height '
        'q10=${q10.length} q50=${q50.length} q95=${q95.length}');

    for (final bytes in [q10, q50, q95]) {
      expect(isJpeg(bytes), isTrue);
      expectRenderedSize(await decode(bytes), width, height);
    }
    expect(q10.length, lessThan(q50.length));
    expect(q50.length, lessThan(q95.length));
  });

  testWidgets('default JPEG quality matches the previous fixed quality 85',
      (tester) async {
    final defaultBytes = await render(CPDFPageCompression.jpeg);
    final explicit85 = await render(CPDFPageCompression.jpeg, jpegQuality: 85);
    debugPrint('RENDER_DEFAULT jpegDefault=${defaultBytes.length} '
        'jpeg85=${explicit85.length}');

    expect(isJpeg(defaultBytes), isTrue);
    expect(defaultBytes, explicit85);
  });

  testWidgets('PNG ignores jpegQuality', (tester) async {
    final pngDefault = await render(CPDFPageCompression.png);
    final png10 = await render(CPDFPageCompression.png, jpegQuality: 10);
    final png95 = await render(CPDFPageCompression.png, jpegQuality: 95);
    debugPrint('RENDER_PNG png=${pngDefault.length}');

    expect(isPng(pngDefault), isTrue);
    expect(png10, pngDefault);
    expect(png95, pngDefault);
    expectRenderedSize(await decode(pngDefault), width, height);
  });

  testWidgets('rejects out-of-range quality before calling native',
      (tester) async {
    await expectLater(
      render(CPDFPageCompression.jpeg, jpegQuality: 0),
      throwsArgumentError,
    );
    await expectLater(
      render(CPDFPageCompression.jpeg, jpegQuality: 101),
      throwsArgumentError,
    );
  });

  testWidgets('thumbnail service renders and caches per JPEG quality',
      (tester) async {
    final renderer = CountingRenderer();
    final service = CPDFPageThumbnailService(
      renderer: renderer,
      diskCache: CPDFPageThumbnailFileDiskCache(cacheDirectory: cacheDirectory),
    );
    final source = CPDFPageThumbnailSource.file(pdfPath);

    Future<Uint8List> load(int quality) async {
      final key = await service.resolveKey(
        source: source,
        pageIndex: 0,
        options: CPDFPageThumbnailOptions(
          width: 300,
          compression: CPDFPageCompression.jpeg,
          jpegQuality: quality,
          cachePolicy: CPDFPageThumbnailCachePolicy.diskOnly,
        ),
      );
      return service.load(key);
    }

    final low = await load(20);
    final high = await load(90);
    final lowAgain = await load(20);
    debugPrint('THUMB_QUALITY q20=${low.length} q90=${high.length}');

    expect(renderer.renderedQualities, [20, 90]);
    expect(isJpeg(low), isTrue);
    expect(low.length, lessThan(high.length));
    expect(lowAgain, low);
    final lowImage = await decode(low);
    expectRenderedSize(lowImage, 300, (300 * pageAspect).round());
  });

  testWidgets('thumbnail service ignores a 3.2.x JPEG cache entry',
      (tester) async {
    final renderer = CountingRenderer();
    final service = CPDFPageThumbnailService(
      renderer: renderer,
      diskCache: CPDFPageThumbnailFileDiskCache(cacheDirectory: cacheDirectory),
    );
    final key = await service.resolveKey(
      source: CPDFPageThumbnailSource.file(pdfPath),
      pageIndex: 0,
      options: const CPDFPageThumbnailOptions(
        width: 300,
        compression: CPDFPageCompression.jpeg,
        jpegQuality: 30,
        cachePolicy: CPDFPageThumbnailCachePolicy.diskOnly,
      ),
    );
    // Same layout the 3.2.x cache used: <hash(scope)>/<hash(legacy key)>.
    final legacyKey = [
      key.sourceScope,
      key.pageIndex,
      key.width,
      key.height,
      key.rotation,
      'ffffffff',
      1,
      1,
      'jpeg',
      30,
    ].join('_');
    final legacyDirectory =
        Directory('${cacheDirectory.path}/${key.diskDirectoryName}')
          ..createSync(recursive: true);
    final staleBytes = Uint8List.fromList([0xff, 0xd8, 0x00, 0x55]);
    File('${legacyDirectory.path}/${fnv(legacyKey)}')
        .writeAsBytesSync(staleBytes);

    final bytes = await service.load(key);

    expect(renderer.renderedQualities, [30]);
    expect(bytes, isNot(staleBytes));
    final image = await decode(bytes);
    expectRenderedSize(image, key.width, key.height);
  });
}

String fnv(String value) {
  const int offsetBasis = 0xcbf29ce484222325;
  const int prime = 0x00000100000001b3;
  const int mask = 0xFFFFFFFFFFFFFFFF;
  int hash = offsetBasis;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * prime) & mask;
  }
  return hash.toRadixString(16).padLeft(16, '0');
}
