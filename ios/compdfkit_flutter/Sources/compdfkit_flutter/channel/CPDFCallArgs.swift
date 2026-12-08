//
//  Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
//  THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
//  AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
//  UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
//  This notice may not be removed from this file.
//

import Foundation

/// Arguments of one MethodChannel call, read through the contract keys.
struct CPDFCallArgs {
    let spec: CPDFMethodSpec
    let raw: Any?

    /// The arguments as a map, or nil when the call did not send one.
    var map: [String: Any]? {
        return raw as? [String: Any]
    }

    /// True when the call carries a non-null value for `key`.
    func has(_ key: String) -> Bool {
        return map?[key] != nil
    }

    /// Reads `key` as `T`, returning `defaultValue` when it is absent or of another type.
    func value<T>(_ key: String, default defaultValue: T) -> T {
        return (map?[key] as? T) ?? defaultValue
    }

    /// Reads `key` as `T`, returning nil when it is absent or of another type.
    func optional<T>(_ key: String) -> T? {
        return map?[key] as? T
    }

    /// Reads `key` as an integer, accepting any numeric value.
    func int(_ key: String, default defaultValue: Int) -> Int {
        return (map?[key] as? NSNumber)?.intValue ?? defaultValue
    }
}

/// Checks call arguments against a `CPDFMethodSpec` without depending on Flutter.
enum CPDFContractValidator {

    /// Returns nil when `arguments` match `spec`, otherwise the failure message.
    /// Optional keys may be absent; required keys must be present.
    static func validate(_ arguments: Any?, spec: CPDFMethodSpec) -> String? {
        switch spec.arguments {
        case .map, .json:
            guard let map = arguments as? [String: Any] else {
                return "Method \(spec.name) expects a map argument."
            }
            for key in spec.required where !map.keys.contains(key) {
                return "Method \(spec.name) is missing required key '\(key)'."
            }
            return nil
        case .none, .value:
            return nil
        }
    }
}
