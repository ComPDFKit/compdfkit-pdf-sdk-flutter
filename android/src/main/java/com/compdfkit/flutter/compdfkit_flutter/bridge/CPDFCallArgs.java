/*
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 *
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 *
 */

package com.compdfkit.flutter.compdfkit_flutter.bridge;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Decoded MethodChannel arguments. Every read names a key that must be declared by the spec, so
 * a handler cannot read a key the contract does not know.
 */
public final class CPDFCallArgs {

    private final CPDFMethodSpec spec;
    private final Object value;
    private final Map<?, ?> map;

    /** Created only by {@link CPDFCallDecoder} after the arguments pass the spec check. */
    CPDFCallArgs(CPDFMethodSpec spec, Object value) {
        this.spec = spec;
        this.value = value;
        this.map = value instanceof Map ? (Map<?, ?>) value : null;
    }

    /** The spec these arguments were decoded against. */
    public CPDFMethodSpec getSpec() {
        return spec;
    }

    /** The raw argument of a VALUE call, or the whole map of a MAP / JSON call. */
    @Nullable
    public Object value() {
        return value;
    }

    /** True when the call carries {@code key}, even with a null value. */
    public boolean has(@NonNull String key) {
        declared(key);
        return map != null && map.containsKey(key);
    }

    /** The raw value of {@code key}, or null when absent. */
    @Nullable
    public Object get(@NonNull String key) {
        declared(key);
        return map == null ? null : map.get(key);
    }

    /** A string, or null when absent; fails when the value is not a string. */
    @Nullable
    public String string(@NonNull String key) {
        Object v = get(key);
        if (v == null || v instanceof String) {
            return (String) v;
        }
        throw typeError(key, "String", v);
    }

    /** A required int; fails when the value is null or not a number. */
    public int intValue(@NonNull String key) {
        Integer v = optInt(key);
        if (v == null) {
            throw nullError(key);
        }
        return v;
    }

    /** An int, or {@code defaultValue} when the key is absent or null. */
    public int intValue(@NonNull String key, int defaultValue) {
        Integer v = optInt(key);
        return v == null ? defaultValue : v;
    }

    /**
     * An int, or null when absent; fails when the value is not a number. Wider numbers are
     * narrowed with {@link Number#intValue()}; use {@link #pageIndex} when the range matters.
     */
    @Nullable
    public Integer optInt(@NonNull String key) {
        Object v = get(key);
        if (v == null) {
            return null;
        }
        if (v instanceof Number) {
            return ((Number) v).intValue();
        }
        throw typeError(key, "int", v);
    }

    /**
     * A required page index within {@code 0..<pageCount}. The range is checked on the raw
     * number before it is narrowed to int, so a 64-bit value such as 4294967296 is rejected
     * instead of wrapping to page 0.
     */
    public int pageIndex(@NonNull String key, int pageCount) {
        Object v = get(key);
        if (v == null) {
            throw nullError(key);
        }
        if (!(v instanceof Number)) {
            throw typeError(key, "int", v);
        }
        if (!isPageInRange((Number) v, pageCount)) {
            throw new CPDFArgumentException(spec.getName(), "Method " + spec.getName()
                    + " received " + key + " " + v + ", expected 0..<" + pageCount + ".");
        }
        return ((Number) v).intValue();
    }

    /** Whether {@code value} is an integral number within {@code 0..<pageCount}. */
    static boolean isPageInRange(@NonNull Number value, int pageCount) {
        if (value instanceof java.math.BigInteger) {
            java.math.BigInteger big = (java.math.BigInteger) value;
            return big.signum() >= 0 && big.compareTo(java.math.BigInteger.valueOf(pageCount)) < 0;
        }
        if (value instanceof Double || value instanceof Float
                || value instanceof java.math.BigDecimal) {
            double d = value.doubleValue();
            return d == Math.rint(d) && d >= 0 && d < pageCount;
        }
        long l = value.longValue();
        return l >= 0 && l < pageCount;
    }

    /** A required double; fails when the value is null or not a number. */
    public double doubleValue(@NonNull String key) {
        Object v = get(key);
        if (v instanceof Number) {
            return ((Number) v).doubleValue();
        }
        if (v == null) {
            throw nullError(key);
        }
        throw typeError(key, "double", v);
    }

    /** A required boolean; fails when the value is null or not a boolean. */
    public boolean bool(@NonNull String key) {
        Boolean v = optBool(key);
        if (v == null) {
            throw nullError(key);
        }
        return v;
    }

    /** A boolean, or {@code defaultValue} when the key is absent or null. */
    public boolean bool(@NonNull String key, boolean defaultValue) {
        Boolean v = optBool(key);
        return v == null ? defaultValue : v;
    }

    /** A boolean, or null when absent; fails when the value is not a boolean. */
    @Nullable
    public Boolean optBool(@NonNull String key) {
        Object v = get(key);
        if (v == null || v instanceof Boolean) {
            return (Boolean) v;
        }
        throw typeError(key, "bool", v);
    }

    /** An int list, or null when absent. */
    @Nullable
    public ArrayList<Integer> intList(@NonNull String key) {
        Object v = get(key);
        if (v == null) {
            return null;
        }
        if (!(v instanceof List)) {
            throw typeError(key, "List<int>", v);
        }
        ArrayList<Integer> out = new ArrayList<>();
        for (Object item : (List<?>) v) {
            if (item != null && !(item instanceof Number)) {
                throw typeError(key, "List<int>", v);
            }
            out.add(item == null ? null : ((Number) item).intValue());
        }
        return out;
    }

    /** A nested map, or null when absent. */
    @Nullable
    @SuppressWarnings("unchecked")
    public HashMap<String, Object> map(@NonNull String key) {
        Object v = get(key);
        if (v == null) {
            return null;
        }
        if (v instanceof HashMap) {
            return (HashMap<String, Object>) v;
        }
        if (v instanceof Map) {
            return new HashMap<>((Map<String, Object>) v);
        }
        throw typeError(key, "Map", v);
    }

    /** A list of maps, or null when absent. */
    @Nullable
    @SuppressWarnings("unchecked")
    public ArrayList<HashMap<String, Object>> mapList(@NonNull String key) {
        Object v = get(key);
        if (v == null) {
            return null;
        }
        if (!(v instanceof List)) {
            throw typeError(key, "List<Map>", v);
        }
        ArrayList<HashMap<String, Object>> out = new ArrayList<>();
        for (Object item : (List<?>) v) {
            if (item instanceof HashMap) {
                out.add((HashMap<String, Object>) item);
            } else if (item instanceof Map) {
                out.add(new HashMap<>((Map<String, Object>) item));
            } else {
                throw typeError(key, "List<Map>", v);
            }
        }
        return out;
    }

    /** Guards against handler bugs: reading an undeclared key is a programming error. */
    private void declared(String key) {
        if (!spec.getKeys().contains(key)) {
            throw new IllegalStateException(
                    "Key '" + key + "' is not declared for method " + spec.getName());
        }
    }

    private CPDFArgumentException nullError(String key) {
        return new CPDFArgumentException(spec.getName(),
                "Method " + spec.getName() + " requires a non-null '" + key + "'.");
    }

    private CPDFArgumentException typeError(String key, String type, Object v) {
        return new CPDFArgumentException(spec.getName(),
                "Method " + spec.getName() + " expects '" + key + "' to be " + type + ", got "
                        + v.getClass().getSimpleName() + ".");
    }
}
