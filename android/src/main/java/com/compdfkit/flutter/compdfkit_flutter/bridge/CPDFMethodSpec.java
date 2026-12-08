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

import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/**
 * Describes one MethodChannel method: its name, argument shape and the argument keys native
 * handlers may read. Instances are generated into {@code CPDFChannelContract}.
 */
public final class CPDFMethodSpec {

    /** How a call carries its arguments. */
    public enum ArgumentKind {
        /** No arguments. */
        NONE,
        /** A single scalar or list value. */
        VALUE,
        /** A map whose keys are exactly the declared keys. */
        MAP,
        /** A model toJson() map; declared keys must be present, other fields are allowed. */
        JSON
    }

    private final String name;
    private final ArgumentKind kind;
    private final List<String> required;
    private final List<String> optional;
    private final List<String> platforms;
    private final Set<String> keys;

    /**
     * @param name      the method name, identical on Dart, Android and iOS
     * @param kind      how the call carries its arguments
     * @param required  keys that must be present (their value may still be null)
     * @param optional  keys that may be omitted
     * @param platforms platforms that implement the method, such as "android" and "ios"
     */
    public CPDFMethodSpec(String name, ArgumentKind kind, String[] required, String[] optional,
            String[] platforms) {
        this.name = name;
        this.kind = kind;
        this.required = Collections.unmodifiableList(Arrays.asList(required));
        this.optional = Collections.unmodifiableList(Arrays.asList(optional));
        this.platforms = Collections.unmodifiableList(Arrays.asList(platforms));
        Set<String> all = new LinkedHashSet<>(this.required);
        all.addAll(this.optional);
        this.keys = Collections.unmodifiableSet(all);
    }

    /** The method name sent over the channel. */
    public String getName() {
        return name;
    }

    /** How the call carries its arguments. */
    public ArgumentKind getKind() {
        return kind;
    }

    /** Keys that must be present in a MAP or JSON call. */
    public List<String> getRequired() {
        return required;
    }

    /** Keys that may be omitted. */
    public List<String> getOptional() {
        return optional;
    }

    /** Platforms that implement the method, such as "android" and "ios". */
    public List<String> getPlatforms() {
        return platforms;
    }

    /** Every key a handler may read for this method. */
    public Set<String> getKeys() {
        return keys;
    }

    @Override
    public String toString() {
        return "CPDFMethodSpec(" + name + ")";
    }
}
