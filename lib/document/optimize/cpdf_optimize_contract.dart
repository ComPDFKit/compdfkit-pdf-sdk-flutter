// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/document/optimize/cpdf_color_space_convert_options.dart';
import 'package:compdfkit_flutter/document/optimize/cpdf_compress_algorithm.dart';
import 'package:compdfkit_flutter/document/optimize/cpdf_optimize_flag.dart';
import 'package:compdfkit_flutter/document/optimize/cpdf_optimize_image_options.dart';

/// The single source of truth for the optimize options exchanged with the
/// native platforms: payload keys, default values, value ranges and the
/// meaning of a missing entry.
///
/// The contract is:
///
/// * Every options payload Dart sends is complete. With explicit options
///   `optimize_document_to_file` carries them as `options`; without them it
///   carries the defaults as `default_options` and the native side starts
///   with the options the document holds, read in the same call (Android),
///   or with `default_options` when the document holds none (iOS). Either
///   payload carries every key listed in [optionKeys], [imageKeys] and
///   [colorSpaceKeys]; the native decoders read it as is and reject a payload
///   that misses a key instead of filling in values of their own.
/// * Ranges are validated once, here, by [validate] before anything reaches
///   the channel.
/// * A missing entry in a payload read back from the native side, e.g. from
///   `get_optimize_options`, means "use the contract default". iOS relies on
///   this and reports an empty map, because its SDK getters return zeroed
///   values until they are set explicitly.
///
/// This class is an implementation detail of the optimize models; it is not
/// exported from `compdfkit.dart`.
class CPDFOptimizeContract {
  CPDFOptimizeContract._();

  // region keys

  static const String flags = 'flags';
  static const String imageQuality = 'image_quality';
  static const String colorImageOptions = 'color_image_options';
  static const String grayscaleImageOptions = 'grayscale_image_options';
  static const String monochromeImageOptions = 'monochrome_image_options';
  static const String colorSpaceConvert = 'color_space_convert';

  static const String upperPpi = 'upper_ppi';
  static const String targetPpi = 'target_ppi';
  static const String quality = 'quality';
  static const String blockSize = 'block_size';
  static const String compressAlgorithm = 'compress_algorithm';

  static const String iccData = 'icc_data';
  static const String rgbToCmyk = 'rgb_to_cmyk';

  /// Top level keys of a complete options payload.
  static const List<String> optionKeys = [
    flags,
    imageQuality,
    colorImageOptions,
    grayscaleImageOptions,
    monochromeImageOptions,
    colorSpaceConvert,
  ];

  /// The keys holding one image class, i.e. a [CPDFOptimizeImageOptions].
  static const List<String> imageClassKeys = [
    colorImageOptions,
    grayscaleImageOptions,
    monochromeImageOptions,
  ];

  /// Keys of one [CPDFOptimizeImageOptions] payload.
  static const List<String> imageKeys = [
    upperPpi,
    targetPpi,
    quality,
    blockSize,
    compressAlgorithm,
  ];

  /// Keys of a [CPDFColorSpaceConvertOptions] payload.
  static const List<String> colorSpaceKeys = [iccData, rgbToCmyk];

  // endregion

  // region defaults

  /// The default optimization steps. See [CPDFOptimizeFlag.defaults].
  static const Set<CPDFOptimizeFlag> defaultFlags = CPDFOptimizeFlag.defaults;

  static const double defaultImageQuality = 40.0;

  static const CPDFOptimizeImageOptions defaultColorImageOptions =
      CPDFOptimizeImageOptions(
    upperPpi: 225,
    targetPpi: 150,
    quality: 40,
    blockSize: 256,
    compressAlgorithm: CPDFCompressAlgorithm.jpeg2000,
  );

  static const CPDFOptimizeImageOptions defaultGrayscaleImageOptions =
      defaultColorImageOptions;

  static const CPDFOptimizeImageOptions defaultMonochromeImageOptions =
      CPDFOptimizeImageOptions(
    upperPpi: 450,
    targetPpi: 300,
    quality: 40,
    blockSize: 256,
    compressAlgorithm: CPDFCompressAlgorithm.jbig2,
  );

  static const CPDFColorSpaceConvertOptions defaultColorSpaceConvert =
      CPDFColorSpaceConvertOptions();

  /// The default of each image class, keyed by its payload key.
  static const Map<String, CPDFOptimizeImageOptions> defaultImageOptions = {
    colorImageOptions: defaultColorImageOptions,
    grayscaleImageOptions: defaultGrayscaleImageOptions,
    monochromeImageOptions: defaultMonochromeImageOptions,
  };

  /// Compatibility policy for `none` and `run_length` on iOS.
  ///
  /// iOS `CPDF_COMP_ALG` cannot encode either. The Android core keeps the
  /// encoder of the image class for them, so iOS substitutes the algorithm
  /// listed here, per image class, to produce the same output. This is not a
  /// default for a missing value. The iOS table
  /// `unsupportedAlgorithmPolicy` in `CPDFDocumentOptimizeOps.swift` must
  /// match it; a test pins both.
  static const Map<String, CPDFCompressAlgorithm>
      iosUnsupportedAlgorithmPolicy = {
    colorImageOptions: CPDFCompressAlgorithm.jpeg2000,
    grayscaleImageOptions: CPDFCompressAlgorithm.jpeg2000,
    monochromeImageOptions: CPDFCompressAlgorithm.jbig2,
  };

  // endregion

  // region ranges

  static const double minImageQuality = 0;
  static const double maxImageQuality = 100;
  static const int minQuality = 0;
  static const int maxQuality = 100;

  /// The smallest accepted `upper_ppi`, `target_ppi` and `block_size`.
  static const int minPositive = 1;

  /// Returns the first problem found in a complete options [payload], or
  /// `null` when it can be sent to the native side as is.
  ///
  /// The messages are the ones the native decoders used to report, so the
  /// `INVALID_OPTIMIZE_OPTIONS` errors callers see did not change.
  static String? validate(Map<String, dynamic> payload) {
    for (final key in optionKeys) {
      if (!payload.containsKey(key)) {
        return '$key is missing.';
      }
    }
    final quality = payload[imageQuality];
    if (quality is! num ||
        !(quality >= minImageQuality && quality <= maxImageQuality)) {
      return '$imageQuality must be between '
          '${minImageQuality.toInt()} and ${maxImageQuality.toInt()}.';
    }
    for (final field in imageClassKeys) {
      final error = _validateImage(payload[field], field);
      if (error != null) {
        return error;
      }
    }
    if (payload[colorSpaceConvert] is! Map) {
      return '$colorSpaceConvert must be a map.';
    }
    return null;
  }

  static String? _validateImage(Object? payload, String field) {
    if (payload is! Map) {
      return '$field must be a map.';
    }
    for (final key in [upperPpi, targetPpi, blockSize]) {
      final value = payload[key];
      if (value is! num || value < minPositive) {
        return '$field.$key must be greater than 0.';
      }
    }
    final value = payload[quality];
    if (value is! num || value < minQuality || value > maxQuality) {
      return '$field.$quality must be between $minQuality and $maxQuality.';
    }
    if (payload[compressAlgorithm] is! String) {
      return '$field.$compressAlgorithm is missing.';
    }
    return null;
  }

  // endregion
}
