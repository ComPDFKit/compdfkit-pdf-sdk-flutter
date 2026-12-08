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

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertThrows;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.junit.Test;

public class CPDFChoiceValueResolverTest {
    private Map<String, String> option(String text, String value) {
        Map<String, String> option = new HashMap<>();
        option.put("text", text);
        option.put("value", value);
        return option;
    }

    @Test
    public void matchesExportValueRatherThanDisplayLabel() {
        List<Map<String, String>> options = Arrays.asList(option("Shown A", "a"), option("Shown B", "b"));
        assertEquals(Integer.valueOf(1), CPDFChoiceValueResolver.resolveIndex(options, Collections.singletonList("b")));
        assertNull(CPDFChoiceValueResolver.resolveIndex(options, Collections.singletonList("Shown B")));
        assertEquals(Integer.valueOf(0), CPDFChoiceValueResolver.resolveIndex(
                Arrays.asList(option("A", "")), Collections.singletonList("A")));
    }

    @Test
    public void missingDuplicateAndMultipleValuesRemainUnknown() {
        List<Map<String, String>> options = Arrays.asList(option("First", "same"), option("Second", "same"));
        assertNull(CPDFChoiceValueResolver.resolveIndex(options, Collections.singletonList("same")));
        assertNull(CPDFChoiceValueResolver.resolveIndex(options, Arrays.asList("same", "other")));
        assertNull(CPDFChoiceValueResolver.resolveIndex(options, null));
        assertNull(CPDFChoiceValueResolver.resolveIndex(options, Collections.singletonList("")));
    }

    @Test
    public void parsesHierarchyEntitiesAndDuplicateRecordsWithoutGuessing() throws Exception {
        Map<String, List<String>> values = CPDFChoiceValueResolver.parse(
                "<xfdf xmlns='http://ns.adobe.com/xfdf/'><fields>"
                + "<field name='group'><field name='choice'><value>a&amp;b</value></field></field>"
                + "<field name='duplicate'><value>a</value></field><field name='duplicate'><value>b</value></field>"
                + "<field name='multi'><value>a</value><value>b</value></field></fields></xfdf>");
        assertEquals(Collections.singletonList("a&b"), values.get("group.choice"));
        assertEquals(Collections.emptyList(), values.get("duplicate"));
        assertEquals(Arrays.asList("a", "b"), values.get("multi"));
        assertThrows(Exception.class, () -> CPDFChoiceValueResolver.parse("<!DOCTYPE xfdf><xfdf/>"));
    }
}
