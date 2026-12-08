// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/document/optimize/cpdf_color_space_convert_options.dart';
import 'package:compdfkit_flutter/document/optimize/cpdf_optimize_contract.dart';
import 'package:compdfkit_flutter/document/optimize/cpdf_optimize_flag.dart';
import 'package:compdfkit_flutter/document/optimize/cpdf_optimize_image_options.dart';

/// The full set of options driving a document optimization run.
///
/// Default values, payload keys, value ranges and the meaning of a missing
/// payload entry are defined once in `CPDFOptimizeContract`. The native
/// platforms read the payload produced by [toJson] as is.
class CPDFOptimizeOptions {
  const CPDFOptimizeOptions({
    this.flags = CPDFOptimizeContract.defaultFlags,
    this.imageQuality = CPDFOptimizeContract.defaultImageQuality,
    this.colorImageOptions = CPDFOptimizeContract.defaultColorImageOptions,
    this.grayscaleImageOptions =
        CPDFOptimizeContract.defaultGrayscaleImageOptions,
    this.monochromeImageOptions =
        CPDFOptimizeContract.defaultMonochromeImageOptions,
    this.colorSpaceConvert = CPDFOptimizeContract.defaultColorSpaceConvert,
  }) : _unknownFlagBits = 0;

  const CPDFOptimizeOptions._({
    required this.flags,
    required this.imageQuality,
    required this.colorImageOptions,
    required this.grayscaleImageOptions,
    required this.monochromeImageOptions,
    required this.colorSpaceConvert,
    required int unknownFlagBits,
  }) : _unknownFlagBits = unknownFlagBits;

  /// The optimization steps to run.
  ///
  /// Defaults to [CPDFOptimizeFlag.defaults], which is lossy: read its
  /// documentation before relying on it.
  final Set<CPDFOptimizeFlag> flags;

  /// Overall image quality, from 0 to 100.
  ///
  /// This is a separate knob from the per class
  /// [CPDFOptimizeImageOptions.quality].
  final double imageQuality;

  /// Settings applied to color images.
  final CPDFOptimizeImageOptions colorImageOptions;

  /// Settings applied to grayscale images.
  final CPDFOptimizeImageOptions grayscaleImageOptions;

  /// Settings applied to monochrome images.
  final CPDFOptimizeImageOptions monochromeImageOptions;

  /// Optional ICC driven color space conversion. Disabled by default.
  final CPDFColorSpaceConvertOptions colorSpaceConvert;

  /// Bits of a native flag mask that no [CPDFOptimizeFlag] claims, e.g. steps
  /// added by a newer native SDK. They are kept from [fromJson] through
  /// [copyWith] to [toJson], so reading the native options and sending them
  /// back does not silently turn those steps off. Passing `flags` to
  /// [copyWith] replaces the whole mask and drops them.
  final int _unknownFlagBits;

  /// The complete channel payload. Every key of the contract is present.
  Map<String, dynamic> toJson() => {
        CPDFOptimizeContract.flags: flags.toMask() | _unknownFlagBits,
        CPDFOptimizeContract.imageQuality: imageQuality,
        CPDFOptimizeContract.colorImageOptions: colorImageOptions.toJson(),
        CPDFOptimizeContract.grayscaleImageOptions:
            grayscaleImageOptions.toJson(),
        CPDFOptimizeContract.monochromeImageOptions:
            monochromeImageOptions.toJson(),
        CPDFOptimizeContract.colorSpaceConvert: colorSpaceConvert.toJson(),
      };

  /// Parses a payload, typically the one reported by `get_optimize_options`.
  ///
  /// A missing or malformed entry falls back to the contract default of that
  /// entry, including [flags]. Partial image payloads fall back per key to the
  /// default of their own image class. Flag bits that no [CPDFOptimizeFlag]
  /// claims are not listed in [flags] but are kept and written back by
  /// [toJson].
  factory CPDFOptimizeOptions.fromJson(Map<dynamic, dynamic> json) {
    final flags = json[CPDFOptimizeContract.flags];
    final mask = flags is num ? flags.toInt() : null;
    final convert = json[CPDFOptimizeContract.colorSpaceConvert];
    return CPDFOptimizeOptions._(
      flags: mask != null
          ? CPDFOptimizeFlag.fromMask(mask)
          : CPDFOptimizeContract.defaultFlags,
      unknownFlagBits: mask != null ? CPDFOptimizeFlag.unknownBits(mask) : 0,
      imageQuality:
          (json[CPDFOptimizeContract.imageQuality] as num?)?.toDouble() ??
              CPDFOptimizeContract.defaultImageQuality,
      colorImageOptions: _image(json, CPDFOptimizeContract.colorImageOptions),
      grayscaleImageOptions:
          _image(json, CPDFOptimizeContract.grayscaleImageOptions),
      monochromeImageOptions:
          _image(json, CPDFOptimizeContract.monochromeImageOptions),
      colorSpaceConvert: convert is Map
          ? CPDFColorSpaceConvertOptions.fromJson(convert)
          : CPDFOptimizeContract.defaultColorSpaceConvert,
    );
  }

  static CPDFOptimizeImageOptions _image(
      Map<dynamic, dynamic> json, String key) {
    final fallback = CPDFOptimizeContract.defaultImageOptions[key]!;
    final value = json[key];
    return value is Map
        ? CPDFOptimizeImageOptions.fromJson(value, fallback: fallback)
        : fallback;
  }

  /// Returns the first contract violation of these options, or `null` when
  /// they can be sent to the native side.
  ///
  /// `CPDFDocument.optimizeToFile` calls it before touching the channel and
  /// reports a violation as `INVALID_OPTIMIZE_OPTIONS`.
  ///
  /// Since v3.3.0
  String? validate() => CPDFOptimizeContract.validate(toJson());

  CPDFOptimizeOptions copyWith({
    Set<CPDFOptimizeFlag>? flags,
    double? imageQuality,
    CPDFOptimizeImageOptions? colorImageOptions,
    CPDFOptimizeImageOptions? grayscaleImageOptions,
    CPDFOptimizeImageOptions? monochromeImageOptions,
    CPDFColorSpaceConvertOptions? colorSpaceConvert,
  }) {
    return CPDFOptimizeOptions._(
      flags: flags ?? this.flags,
      // Explicit flags replace the whole mask, unknown native bits included.
      unknownFlagBits: flags == null ? _unknownFlagBits : 0,
      imageQuality: imageQuality ?? this.imageQuality,
      colorImageOptions: colorImageOptions ?? this.colorImageOptions,
      grayscaleImageOptions:
          grayscaleImageOptions ?? this.grayscaleImageOptions,
      monochromeImageOptions:
          monochromeImageOptions ?? this.monochromeImageOptions,
      colorSpaceConvert: colorSpaceConvert ?? this.colorSpaceConvert,
    );
  }

  @override
  String toString() =>
      'CPDFOptimizeOptions(flags: ${flags.toMask() | _unknownFlagBits}, '
      'imageQuality: $imageQuality)';
}
