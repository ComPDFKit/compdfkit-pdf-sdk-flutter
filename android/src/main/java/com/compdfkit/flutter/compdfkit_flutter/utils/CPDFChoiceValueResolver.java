/*
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 *
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 *
 */

package com.compdfkit.flutter.compdfkit_flutter.utils;

import android.content.Context;
import androidx.annotation.Nullable;
import com.compdfkit.core.document.CPDFDocument;
import java.io.File;
import java.nio.charset.StandardCharsets;
import java.io.FileInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.xml.parsers.DocumentBuilderFactory;
import org.w3c.dom.Element;
import org.w3c.dom.Node;

/** Resolves single-choice values from the SDK's public XFDF export.
 * SDK 2.6.9 getSelectedIndexes can disagree with the persisted field value.
 * Missing, duplicate or multi-valued fields remain unknown; no index is guessed.
 */
public final class CPDFChoiceValueResolver {
    private CPDFChoiceValueResolver() {}

    public static void apply(Context context, CPDFDocument document,
            ArrayList<HashMap<String, Object>> widgets) {
        boolean hasChoice = false;
        if (widgets != null) {
            for (Map<String, Object> widget : widgets) {
                hasChoice |= isChoice(widget);
            }
        }
        if (!hasChoice) {
            return;
        }
        Map<String, List<String>> values = new HashMap<>();
        File directory = null;
        try {
            directory = File.createTempFile("cpdf-choice-", "", context.getCacheDir());
            if (!directory.delete() || !directory.mkdir()) {
                throw new IOException("Cannot create choice export directory.");
            }
            File output = new File(directory, "fields.xfdf");
            if (document.exportWidgets(output.getAbsolutePath(), directory.getAbsolutePath())) {
                try (FileInputStream input = new FileInputStream(output);
                        ByteArrayOutputStream buffer = new ByteArrayOutputStream()) {
                    byte[] bytes = new byte[4096];
                    int count;
                    while ((count = input.read(bytes)) != -1) {
                        buffer.write(bytes, 0, count);
                    }
                    values = parse(new String(buffer.toByteArray(), StandardCharsets.UTF_8));
                }
            }
        } catch (Exception unavailable) {
            // Basic field data is still readable. Publish unavailable value metadata below.
        } finally {
            remove(directory);
        }
        for (HashMap<String, Object> widget : widgets) {
            if (!isChoice(widget)) {
                continue;
            }
            Integer index = resolveIndex(widget.get("options"), values.get(widget.get("title")));
            widget.put("selectItemAtIndex", index != null ? index : 0);
            widget.put("isSelectionKnown", index != null);
            widget.put("isValueKnown", index != null);
        }
    }

    private static boolean isChoice(Map<String, Object> widget) {
        return "listBox".equals(widget.get("type")) || "comboBox".equals(widget.get("type"));
    }

    /** Only one exported field value and one matching export option establish an index. */
    @Nullable
    public static Integer resolveIndex(Object rawOptions, @Nullable List<String> values) {
        if (!(rawOptions instanceof List) || values == null || values.size() != 1
                || values.get(0) == null || values.get(0).isEmpty()) {
            return null;
        }
        List<?> options = (List<?>) rawOptions;
        Integer match = null;
        for (int index = 0; index < options.size(); index++) {
            Object option = options.get(index);
            if (!(option instanceof Map)) {
                return null;
            }
            Object value = ((Map<?, ?>) option).get("value");
            if (value == null || "".equals(value)) {
                // A simple PDF option uses its display text as the export value.
                value = ((Map<?, ?>) option).get("text");
            }
            if (values.get(0).equals(value)) {
                if (match != null) {
                    return null;
                }
                match = index;
            }
        }
        return match;
    }

    /** Reads the standard XFDF fields tree, retaining value text and qualified names. */
    public static Map<String, List<String>> parse(String xml) throws Exception {
        if (xml.contains("<!DOCTYPE")) {
            throw new IllegalArgumentException("XFDF DTD is not supported.");
        }
        DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
        factory.setNamespaceAware(true);
        factory.setExpandEntityReferences(false);
        Element root = factory.newDocumentBuilder().parse(
                new java.io.ByteArrayInputStream(xml.getBytes(StandardCharsets.UTF_8))).getDocumentElement();
        if (!"xfdf".equals(root.getLocalName())) {
            throw new IllegalArgumentException("Expected XFDF.");
        }
        Map<String, List<String>> values = new HashMap<>();
        for (Node node = root.getFirstChild(); node != null; node = node.getNextSibling()) {
            if (node instanceof Element && "fields".equals(node.getLocalName())) {
                readFields((Element) node, "", values);
            }
        }
        return values;
    }

    private static void readFields(Element parent, String prefix, Map<String, List<String>> values) {
        for (Node node = parent.getFirstChild(); node != null; node = node.getNextSibling()) {
            if (!(node instanceof Element) || !"field".equals(node.getLocalName())) {
                continue;
            }
            Element field = (Element) node;
            String name = prefix + field.getAttribute("name");
            List<String> entries = new ArrayList<>();
            for (Node child = field.getFirstChild(); child != null; child = child.getNextSibling()) {
                if (child instanceof Element && "value".equals(child.getLocalName())) {
                    entries.add(child.getTextContent());
                }
            }
            if (values.containsKey(name)) {
                // Multiple widgets/records cannot establish a unique field-to-option binding.
                values.put(name, new ArrayList<>());
            } else {
                values.put(name, entries);
            }
            readFields(field, name + ".", values);
        }
    }

    private static void remove(@Nullable File file) {
        if (file == null) {
            return;
        }
        File[] children = file.listFiles();
        if (children != null) {
            for (File child : children) {
                remove(child);
            }
        }
        file.delete();
    }
}
