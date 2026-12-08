// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/services.dart';

/// How a MethodChannel call carries its arguments.
enum CPDFArgumentKind {
  /// The call sends no arguments.
  none,

  /// The call sends a single scalar or list value.
  value,

  /// The call sends a map whose keys are exactly the declared keys.
  map,

  /// The call sends a model `toJson()` map. Declared keys must be present;
  /// other model fields are allowed.
  json,
}

/// Native platforms that implement a MethodChannel method.
enum CPDFChannelPlatform { android, ios }

/// Describes one MethodChannel method: its name and the argument keys the
/// native handlers read.
///
/// Specs are generated from `tool/channel_contract/cpdf_channel_contract.json`
/// together with the Android and iOS copies, so the three sides cannot drift.
class CPDFMethodSpec {
  const CPDFMethodSpec(
    this.name, {
    this.arguments = CPDFArgumentKind.none,
    this.required = const <String>[],
    this.optional = const <String>[],
    this.platforms = const <CPDFChannelPlatform>[
      CPDFChannelPlatform.android,
      CPDFChannelPlatform.ios,
    ],
  });

  /// The MethodChannel method name.
  final String name;

  /// The shape of the call arguments.
  final CPDFArgumentKind arguments;

  /// Keys that must be present in a map or json argument.
  final List<String> required;

  /// Keys that may be omitted from a map or json argument.
  final List<String> optional;

  /// Native platforms that handle this method.
  final List<CPDFChannelPlatform> platforms;

  /// Every key the native handlers may read for this method.
  List<String> get keys => <String>[...required, ...optional];

  /// Checks [arguments] against this spec and returns them unchanged.
  ///
  /// Throws an [ArgumentError] when a required key is missing, when a map
  /// call carries an undeclared key, or when a call without arguments
  /// receives some.
  Object? check(Object? arguments) {
    switch (this.arguments) {
      case CPDFArgumentKind.none:
        if (arguments != null) {
          throw ArgumentError.value(
            arguments,
            name,
            'Method $name does not take arguments.',
          );
        }
        return arguments;
      case CPDFArgumentKind.value:
        return arguments;
      case CPDFArgumentKind.map:
      case CPDFArgumentKind.json:
        if (arguments is! Map) {
          throw ArgumentError.value(
            arguments,
            name,
            'Method $name expects a map argument.',
          );
        }
        final missing =
            required.where((key) => !arguments.containsKey(key)).toList();
        if (missing.isNotEmpty) {
          throw ArgumentError.value(
            arguments,
            name,
            'Method $name is missing required keys: ${missing.join(', ')}.',
          );
        }
        if (this.arguments == CPDFArgumentKind.map) {
          final allowed = keys.toSet();
          final unknown =
              arguments.keys.where((key) => !allowed.contains(key)).toList();
          if (unknown.isNotEmpty) {
            throw ArgumentError.value(
              arguments,
              name,
              'Method $name received undeclared keys: ${unknown.join(', ')}.',
            );
          }
        }
        return arguments;
    }
  }

  @override
  String toString() => 'CPDFMethodSpec($name)';
}

/// Invokes MethodChannel methods through their [CPDFMethodSpec].
extension CPDFMethodChannelInvoker on MethodChannel {
  /// Validates [arguments] against [spec] and invokes `spec.name`.
  ///
  /// The method name and argument values sent to the platform are exactly
  /// what a direct [invokeMethod] call with the same values would send.
  Future<T?> invokeSpec<T>(CPDFMethodSpec spec, [Object? arguments]) {
    return invokeMethod<T>(spec.name, spec.check(arguments));
  }
}
