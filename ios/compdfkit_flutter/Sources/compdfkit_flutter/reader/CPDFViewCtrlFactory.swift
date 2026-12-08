//
//  CPDFViewCtrlFactory.swift
//
//  Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
//  THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
//  AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
//  UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
//  This notice may not be removed from this file.


import Flutter
import UIKit
import ComPDFKit
import ComPDFKit_Tools

class CPDFViewCtrlFactory: NSObject, FlutterPlatformViewFactory {
    private let messenger: FlutterBinaryMessenger
    
    init(messenger: FlutterBinaryMessenger) {
        self.messenger = messenger
        super.init()
    }
    
    func create(
        withFrame frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?
    ) -> FlutterPlatformView {
        return CPDFViewCtrlFlutter(
            frame: frame,
            viewIdentifier: viewId,
            arguments: args,
            binaryMessenger: messenger)
    }
    
    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        return FlutterStandardMessageCodec.sharedInstance()
    }
}

/// Container view hosting the embedded CNavigationController.
/// Once moved into a window, walks the responder chain to find the host UIViewController and
/// establishes the standard UIKit parent-child controller relationship.
private final class CPDFPlatformContainerView: UIView {
    weak var embeddedController: UIViewController?

    private func parentViewController() -> UIViewController? {
        var responder: UIResponder? = self
        while let next = responder?.next {
            if let vc = next as? UIViewController {
                return vc
            }
            responder = next
        }
        return nil
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil,
              let embedded = embeddedController else {
            return
        }
        if embedded.view.superview !== self {
            embedded.view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(embedded.view)
            NSLayoutConstraint.activate([
                embedded.view.topAnchor.constraint(equalTo: topAnchor),
                embedded.view.bottomAnchor.constraint(equalTo: bottomAnchor),
                embedded.view.leadingAnchor.constraint(equalTo: leadingAnchor),
                embedded.view.trailingAnchor.constraint(equalTo: trailingAnchor),
            ])
        }
        // Establish standard UIKit parent-child containment when a host UIViewController is found; keep the view mounted otherwise to avoid a blank screen.
        if embedded.parent == nil, let parentVC = parentViewController() {
            parentVC.addChild(embedded)
            embedded.didMove(toParent: parentVC)
        }
    }

    func detachEmbeddedController() {
        guard let embedded = embeddedController else {
            return
        }
        if embedded.parent != nil {
            embedded.willMove(toParent: nil)
            embedded.view.removeFromSuperview()
            embedded.removeFromParent()
        } else if embedded.view.superview === self {
            embedded.view.removeFromSuperview()
        }
    }
}

class CPDFViewCtrlFlutter: NSObject, FlutterPlatformView, CPDFViewBaseControllerDelete {
    
    private var pdfViewController : CPDFViewController
    
    private var navigationController : CNavigationController
    
    private var containerView : CPDFPlatformContainerView
    
    private var plugin : CPDFViewCtrlPlugin
    
    private var configuration: CPDFConfiguration?
    
    private var lastReportedPageIndex: Int?
    
    init(
        frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?,
        binaryMessenger messenger: FlutterBinaryMessenger?
    ) {
        // Parses the document path, password, and configuration information
        let initInfo = args as? [String: Any]
        let jsonString = initInfo?["configuration"] ?? ""
        let password = initInfo?["password"] ?? ""
        let path = initInfo?["document"] as? String ?? ""
        let pageIdex = initInfo?["pageIndex"] as? Int ?? 0
        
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
        
        let jsonDataParse = CPDFJSONDataParse(String: jsonString as! String)
        configuration = jsonDataParse.configuration
        configuration?.defaultPageIndex = pageIdex
        
        let imageName = configuration?.watermarkMode.imageName ?? ""
        if !imageName.isEmpty {
            if FileManager.default.fileExists(atPath: imageName) {
                if let image = UIImage(contentsOfFile: imageName) {
                    configuration?.watermarkMode.image = image
                }
            } else {
                if let url = Bundle.main.findImageURL(for: imageName) {
                    if let image = UIImage(contentsOfFile: url.path) {
                        configuration?.watermarkMode.image = image
                    }
                }
            }
        }
        
        let bookmarkImageName = configuration?.bookmarkImageName ?? ""
        if !bookmarkImageName.isEmpty {
            if FileManager.default.fileExists(atPath: bookmarkImageName) {
                if let image = UIImage(contentsOfFile: bookmarkImageName) {
                    configuration?.bookmarkImage = image
                }
            } else {
                if let url = Bundle.main.findImageURL(for: bookmarkImageName) {
                    if let image = UIImage(contentsOfFile: url.path) {
                        configuration?.bookmarkImage = image
                    }
                }
            }
        }
        
        // selectTextLeftImage
        let selectTextLeftImageName = configuration?.selectTextLeftImageName ?? ""
        if !selectTextLeftImageName.isEmpty {
            if FileManager.default.fileExists(atPath: selectTextLeftImageName) {
                if let image = UIImage(contentsOfFile: selectTextLeftImageName) {
                    configuration?.selectTextLeftImage = image
                }
            } else {
                if let url = Bundle.main.findImageURL(for: selectTextLeftImageName) {
                    if let image = UIImage(contentsOfFile: url.path) {
                        configuration?.selectTextLeftImage = image
                    }
                }
            }
        }
        
        // selectTextRightImage
        let selectTextRightImageName = configuration?.selectTextRightImageName ?? ""
        if !selectTextRightImageName.isEmpty {
            if FileManager.default.fileExists(atPath: selectTextRightImageName) {
                if let image = UIImage(contentsOfFile: selectTextRightImageName) {
                    configuration?.selectTextRightImage = image
                }
            } else {
                if let url = Bundle.main.findImageURL(for: selectTextRightImageName) {
                    if let image = UIImage(contentsOfFile: url.path) {
                        configuration?.selectTextRightImage = image
                    }
                }
            }
        }
        
        // rotationAnnotationImage
        let rotationAnnotationImageName = configuration?.rotationAnnotationImageName ?? ""
        if !rotationAnnotationImageName.isEmpty {
            if FileManager.default.fileExists(atPath: rotationAnnotationImageName) {
                if let image = UIImage(contentsOfFile: rotationAnnotationImageName) {
                    configuration?.rotationAnnotationImage = image
                }
            } else {
                if let url = Bundle.main.findImageURL(for: rotationAnnotationImageName) {
                    if let image = UIImage(contentsOfFile: url.path) {
                        configuration?.rotationAnnotationImage = image
                    }
                }
            }
        }
        
        // Create the pdfview controller view
        pdfViewController = CPDFViewController(filePath: documentPath, password: password as? String, configuration: configuration!)
        
        navigationController = CNavigationController(rootViewController: pdfViewController)
        navigationController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        navigationController.view.frame = frame

        containerView = CPDFPlatformContainerView(frame: frame)
        containerView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        containerView.embeddedController = navigationController
        
        plugin = CPDFViewCtrlPlugin(viewId: viewId, binaryMessenger: messenger!, controller: pdfViewController)
        
        super.init()
        
        // Proxy set, but not used
        pdfViewController.delegate = self
        
        navigationController.setViewControllers([pdfViewController], animated: false)
        
        if success {
            document.stopAccessingSecurityScopedResource()
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(annotationsOperationChangeNotification(_:)), name: NSNotification.Name(NSNotification.Name("CPDFListViewAnnotationsOperationChangeNotification").rawValue), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(pageChangedNotification(_:)), name: NSNotification.Name(NSNotification.Name("CPDFViewPageChangedNotification").rawValue), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(pageEditingDidChanged(_:)), name: NSNotification.Name(NSNotification.Name("CPDFPageEditingDidChangedNotification").rawValue), object: nil)
    }
    
    func view() -> UIView {
        return containerView
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        containerView.detachEmbeddedController()
#if DEBUG
        print("====CPDFViewCtrlFlutter==deinit")
#endif
    }
    
    private func getImagePath(forResource imageName: String) -> String? {
        let fileManager = FileManager.default
        let imageExtensions = ["png", "jpg", "jpeg", "gif", "bmp"]
        
        if let resourcePath = Bundle.main.resourcePath,
           let fileList = try? fileManager.contentsOfDirectory(atPath: resourcePath) {
            for file in fileList {
                for ext in imageExtensions {
                    if file.lowercased().hasSuffix(ext) && file.lowercased().contains(imageName.lowercased()) {
                        return resourcePath + "/" + file
                    }
                }
            }
        }
        return nil
    }
    
    // MARK: - Notification
    
    @objc func annotationsOperationChangeNotification(_ notification: Notification) {
        if let sender = notification.object as? NSObject,
           let listView = pdfViewController.pdfListView,
           sender !== listView {
            return
        }
        let canUndo = pdfViewController.pdfListView?.canUndo() ?? false
        let canRedo = pdfViewController.pdfListView?.canRedo() ?? false
        
        plugin._methodChannel.invokeMethod("onAnnotationHistoryChanged", arguments: [
            "canUndo": canUndo,
            "canRedo": canRedo
        ])
    }
    
    @objc func pageChangedNotification(_ notification: Notification) {
        guard let pdfview = notification.object as? CPDFView,
              let listView = pdfViewController.pdfListView,
              pdfview === listView else {
            return
        }
        // Only query and dispatch the content-editing undo stack while in editing mode to avoid redundant main-thread overhead during normal page scrolling.
        guard listView.isEditing() else {
            return
        }
        let canUndo = pdfview.canEditTextUndo()
        let canRedo = pdfview.canEditTextRedo()
        let pageIndex = pdfview.currentPageIndex
        
        plugin._methodChannel.invokeMethod("onContentEditorHistoryChanged", arguments: [
            "pageIndex": pageIndex,
            "canUndo": canUndo,
            "canRedo": canRedo
        ])
    }
    
    @objc func pageEditingDidChanged(_ notification: Notification) {
        guard let page = notification.object as? CPDFPage,
              let listView = pdfViewController.pdfListView,
              page.document === listView.document else {
            return
        }
        
        let canUndo = listView.canEditTextUndo()
        let canRedo = listView.canEditTextRedo()
        let pageIndex = page.pageIndexInteger
        
        plugin._methodChannel.invokeMethod("onContentEditorHistoryChanged", arguments: [
            "pageIndex": pageIndex,
            "canUndo": canUndo,
            "canRedo": canRedo
        ])
    }
    
    // MARK: - CPDFViewBaseControllerDelete
    
    public func PDFViewBaseControllerDissmiss(_ baseControllerDelete: CPDFViewBaseController) {
        baseControllerDelete.dismiss(animated: true)
        plugin._methodChannel.invokeMethod("onIOSClickBackPressed", arguments: nil)
    }
    
    func PDFViewBaseControllerDigitalSignatureDone(_ baseController: CPDFViewBaseController) {
        
    }
    
    func PDFViewBaseController(_ baseController: CPDFViewBaseController, SaveState success: Bool) {
        if success {
            plugin._methodChannel.invokeMethod("saveDocument", arguments: nil)
        }
    }
    
    func PDFViewBaseController(_ baseController: CPDFViewBaseController, currentPageIndex index: Int) {
        if lastReportedPageIndex == index {
            return
        }
        lastReportedPageIndex = index
        plugin._methodChannel.invokeMethod("onPageChanged", arguments: ["pageIndex": index])
    }
    
    func PDFViewBaseControllerPageEditBack(_ baseController: CPDFViewBaseController) {
        plugin._methodChannel.invokeMethod("onPageEditDialogBackPress", arguments: nil)
    }
    
    func PDFViewBaseController(_ baseController: CPDFViewBaseController, HiddenState state: Bool) {
        plugin._methodChannel.invokeMethod("onFullScreenChanged", arguments: state)
    }
    
    func PDFViewBaseController(_ baseController: CPDFViewBaseController, LoadState success: Bool) {
        if success {
            self.plugin._methodChannel.invokeMethod("onDocumentIsReady", arguments: nil)
        }
    }
    
    func PDFViewBaseControllerTouchEnded(_ baseController: CPDFViewBaseController) {
        self.plugin._methodChannel.invokeMethod("onTapMainDocArea", arguments: nil)
    }
    
    func PDFViewBaseControllerAnndotationAdded(_ baseController: CPDFViewBaseController, forAnnotation annotation: CPDFAnnotation) {
        // Only parse and send data when event is subscribed
        guard plugin.subscribedEvents.contains("annotationsCreated") else { return }
        
        let page = annotation.page
        let pageUtil = CPDFPageUtil(page: page)
        pageUtil.pageIndex = Int(page?.pageIndexInteger ?? 0)
        
        let dict = pageUtil.getAnnotation(FormAnnotation: annotation)
        self.plugin._methodChannel.invokeMethod("annotationsCreated", arguments: dict)
    }
    
    func PDFViewBaseControllerPencilDrawingCompleted(_ baseController: CPDFViewBaseController, pageIndex: Int) {
        guard plugin.subscribedEvents.contains("pencilDrawingCompleted") else { return }

        self.plugin._methodChannel.invokeMethod("pencilDrawingCompleted", arguments: [
            "type": "pencil",
            "pageIndex": pageIndex
        ])
    }

    func PDFViewBaseControllerPencilDrawingDiscarded(_ baseController: CPDFViewBaseController, pageIndex: Int) {
        guard plugin.subscribedEvents.contains("pencilDrawingDiscarded") else { return }

        self.plugin._methodChannel.invokeMethod("pencilDrawingDiscarded", arguments: [
            "type": "pencil",
            "pageIndex": pageIndex
        ])
    }

    func PDFViewBaseControllerAnndotationSelect(_ baseController: CPDFViewBaseController, forAnnotation annotation: CPDFAnnotation, isSelected: Bool) {
        let eventName = isSelected ? "annotationsSelected" : "annotationsDeselected"
        // Only parse and send data when event is subscribed
        guard plugin.subscribedEvents.contains(eventName) else { return }
        
        let page = annotation.page
        let pageUtil = CPDFPageUtil(page: page)
        pageUtil.pageIndex = Int(page?.pageIndexInteger ?? 0)
        
        let dict = pageUtil.getAnnotation(FormAnnotation: annotation)
        self.plugin._methodChannel.invokeMethod(eventName, arguments: dict)
    }
    
    func PDFViewBaseControllerFormFieldAdded(_ baseController: CPDFViewBaseController, forFormField formField: CPDFWidgetAnnotation) {
        // Only parse and send data when event is subscribed
        guard plugin.subscribedEvents.contains("formFieldsCreated") else { return }
        
        let page = formField.page
        let pageUtil = CPDFPageUtil(page: page)
        pageUtil.pageIndex = Int(page?.pageIndexInteger ?? 0)
        
        let dict = pageUtil.getForm(FormAnnotation: formField)
        self.plugin._methodChannel.invokeMethod("formFieldsCreated", arguments: dict)
    }
    
    func PDFViewBaseControllerFormFieldSelect(_ baseController: CPDFViewBaseController, forFormField formField: CPDFWidgetAnnotation, isSelected: Bool) {
        let eventName = isSelected ? "formFieldsSelected" : "formFieldsDeselected"
        // Only parse and send data when event is subscribed
        guard plugin.subscribedEvents.contains(eventName) else { return }
        
        let page = formField.page
        let pageUtil = CPDFPageUtil(page: page)
        pageUtil.pageIndex = Int(page?.pageIndexInteger ?? 0)
        
        let dict = pageUtil.getForm(FormAnnotation: formField)
        self.plugin._methodChannel.invokeMethod(eventName, arguments: dict)
    }
    
    func PDFViewBaseControllerEditingAreaAdded(_ baseController: CPDFViewBaseController, forEditingArea editArea: CPDFEditArea, withAttributes attributes: CEditAttributes?) {
        
    }
    
    func PDFViewBaseControllerEditingAreaSelect(_ baseController: CPDFViewBaseController, forEditingArea editArea: CPDFEditArea, isSelected: Bool) {
        let eventName = isSelected ? "editorSelectionSelected" : "editorSelectionDeselected"
        // Only parse and send data when event is subscribed
        guard plugin.subscribedEvents.contains(eventName) else { return }
        
        let page = editArea.page
        let pageUtil = CPDFPageUtil(page: page)
        pageUtil.pdfView = baseController.pdfListView
        pageUtil.pageIndex = Int(page?.pageIndexInteger ?? 0)
        
        let dict = pageUtil.getEditArea(FromEditArea: editArea)
        self.plugin._methodChannel.invokeMethod(eventName, arguments: dict)
    }
    
    func PDFViewBaseControllerAutoShowAnnotationPicker(_ baseController: CPDFViewBaseController, forAnnotationMode annotationMode: CPDFViewAnnotationMode, forAnnotation annotation: CPDFAnnotation?) {
        if annotationMode == .stamp {
            self.plugin._methodChannel.invokeMethod("onAnnotationCreationPrepared", arguments: ["type": "stamp"])
        } else if annotationMode == .signature {
            self.plugin._methodChannel.invokeMethod("onAnnotationCreationPrepared", arguments: ["type": "signature"])
        } else if annotationMode == .image {
            self.plugin._methodChannel.invokeMethod("onAnnotationCreationPrepared", arguments: ["type": "pictures"])
        } else if annotationMode == .link {
            if let linkAnnotation = annotation as? CPDFLinkAnnotation {
                let page = linkAnnotation.page
                let pageUtil = CPDFPageUtil(page: page)
                pageUtil.pageIndex = Int(page?.pageIndexInteger ?? 0)
                let dict = pageUtil.getAnnotation(FormAnnotation: linkAnnotation)
                self.plugin._methodChannel.invokeMethod("onAnnotationCreationPrepared", arguments: ["type": "link", "annotation": dict])
            }
        } else if annotationMode == .note {
            if let noteAnnotation = annotation as? CPDFTextAnnotation {
                let page = noteAnnotation.page
                let pageUtil = CPDFPageUtil(page: page)
                pageUtil.pageIndex = Int(page?.pageIndexInteger ?? 0)
                let dict = pageUtil.getAnnotation(FormAnnotation: noteAnnotation)
                self.plugin._methodChannel.invokeMethod("onAnnotationCreationPrepared", arguments: ["type": "note", "annotation": dict])
            }
        }
    }
    
    func PDFViewBaseControllerAutoShowFormPicker(_ baseController: CPDFViewBaseController, forAnnotationMode annotationMode: CPDFViewAnnotationMode, forAnnotation annotation: CPDFWidgetAnnotation?) {
        
    }

    func PDFViewBaseControllerAnnotationDialogDismissed(_ baseController: CPDFViewBaseController, forAnnotationMode annotationMode: CPDFViewAnnotationMode) {
        self.plugin._methodChannel.invokeMethod("onAnnotationStyleDialogDismissed", arguments: [
            "type": annotationModeToFlutterType(annotationMode)
        ])
    }

    func PDFViewBaseControllerFormPropertyDialogDismissed(_ baseController: CPDFViewBaseController, forAnnotationMode annotationMode: CPDFViewAnnotationMode) {
        self.plugin._methodChannel.invokeMethod("onFormStyleDialogDismissed", arguments: [
            "type": formModeToFlutterType(annotationMode)
        ])
    }

    func PDFViewBaseControllerEditPropertyDialogDismissed(_ baseController: CPDFViewBaseController, forEditMode editMode: CPDFEditMode) {
        self.plugin._methodChannel.invokeMethod("onContentEditorStyleDialogDismissed", arguments: [
            "type": editModeToFlutterType(editMode)
        ])
    }

    func PDFViewBaseControllerSearchToolbarBack(_ baseController: CPDFViewBaseController) {
        self.plugin._methodChannel.invokeMethod("onSearchBackButtonTapped", arguments: nil)
    }

    func PDFViewBaseControllerWatermarkDialogDismissed(_ baseController: CPDFViewBaseController) {
        DispatchQueue.main.async {
            self.plugin._methodChannel.invokeMethod("onAddWatermarkDialogDismissed", arguments: nil)
        }
    }
    
    func PDFViewBaseControllerHandleCustomMenuAction(_ baseController: CPDFViewBaseController, fronView view: Any, payload: [String : Any]) {
        if let CPDFAnnotation = payload["annotation"] as? CPDFAnnotation {
            let page = CPDFAnnotation.page
            let pageUtil = CPDFPageUtil(page: page)
            pageUtil.pageIndex = Int(page?.pageIndexInteger ?? 0)
            let dict = pageUtil.getAnnotation(FormAnnotation: CPDFAnnotation)
            var newPayload = payload
            newPayload["annotation"] = dict
            self.plugin._methodChannel.invokeMethod("onCustomContextMenuItemTapped", arguments: newPayload)
            return
        } else if let CPDFWidgetAnnotation = payload["widget"] as? CPDFWidgetAnnotation {
            let page = CPDFWidgetAnnotation.page
            let pageUtil = CPDFPageUtil(page: page)
            pageUtil.pageIndex = Int(page?.pageIndexInteger ?? 0)
            let dict = pageUtil.getForm(FormAnnotation: CPDFWidgetAnnotation)
            var newPayload = payload
            newPayload["widget"] = dict
            self.plugin._methodChannel.invokeMethod("onCustomContextMenuItemTapped", arguments: newPayload)
            return
        } else if let editArea = payload["editArea"] as? CPDFEditArea {
            let page = editArea.page
            let pageUtil = CPDFPageUtil(page: page)
            pageUtil.pdfView = baseController.pdfListView
            pageUtil.pageIndex = Int(page?.pageIndexInteger ?? 0)
            var dict = pageUtil.getEditArea(FromEditArea: editArea)
            if let selectString = self.pdfViewController.pdfListView?.editingSelectionString() {
                dict["text"] = selectString
            }
            var newPayload = payload
            newPayload["editArea"] = dict
            self.plugin._methodChannel.invokeMethod("onCustomContextMenuItemTapped", arguments: newPayload)
            return
        } else if let image = payload["image"] as? UIImage {
            var newPayload = payload
            let data: Data = image.jpegData(compressionQuality: 0.85)!
            newPayload["image"] = data
            self.plugin._methodChannel.invokeMethod("onCustomContextMenuItemTapped", arguments: newPayload)
        } else {
            self.plugin._methodChannel.invokeMethod("onCustomContextMenuItemTapped", arguments: payload)
        }
    }
    
    func PDFViewBaseControllerHandleCustomToolbarAction(_ baseController: CPDFViewBaseController, fronView view: Any, payload: [String : Any]) {
       
        if let value = payload["identifier"] {
            self.plugin._methodChannel.invokeMethod("onCustomToolbarItemTapped", arguments: value)
        }
    }

    private func annotationModeToFlutterType(_ annotationMode: CPDFViewAnnotationMode) -> String {
        switch annotationMode {
        case .note:
            return "note"
        case .highlight:
            return "highlight"
        case .underline:
            return "underline"
        case .strikeout:
            return "strikeout"
        case .squiggly:
            return "squiggly"
        case .ink:
            return "ink"
        case .eraser:
            return "ink_eraser"
        case .pencilDrawing:
            return "pencil"
        case .circle:
            return "circle"
        case .square:
            return "square"
        case .arrow:
            return "arrow"
        case .line:
            return "line"
        case .freeText:
            return "freetext"
        case .signature:
            return "signature"
        case .stamp:
            return "stamp"
        case .image:
            return "pictures"
        case .link:
            return "link"
        case .sound:
            return "sound"
        default:
            return "unknown"
        }
    }

    private func formModeToFlutterType(_ annotationMode: CPDFViewAnnotationMode) -> String {
        return CPDFFormTypes.name(mode: annotationMode)
    }

    private func editModeToFlutterType(_ editMode: CPDFEditMode) -> String {
        switch editMode {
        case .text:
            return "editorText"
        case .image:
            return "editorImage"
        case .path:
            return "path"
        default:
            return "none"
        }
    }
    
    func PDFViewBaseControllerInterceptAnnotationDoAction(_ baseController: CPDFViewBaseController, forAnnotation annotation:CPDFAnnotation?) {
        if annotation == nil {
            return
        }
        let page = annotation?.page
        let pageUtil = CPDFPageUtil(page: page)
        pageUtil.pageIndex = Int(page?.pageIndexInteger ?? 0)
        let dict = pageUtil.getAnnotation(FormAnnotation: annotation!)
        self.plugin._methodChannel.invokeMethod(CPDFConstants.eventInterceptAnnotationAction, arguments: dict)
    }
    
    func PDFViewBaseControllerInterceptWidgetDoAction(_ baseController: CPDFViewBaseController, forAnnotation annotation: CPDFWidgetAnnotation?) {
        if annotation == nil {
            return
        }
        let page = annotation?.page
        let pageUtil = CPDFPageUtil(page: page)
        pageUtil.pageIndex = Int(page?.pageIndexInteger ?? 0)
        let dict = pageUtil.getForm(FormAnnotation: annotation!)
        self.plugin._methodChannel.invokeMethod(CPDFConstants.eventInterceptWidgetAction, arguments: dict)
    }
    
    
    
}
