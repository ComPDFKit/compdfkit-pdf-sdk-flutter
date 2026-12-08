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

/// Maps a removal outcome to the MethodChannel reply. Kept apart from the
/// removal logic so that logic compiles without Flutter in the native check.
extension CPDFEditAreaRemoval {

    /// The MethodChannel reply: a Bool for a valid request, a FlutterError otherwise.
    static func reply(_ outcome: Outcome) -> Any {
        switch outcome {
        case .removed:
            return true
        case .notFound:
            return false
        case let .invalidPage(pageIndex, pageCount):
            return FlutterError(
                code: CPDFChannelErrors.invalidArgument,
                message: "Method remove_edit_area received page_index \(pageIndex), expected 0..<\(pageCount).",
                details: CPDFDocumentMethods.removeEditArea.name)
        case .noDocument:
            return FlutterError(
                code: "REMOVE_EDIT_AREA_FAIL",
                message: "document is nil",
                details: CPDFDocumentMethods.removeEditArea.name)
        }
    }
}
