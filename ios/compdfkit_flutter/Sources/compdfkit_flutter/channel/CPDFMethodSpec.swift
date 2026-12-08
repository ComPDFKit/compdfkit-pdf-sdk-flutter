//
//  Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
//  THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
//  AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
//  UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
//  This notice may not be removed from this file.
//

import Foundation

/// How a MethodChannel call carries its arguments.
enum CPDFArgumentKind {
    case none
    case value
    case map
    case json
}

/// Native platforms that implement a MethodChannel method.
enum CPDFChannelPlatform {
    case android
    case ios
}

/// Describes one MethodChannel method: its name and the argument keys the
/// native handlers read. Generated in `CPDFChannelContract.swift`.
struct CPDFMethodSpec {
    let name: String
    let arguments: CPDFArgumentKind
    let required: [String]
    let optional: [String]
    let platforms: [CPDFChannelPlatform]

    /// Every key the handlers may read for this method.
    var keys: [String] {
        return required + optional
    }
}
