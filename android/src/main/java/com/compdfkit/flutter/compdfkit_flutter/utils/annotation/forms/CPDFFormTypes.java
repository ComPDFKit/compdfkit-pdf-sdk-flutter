/*
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 *
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 *
 */

package com.compdfkit.flutter.compdfkit_flutter.utils.annotation.forms;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import com.compdfkit.core.annotation.form.CPDFWidget.WidgetType;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.Map;

/**
 * The single table mapping the seven native {@link WidgetType} values onto the Dart
 * {@code CPDFFormType} names. Every place that converts a form type in either direction reads it,
 * so a new form type is added here only.
 */
public final class CPDFFormTypes {

    /** The Dart name reported for anything the table does not know. */
    public static final String UNKNOWN = "unknown";

    private static final Map<WidgetType, String> TYPE_TO_NAME = new EnumMap<>(WidgetType.class);
    private static final Map<String, WidgetType> NAME_TO_TYPE = new HashMap<>();

    static {
        register(WidgetType.Widget_TextField, "textField");
        register(WidgetType.Widget_CheckBox, "checkBox");
        register(WidgetType.Widget_RadioButton, "radioButton");
        register(WidgetType.Widget_ListBox, "listBox");
        register(WidgetType.Widget_ComboBox, "comboBox");
        register(WidgetType.Widget_SignatureFields, "signaturesFields");
        register(WidgetType.Widget_PushButton, "pushButton");
    }

    private CPDFFormTypes() {
    }

    private static void register(WidgetType type, String name) {
        TYPE_TO_NAME.put(type, name);
        NAME_TO_TYPE.put(name, type);
    }

    /** The Dart {@code CPDFFormType} name of {@code type}, or {@link #UNKNOWN}. */
    @NonNull
    public static String toName(@Nullable WidgetType type) {
        String name = type == null ? null : TYPE_TO_NAME.get(type);
        return name == null ? UNKNOWN : name;
    }

    /** The native type of a Dart {@code CPDFFormType} name, or {@code Widget_Unknown}. */
    @NonNull
    public static WidgetType fromName(@Nullable String name) {
        WidgetType type = name == null ? null : NAME_TO_TYPE.get(name);
        return type == null ? WidgetType.Widget_Unknown : type;
    }
}
