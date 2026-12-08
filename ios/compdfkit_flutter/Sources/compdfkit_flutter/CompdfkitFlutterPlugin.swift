//  Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
//  THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
//  AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
//  UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
//  This notice may not be removed from this file.

import Flutter
import UIKit
import UniformTypeIdentifiers
import ComPDFKit
import ComPDFKit_Tools

// NOTE: Wrap the deprecated legacy online license API behind a private protocol to avoid Objective-C bridging files (SwiftPM forbids mixed-language targets).
private protocol CPDFLegacyOnlineLicenseVerifying {
    func verifyLegacyOnlineLicense(
        _ license: String?,
        completionHandler: @escaping CPDFLicenseCompletionHandler
    )
}

private struct CPDFLegacyOnlineLicenseVerifier: CPDFLegacyOnlineLicenseVerifying {
    @available(*, deprecated)
    func verifyLegacyOnlineLicense(
        _ license: String?,
        completionHandler: @escaping CPDFLicenseCompletionHandler
    ) {
        CPDFKit.verify(withOnlineLicense: license, completionHandler: completionHandler)
    }
}

public class CompdfkitFlutterPlugin: NSObject, FlutterPlugin, CPDFViewBaseControllerDelete, UIDocumentPickerDelegate {

    public var messager : FlutterBinaryMessenger?
    
    private var _reuslt: FlutterResult?
    
    private var pdfViewController: CPDFViewController?
    private weak var flutterViewController: UIViewController?

    static func activeWindow() -> UIWindow? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return scenes.first { $0.activationState == .foregroundActive && $0.keyWindow != nil }?.keyWindow
            ?? UIApplication.shared.delegate?.window ?? nil
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel.init(name: "com.compdfkit.flutter.plugin", binaryMessenger: registrar.messenger())

        let instance = CompdfkitFlutterPlugin()
        instance.messager = registrar.messenger()
        instance.flutterViewController = registrar.viewController
        registrar.addMethodCallDelegate(instance, channel: channel)

        let factory = CPDFViewCtrlFactory(messenger: registrar.messenger())
        registrar.register(factory, withId: "com.compdfkit.flutter.ui.pdfviewer")
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        if let spec = CPDFSdkMethods.find(call.method),
           CPDFCallDecoder.decode(call, spec: spec, result: result) == nil {
            return
        }
        switch call.method {
        case "sdk_version_code":
            result(CPDFKit.sharedInstance().versionNumber)
        case "init_sdk":
            let initInfo = call.arguments as? [String: Any]
            let key = initInfo?[CPDFChannelKeys.key] ?? ""
            let code = CPDFKit.verify(withKey: key as? String)
            print("Code \(code)")
            result(code == CPDFKitLicenseCode.success)
        case "init_sdk_keys":
            let initInfo = call.arguments as? [String: Any]
            let key = initInfo?[CPDFChannelKeys.iosOnlineLicense] ?? ""
            let verifier: CPDFLegacyOnlineLicenseVerifying = CPDFLegacyOnlineLicenseVerifier()
            verifier.verifyLegacyOnlineLicense(key as? String) { code, message in
                print("Code: \(code), Message:\(String(describing: message))")
                result(code == CPDFKitOnlineLicenseCode.success)
            }
        case "init_sdk_with_path":
            let licensePathArg = call.arguments as? String ?? ""
            var licensePathToUse: String? = nil

            if FileManager.default.fileExists(atPath: licensePathArg) {
                licensePathToUse = licensePathArg
            } else {
                let fileName = (licensePathArg as NSString).deletingPathExtension
                let fileExtension = (licensePathArg as NSString).pathExtension
                licensePathToUse = Bundle.main.path(forResource: fileName, ofType: fileExtension)
            }

            guard let validLicensePath = licensePathToUse else {
                print("License file not found.")
                result(FlutterError(code: "LICENSE_NOT_FOUND", message: "License file path is invalid.", details: nil))
                return
            }
            CPDFKit.verify(withPath: validLicensePath) { code, message in
                print("Code: \(code), Message: \(String(describing: message))")
                result(code == CPDFKitOnlineLicenseCode.success)
            }
        case "sdk_build_tag":
            result("iOS build tag:\(CPDFKit.sharedInstance().buildNumber)")
        case "open_document":
            let initInfo = call.arguments as? [String: Any]
            let jsonString = initInfo?[CPDFChannelKeys.configuration] ?? ""
            _ = initInfo?[CPDFChannelKeys.password] ?? ""
            let path = initInfo?[CPDFChannelKeys.document] as? String ?? ""
            let document = NSURL(fileURLWithPath: path)
            
            var success = false
            var documentPath = path
            
            let homeDiectory = NSHomeDirectory()
            let bundlePath = Bundle.main.bundlePath
                
            if path.hasPrefix(bundlePath) {
                let fileManager = FileManager.default
                let samplesFilePath = NSHomeDirectory().appending("/Documents/Files")
                let fileName = document.lastPathComponent ?? ""
                let docsFilePath = samplesFilePath + "/" + fileName
                
                if !fileManager.fileExists(atPath: samplesFilePath) {
                    try? FileManager.default.createDirectory(atPath: samplesFilePath, withIntermediateDirectories: true, attributes: nil)
                }
                
                if !fileManager.fileExists(atPath: docsFilePath) {
                    try? FileManager.default.copyItem(atPath: document.path ?? "", toPath: docsFilePath)
                }
                
                documentPath = docsFilePath
            } else if !path.hasPrefix(homeDiectory) {
                success = document.startAccessingSecurityScopedResource()
            }
            
        
            let jsonDataParse = CPDFJSONDataParse(String: jsonString as? String ?? "")
            guard let configuration = jsonDataParse.configuration else { return }
            if let rootViewControl = (flutterViewController?.viewIfLoaded?.window ?? Self.activeWindow())?.rootViewController {
                var tRootViewControl = rootViewControl
                
                if let presentedViewController = rootViewControl.presentedViewController {
                    tRootViewControl = presentedViewController
                }
                
                pdfViewController = CPDFViewController(filePath: documentPath, password: nil, configuration: configuration)
                let navController = CNavigationController(rootViewController: pdfViewController!)
                pdfViewController?.delegate = self
                navController.modalPresentationStyle = .fullScreen
                tRootViewControl.present(navController, animated: true)
            }
            
            if success {
                document.stopAccessingSecurityScopedResource()
            }
            result(nil)
        case "get_temporary_directory":
            result(self.getTemporaryDirectory())
            
        case "pick_file":
            let documentPickerViewController = UIDocumentPickerViewController(forOpeningContentTypes: [.pdf], asCopy: false)
            documentPickerViewController.delegate = self
            UIApplication.presentedViewController()?.present(documentPickerViewController, animated: true, completion: nil)
            _reuslt = result
        case "remove_sign_file_list":
            CSignatureManager.sharedManager.removeAllSignatures()
            result(true)
        case "set_import_font_directory":
            let initInfo = call.arguments as? [String: Any]
    
            let dirPath = initInfo?[CPDFChannelKeys.dirPath] as? String ?? ""
        
            let addSysFont = initInfo?[CPDFChannelKeys.addSysFont] as? Bool ?? true
            
            let fileManager = FileManager.default
            let documentDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
            let destinationPath = documentDirectory.appendingPathComponent("Font")

            do {
                if fileManager.fileExists(atPath: destinationPath.path) {
                    try fileManager.removeItem(at: destinationPath)
                }

                try fileManager.copyItem(atPath: dirPath, toPath: destinationPath.path)
                CPDFFont.setImportDir(destinationPath.path, isContainSysFont: addSysFont)
            } catch {
                print("Error copying Font directory: \(error)")
            }
            result(true)
        case "update_import_font_directory":
            let initInfo = call.arguments as? [String: Any]
    
            let dirPath = initInfo?[CPDFChannelKeys.dirPath] as? String ?? ""
        
            let addSysFont = initInfo?[CPDFChannelKeys.addSysFont] as? Bool ?? true
            
            let fileManager = FileManager.default
            let documentDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
            let destinationPath = documentDirectory.appendingPathComponent("chineseFonts")

            do {
                if fileManager.fileExists(atPath: destinationPath.path) {
                    try fileManager.removeItem(at: destinationPath)
                }

                try fileManager.copyItem(atPath: dirPath, toPath: destinationPath.path)
                let reloadResult = CPDFFont.reloadImportDir(destinationPath.path, isContainSysFont: addSysFont)
                result(reloadResult)
            } catch {
                result(FlutterError(code: "UPDATE_FONT_DIR_FAIL", message: "update import font directory fail", details: error))
            }
        case "create_document_plugin":
            let uId = call.arguments as? String ?? "";
            var _ = CPDFDocumentPlugin(uid: uId, binaryMessager: self.messager!)
            result(true)
            break;
        case "create_document":
            guard let uId = call.arguments as? String else {
                result(false)
                return
            }

            guard let document = CPDFDocument.init() else {
                result(false)
                return
            }

            let _ = CPDFDocumentPlugin(
                document: document,
                uid: uId,
                binaryMessager: self.messager!
            )

            result(true)
            break;
        case "get_fonts":
            var fontDicts:[Dictionary<String, Any>] = []
            let familyNames = CPDFFont.familyNames
            familyNames.forEach { familyName in
                var fontDict: Dictionary<String, Any> = [:]
                fontDict["familyName"] = familyName
                let fontNames = CPDFFont.fontNames(forFamilyName: familyName)
                var styleNames = []
                fontNames.forEach { styleName in
                    styleNames.append(styleName)
                }
                fontDict["styleNames"] = styleNames
                fontDicts.append(fontDict)
            }
            result(fontDicts)
        case CPDFConstants.generatePkcs12Certificate:
            guard let args = call.arguments as? [String: Any],
                  let subject = args[CPDFChannelKeys.subject] as? [String: Any],
                  let password = args[CPDFChannelKeys.password] as? String,
                  let outputPath = args[CPDFChannelKeys.outputPath] as? String else {
                result(FlutterError(code: CPDFConstants.errorCodeInvalidCertificateRequest, message: "Certificate request is incomplete", details: nil))
                return
            }
            var info: [String: String] = [:]
            let fields = [("country", "C"), ("state", "ST"), ("locality", "L"), ("organization", "O"), ("organizational_unit", "OU"), ("common_name", "CN"), ("email", "emailAddress")]
            for (key, nativeKey) in fields {
                if let value = subject[key] as? String, !value.isEmpty { info[nativeKey] = value }
            }
            let usage = (args[CPDFChannelKeys.usage] as? NSNumber)?.intValue ?? 1
            DispatchQueue.global(qos: .userInitiated).async {
                let success = CPDFSignature.generatePKCS12Cert(withInfo: info, password: password, toPath: outputPath, certUsage: CPDFCertUsage(rawValue: usage) ?? .digSig)
                DispatchQueue.main.async { result(success) }
            }
        case CPDFConstants.checkPkcs12CertificatePassword:
            let args = call.arguments as? [String: Any]
            let path = args?[CPDFChannelKeys.path] as? String ?? ""
            let password = args?[CPDFChannelKeys.password] as? String ?? ""
            DispatchQueue.global(qos: .userInitiated).async {
                let certificate = CPDFSignatureCertificate(pkcs12Path: path, password: password)
                DispatchQueue.main.async { result(certificate != nil) }
            }
        case CPDFConstants.loadPkcs12Certificate:
            let args = call.arguments as? [String: Any]
            let path = args?[CPDFChannelKeys.path] as? String ?? ""
            let password = args?[CPDFChannelKeys.password] as? String ?? ""
            DispatchQueue.global(qos: .userInitiated).async {
                let certificate = CPDFSignatureCertificate(pkcs12Path: path, password: password)
                var value: [String: Any]? = nil
                if let certificate = certificate {
                    certificate.checkIsTrusted()
                    value = [
                        "version": certificate.version as Any? ?? NSNull(),
                        "serial_number": certificate.serialNumber as Any? ?? NSNull(),
                        "key_type": "",
                        "signature_algorithm": certificate.signatureAlgorithmOID as Any? ?? NSNull(),
                        "issuer": certificate.issuer as Any? ?? NSNull(),
                        "subject": certificate.subject as Any? ?? NSNull(),
                        "valid_from": ISO8601DateFormatter().string(from: certificate.validityStarts),
                        "valid_to": ISO8601DateFormatter().string(from: certificate.validityEnds),
                        "sha1_digest": certificate.sha1Digest as Any? ?? NSNull(),
                        "md5_digest": certificate.md5Digest as Any? ?? NSNull(),
                        "is_trusted": certificate.isTrusted
                    ]
                }
                DispatchQueue.main.async { result(value) }
            }
        case CPDFConstants.configureTrustedCertificateDirectories:
            result(FlutterError(
                code: CPDFConstants.errorCodeUnsupportedCertificateDirectoryConfiguration,
                message: "iOS manages certificate directories inside the application sandbox",
                details: nil
            ))
        case CPDFConstants.addTrustedCertificate:
            let args = call.arguments as? [String: Any]
            let path = args?[CPDFChannelKeys.path] as? String ?? ""
            let password = args?[CPDFChannelKeys.password] as? String ?? ""
            DispatchQueue.global(qos: .userInitiated).async {
                let certificate = CPDFSignatureCertificate(pkcs12Path: path, password: password)
                let success = certificate?.addToTrustedCertificates() ?? false
                DispatchQueue.main.async { result(success) }
            }
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    func getTemporaryDirectory() -> String {
        let paths = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true)
        return paths.first ?? ""
    }
    
    // MARK: - CPDFViewBaseControllerDelete
    
    public func PDFViewBaseControllerDissmiss(_ baseControllerDelete: CPDFViewBaseController) {
        baseControllerDelete.dismiss(animated: true)
    }
    
    // MARK: - UIDocumentPickerDelegate
    
    public func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        let fileUrlAuthozied = urls.first?.startAccessingSecurityScopedResource() ?? false
        if fileUrlAuthozied {
            let filePath = urls.first?.path ?? ""
            _reuslt?(filePath)
        }
    }
    
}
