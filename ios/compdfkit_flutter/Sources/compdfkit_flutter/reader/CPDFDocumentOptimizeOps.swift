//
//  CPDFDocumentOptimizeOps.swift
//  compdfkit_flutter
//
//  Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
//  THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
//  AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
//  UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
//  This notice may not be removed from this file.
//
import Foundation
import Flutter
import ComPDFKit
import ComPDFKit_Tools

/// Handles document optimization, i.e. compression, on iOS. It mirrors Android
/// `DocumentOptimizeOps`: same channel methods, payload keys and error codes. Defaults and
/// ranges are not repeated here; they live in the Dart `CPDFOptimizeContract`.
///
/// The native entry point is `CPDFOptimizeOption.optimizeAndSaveAsCopy(withPath:...)`. It is the
/// only iOS entry point that honours every option the channel carries (flags, image quality, the
/// color / grayscale / monochrome image settings and the ICC conversion) and reports timings.
///
/// The core optimizes the opened document itself before it serializes the copy, so the document
/// in memory holds the optimized content afterwards. Android closes the document for that reason;
/// iOS does not, which would let a later save overwrite the source file with the optimized
/// content. Every run that reached the native call therefore reloads the document from its source
/// file, exactly like Android does.
///
/// The SDK posts page progress as a global notification that does not say which document it
/// belongs to, so only one run may be in flight across all documents. Android only enforces one
/// run per document.
final class CPDFDocumentOptimizeOps {

    private static let errorDocumentInvalid = "DOCUMENT_INVALID"
    private static let errorInvalidOutputPath = "INVALID_OUTPUT_PATH"
    private static let errorInvalidOptions = "INVALID_OPTIMIZE_OPTIONS"
    private static let errorAlreadyRunning = "OPTIMIZE_ALREADY_RUNNING"
    private static let errorOptimizeFailed = "OPTIMIZE_FAILED"
    private static let errorRestoreFailed = "OPTIMIZE_RESTORE_FAILED"

    /// `CPDF_COMP_ALG` raw values from `CPDFOptimizeOption.h`. Raw values keep this independent
    /// of how Swift names the imported C enum cases.
    private static let algJpeg2000 = CPDF_COMP_ALG(rawValue: 1)!
    private static let algJpeg = CPDF_COMP_ALG(rawValue: 2)!
    private static let algJbig2 = CPDF_COMP_ALG(rawValue: 3)!

    /// Compatibility policy for the algorithms iOS cannot encode.
    ///
    /// `CPDF_COMP_ALG` has no `none` or `run_length`. The Android JNI layer hands those to the
    /// core, which then keeps the encoder of the image class: JPEG 2000 for color and grayscale,
    /// JBIG2 for monochrome. iOS reproduces that per image class so the same payload produces the
    /// same output on both platforms. This is not a default for a missing value, those live in
    /// the Dart `CPDFOptimizeContract` only; `test/document/optimize/cpdf_optimize_contract_test.dart`
    /// pins this table.
    private static let unsupportedAlgorithmPolicy: [String: CPDF_COMP_ALG] = [
        "color_image_options": algJpeg2000,
        "grayscale_image_options": algJpeg2000,
        "monochrome_image_options": algJbig2,
    ]

    private static let progressNotification =
        NSNotification.Name("CPDFDocumentOptimizeProgressDidUpdateNotification")

    private static let lock = NSLock()
    /// The option object of the run currently in flight, used by `cancel`.
    private static var running: CPDFOptimizeOption?

    private struct OptionsError: Error {
        let message: String
    }

    /// The SDK refused to create its option object; not a problem with the payload.
    private struct NativeOptionError: Error {}

    // MARK: - Channel entry points

    static func getOptimizeOptions(document: CPDFDocument?, result: FlutterResult) {
        guard document != nil else {
            result(FlutterError(code: errorDocumentInvalid, message: "The document is released or invalid.", details: nil))
            return
        }
        // The SDK getters return zeroed image options until they are set explicitly, so there is
        // nothing meaningful to report. An empty map tells the Dart contract to use its defaults.
        result([String: Any]())
    }

    /// Requests cancellation of the run in flight. Doing nothing when no run is in flight keeps
    /// the Dart side free of "is one running" bookkeeping, as on Android.
    static func cancel(result: FlutterResult) {
        lock.lock()
        let option = running
        lock.unlock()
        option?.isCanceled = true
        result(nil)
    }

    static func optimizeToFile(plugin: CPDFDocumentPlugin, call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let document = plugin.currentDocument else {
            result(FlutterError(code: errorDocumentInvalid, message: "The document is released or invalid.", details: nil))
            return
        }
        let info = call.arguments as? [String: Any]
        let outputPath = info?[CPDFChannelKeys.outputPath] as? String ?? ""

        let savePath: String
        switch plugin.validatePdfStandardOutputPath(outputPath, document: document) {
        case .success(let path):
            savePath = path
        case .failure(let error):
            result(FlutterError(code: errorInvalidOutputPath, message: error.message, details: nil))
            return
        }
        guard let sourceURL = document.documentURL else {
            result(FlutterError(
                code: errorDocumentInvalid,
                message: "The document has no source file to restore it from after the run.",
                details: nil))
            return
        }

        let option: CPDFOptimizeOption
        do {
            // Explicit options were completed and validated by the Dart `CPDFOptimizeContract`.
            // Without them the run uses `default_options`, the contract default payload: unlike
            // Android, an iOS document holds no options that could be read, see
            // `getOptimizeOptions`. Both are decoded here, in the call that starts the run, so
            // no cancel can slip in before it exists.
            let payload = info?[CPDFChannelKeys.options] ?? info?[CPDFChannelKeys.defaultOptions]
            option = try decodeOptions(payload, document: document)
        } catch let error as OptionsError {
            result(FlutterError(code: errorInvalidOptions, message: error.message, details: nil))
            return
        } catch is NativeOptionError {
            result(FlutterError(code: errorOptimizeFailed, message: "The native optimize options could not be created.", details: nil))
            return
        } catch {
            result(FlutterError(code: errorInvalidOptions, message: "\(error)", details: nil))
            return
        }
        // `font_subset` is accepted for parity with Android but cannot be honoured yet:
        // optimizeAndSaveAsCopy always writes without font subsetting.

        lock.lock()
        if running != nil {
            lock.unlock()
            result(FlutterError(
                code: errorAlreadyRunning,
                message: "Another optimize run is already in flight. iOS allows one run at a time across all documents.",
                details: nil))
            return
        }
        running = option
        lock.unlock()

        // Pending ink and content edits are committed on the main thread first so they are part
        // of the optimized copy. Like every unsaved change they are still discarded by the
        // reload at the end, which is why callers are told to save first.
        let pdfListView = plugin.readerListView
        if let pdfListView = pdfListView {
            pdfListView.exitDrawing()
            if pdfListView.isEditing() && pdfListView.isEdited() {
                pdfListView.commitEditing()
            }
            if pdfListView.isEditing() {
                pdfListView.endOfEditing()
            }
        }
        let pageIndex = pdfListView?.currentPageIndex ?? 0
        let password = document.password
        let channel = plugin._methodChannel

        // The notification is posted synchronously on the thread running the core, so the
        // counter below is only ever touched from that one thread.
        var pagesProcessed = 0
        let observer = NotificationCenter.default.addObserver(
            forName: progressNotification, object: nil, queue: nil
        ) { notification in
            guard let index = (notification.userInfo?[CPDFOptimizeProgressPageIndexKey] as? NSNumber)?.intValue else {
                return
            }
            pagesProcessed = max(pagesProcessed, index + 1)
            DispatchQueue.main.async {
                channel.invokeMethod(CPDFConstants.onOptimizeProgress, arguments: ["page_index": index])
            }
        }
        option.startProgressMonitor()

        DispatchQueue.global(qos: .userInitiated).async {
            let fileManager = FileManager.default
            if fileManager.fileExists(atPath: savePath) {
                try? fileManager.removeItem(atPath: savePath)
            }
            var stepsUs: Int64 = 0
            var saveUs: Int64 = 0
            let ok = option.optimizeAndSaveAsCopy(
                withPath: savePath, stepsMicroseconds: &stepsUs, saveMicroseconds: &saveUs)
            let cancelled = option.isCanceled
            if !ok && fileManager.fileExists(atPath: savePath) {
                // Never leave a partial copy behind.
                try? fileManager.removeItem(atPath: savePath)
            }
            let processed = pagesProcessed

            DispatchQueue.main.async {
                NotificationCenter.default.removeObserver(observer)
                let restoreError = restore(
                    plugin: plugin, sourceURL: sourceURL, password: password, pageIndex: pageIndex)

                var failure: String?
                if !ok && !cancelled {
                    failure = "The optimize run failed."
                }
                if let restoreError = restoreError {
                    // A failed reload outranks whatever else went wrong: the opened document
                    // still holds the optimized content, so saving it would overwrite the source.
                    result(FlutterError(
                        code: errorRestoreFailed,
                        message: failure.map { "\($0) \(restoreError)" } ?? restoreError,
                        details: nil))
                } else if let failure = failure {
                    result(FlutterError(code: errorOptimizeFailed, message: failure, details: ["document_restored": true]))
                } else {
                    result([
                        "ok": ok,
                        "cancelled": cancelled,
                        "pages_processed": processed,
                        "steps_us": Int(stepsUs),
                        "save_us": Int(saveUs),
                    ] as [String: Any])
                }

                // Released last, after the result and the reload, so a follow-up run cannot
                // start while this one is still restoring the document.
                lock.lock()
                running = nil
                lock.unlock()
            }
        }
    }

    // MARK: - Restore

    /// Reopens the document from its source file and hands it to the plugin and the reader.
    ///
    /// - Returns: `nil` when the document was restored, otherwise why it was not.
    private static func restore(
        plugin: CPDFDocumentPlugin, sourceURL: URL, password: String?, pageIndex: Int
    ) -> String? {
        let warning = "Do not save it, the source file would be overwritten with the optimized content."
        guard let reloaded = CPDFDocument(url: sourceURL) else {
            return "The optimized document could not be reloaded from its original source. \(warning)"
        }
        if reloaded.isLocked {
            guard let password = password, !password.isEmpty, reloaded.unlock(withPassword: password) else {
                return "The optimized document could not be unlocked after reloading it. \(warning)"
            }
        }
        if let error = reloaded.error as NSError? {
            return "The optimized document could not be reloaded from its original source (native code \(error.code)). \(warning)"
        }
        plugin.replaceDocument(reloaded)
        if let pdfListView = plugin.readerListView {
            pdfListView.document = reloaded
            if reloaded.pageCount > 0 {
                pdfListView.go(toPageIndex: min(pageIndex, Int(reloaded.pageCount) - 1), animated: false)
            }
            pdfListView.setNeedsDisplay()
        }
        return nil
    }

    // MARK: - Codec

    /// Decodes the complete payload produced by the Dart `CPDFOptimizeContract`.
    ///
    /// Defaults, ranges and the meaning of a missing entry live in that contract only. This
    /// decoder neither fills in missing entries nor re-validates ranges: a missing or mistyped
    /// entry means the payload did not come from the contract and is rejected.
    ///
    /// `imageQuality` is applied before the three image settings because its setter overwrites
    /// their quality; a per class quality therefore wins, as in the Android JNI layer.
    private static func decodeOptions(_ payload: Any?, document: CPDFDocument) throws -> CPDFOptimizeOption {
        let map = try requireMap(payload, field: "options")
        let flags = try requireNumber(map, "flags", prefix: "").int32Value
        let imageQuality = try requireNumber(map, "image_quality", prefix: "").floatValue
        let color = try decodeImageOptions(map["color_image_options"], field: "color_image_options")
        let grayscale = try decodeImageOptions(map["grayscale_image_options"], field: "grayscale_image_options")
        let monochrome = try decodeImageOptions(map["monochrome_image_options"], field: "monochrome_image_options")
        let convertMap = try requireMap(map["color_space_convert"], field: "color_space_convert")
        let iccData: Data?
        switch convertMap["icc_data"] {
        case nil, is NSNull:
            iccData = nil
        case let typed as FlutterStandardTypedData:
            iccData = typed.data
        default:
            throw OptionsError(message: "color_space_convert.icc_data must be bytes.")
        }
        guard let rgbToCmyk = convertMap["rgb_to_cmyk"] as? Bool else {
            throw OptionsError(message: "color_space_convert.rgb_to_cmyk is missing.")
        }
        // C enums imported into Swift accept any raw value, so a combined mask is kept as is.
        guard let optimizeFlag = CPDF_OPTIMIZE_FLAG(rawValue: flags) else {
            throw OptionsError(message: "flags is not a valid mask.")
        }

        guard let option = CPDFOptimizeOption(document: document) else {
            throw NativeOptionError()
        }
        option.optimizeflag = optimizeFlag
        option.imageQuality = imageQuality
        option.col_imageOption = color
        option.gra_imageOption = grayscale
        option.mon_imageOption = monochrome
        option.iccProfileData = (iccData?.isEmpty ?? true) ? nil : iccData
        option.rgbToCMYK = rgbToCmyk
        return option
    }

    private static func decodeImageOptions(_ payload: Any?, field: String) throws -> CPDFOptimizeImageOption {
        let map = try requireMap(payload, field: field)
        let prefix = "\(field)."
        guard let value = map["compress_algorithm"] as? String else {
            throw OptionsError(message: "\(prefix)compress_algorithm is missing.")
        }
        return CPDFOptimizeImageOption(
            uperPpi: try requireNumber(map, "upper_ppi", prefix: prefix).int32Value,
            targetPpi: try requireNumber(map, "target_ppi", prefix: prefix).int32Value,
            compAlg: try algorithm(from: value, field: field),
            quality: try requireNumber(map, "quality", prefix: prefix).int32Value,
            blockSize: try requireNumber(map, "block_size", prefix: prefix).int32Value)
    }

    private static func requireMap(_ payload: Any?, field: String) throws -> [String: Any] {
        guard let map = payload as? [String: Any] else {
            throw OptionsError(message: "\(field) must be a map.")
        }
        return map
    }

    private static func requireNumber(_ map: [String: Any], _ key: String, prefix: String) throws -> NSNumber {
        guard let number = map[key] as? NSNumber else {
            throw OptionsError(message: "\(prefix)\(key) is missing.")
        }
        return number
    }

    /// Maps the channel algorithm onto `CPDF_COMP_ALG` the way the Android JNI layer maps it onto
    /// the core: `flate` becomes JPEG 2000, and `none` / `run_length` keep the default algorithm
    /// of the image class. The wire format carries strings because the two SDKs number the
    /// algorithms differently.
    private static func algorithm(from value: String, field: String) throws -> CPDF_COMP_ALG {
        switch value {
        case "jpeg2000", "flate":
            return algJpeg2000
        case "jpeg":
            return algJpeg
        case "jbig2":
            return algJbig2
        case "none", "run_length":
            guard let kept = unsupportedAlgorithmPolicy[field] else {
                throw OptionsError(message: "\(field) has no policy for compress_algorithm \(value).")
            }
            return kept
        default:
            throw OptionsError(message: "Unknown \(field).compress_algorithm: \(value)")
        }
    }

    private static func encodeImageOptions(_ options: CPDFOptimizeImageOption) -> [String: Any] {
        return [
            "upper_ppi": Int(options.uperPpi),
            "target_ppi": Int(options.targetPpi),
            "quality": Int(options.quality),
            "block_size": Int(options.blockSize),
            "compress_algorithm": channelValue(options.compAlg),
        ]
    }

    private static func channelValue(_ algorithm: CPDF_COMP_ALG) -> String {
        switch algorithm.rawValue {
        case algJpeg2000.rawValue:
            return "jpeg2000"
        case algJpeg.rawValue:
            return "jpeg"
        case algJbig2.rawValue:
            return "jbig2"
        default:
            return "none"
        }
    }
}
