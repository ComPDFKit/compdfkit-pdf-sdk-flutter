//
//  Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
//  THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
//  AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
//  UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
//  This notice may not be removed from this file.
//

import Flutter
import Foundation

/// Validates MethodChannel calls against their `CPDFMethodSpec` and maps
/// failures to `FlutterError`s with the shared error code.
enum CPDFCallDecoder {

    /// Returns nil when `call.arguments` matches `spec`, otherwise the error to report.
    static func validate(_ call: FlutterMethodCall, spec: CPDFMethodSpec) -> FlutterError? {
        guard let message = CPDFContractValidator.validate(call.arguments, spec: spec) else {
            return nil
        }
        return FlutterError(
            code: CPDFChannelErrors.invalidArgument,
            message: message,
            details: spec.name)
    }

    /// Decodes `call` against `spec`, reporting an argument error to `result`
    /// and returning nil when the call does not match.
    static func decode(
        _ call: FlutterMethodCall,
        spec: CPDFMethodSpec,
        result: FlutterResult
    ) -> CPDFCallArgs? {
        if let error = validate(call, spec: spec) {
            result(error)
            return nil
        }
        return CPDFCallArgs(spec: spec, raw: call.arguments)
    }
}
