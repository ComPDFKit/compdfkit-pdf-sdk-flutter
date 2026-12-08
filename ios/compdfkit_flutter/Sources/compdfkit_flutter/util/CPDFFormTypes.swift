//
//  CPDFFormTypes.swift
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
import ComPDFKit
import ComPDFKit_Tools

/// The single table mapping the seven native form types onto the Dart `CPDFFormType` names.
/// Every place that converts a form type in either direction reads it, so a new form type is
/// added here only. It mirrors Android `CPDFFormTypes`.
enum CPDFFormTypes {

    /// The Dart name reported for anything the table does not know.
    static let unknown = "unknown"

    private struct Entry {
        let name: String
        /// `CPDFWidgetAnnotation.widgetType` of the SDK.
        let widgetType: String
        let mode: CPDFViewAnnotationMode
    }

    private static let entries: [Entry] = [
        Entry(name: "textField", widgetType: "TextField", mode: .formModeText),
        Entry(name: "checkBox", widgetType: "CheckBox", mode: .formModeCheckBox),
        Entry(name: "radioButton", widgetType: "RadioButton", mode: .formModeRadioButton),
        Entry(name: "listBox", widgetType: "ListBox", mode: .formModeList),
        Entry(name: "comboBox", widgetType: "ComboBox", mode: .formModeCombox),
        Entry(name: "signaturesFields", widgetType: "SignatureFields", mode: .formModeSign),
        Entry(name: "pushButton", widgetType: "PushButton", mode: .formModeButton),
    ]

    /// The Dart name of an SDK `widgetType` string, or `unknown`.
    static func name(widgetType: String) -> String {
        return entries.first { $0.widgetType == widgetType }?.name ?? unknown
    }

    /// The Dart name of a form creation mode, or `unknown`.
    static func name(mode: CPDFViewAnnotationMode) -> String {
        return entries.first { $0.mode == mode }?.name ?? unknown
    }

    /// The form creation mode of a Dart name, or `.CPDFViewAnnotationModenone`.
    static func mode(name: String) -> CPDFViewAnnotationMode {
        return entries.first { $0.name == name }?.mode ?? .CPDFViewAnnotationModenone
    }
}
