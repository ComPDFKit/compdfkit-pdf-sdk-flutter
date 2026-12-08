//
//  Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
//  THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
//  AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
//  UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
//  This notice may not be removed from this file.
//

import Foundation

/// One edit area as seen by `CPDFEditAreaRemoval`.
struct CPDFEditAreaCandidate {
    /// The id Flutter uses for the area (its memory address).
    let uuid: String
    /// The area's page index, or nil when its page cannot be resolved.
    let pageIndex: Int?
    /// The native area object; removal acts on exactly this object.
    let area: AnyObject
}

/// The reader view that owns the edit area currently being edited.
protocol CPDFEditAreaHost {
    /// The area being edited, or nil when none is selected.
    func editingArea() -> CPDFEditAreaCandidate?

    /// Removes `area`, which `editingArea()` returned and the caller verified.
    func remove(_ area: AnyObject)
}

/// Handles `remove_edit_area`: validates the page before any `UInt` conversion,
/// removes only an area whose uuid and resolved page both match the request,
/// and reports whether an area was actually removed.
enum CPDFEditAreaRemoval {

    /// The result of one removal request.
    enum Outcome: Equatable {
        /// The matching area was removed.
        case removed
        /// No selected area matches both the uuid and the page.
        case notFound
        /// The page index is outside `0..<pageCount`.
        case invalidPage(Int, pageCount: Int)
        /// The plugin has no open document.
        case noDocument
    }

    /// Removes the selected area when its uuid and page match the request.
    ///
    /// - Parameters:
    ///   - pageIndex: The page named by the request, as sent by Flutter.
    ///   - uuid: The id of the area to remove.
    ///   - pageCount: The document's page count, or nil when no document is open.
    ///   - host: The reader view, or nil when no reader is attached.
    static func remove(
        pageIndex: Int,
        uuid: String,
        pageCount: Int?,
        host: CPDFEditAreaHost?
    ) -> Outcome {
        guard let pageCount = pageCount else {
            return .noDocument
        }
        guard pageIndex >= 0 && pageIndex < pageCount else {
            return .invalidPage(pageIndex, pageCount: pageCount)
        }
        guard let host = host, let candidate = host.editingArea(), candidate.uuid == uuid else {
            return .notFound
        }
        // An area whose page cannot be resolved is never removed: the request
        // names a page, so a match must be confirmed on that page.
        guard let areaPage = candidate.pageIndex, areaPage == pageIndex else {
            return .notFound
        }
        host.remove(candidate.area)
        return .removed
    }
}
