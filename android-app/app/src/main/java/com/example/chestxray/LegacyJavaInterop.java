package com.example.chestxray;

/** Small Java interoperability utility; keep business logic and UI primarily in Kotlin. */
public final class LegacyJavaInterop {
    private LegacyJavaInterop() {}

    public static boolean isValidEmail(String value) {
        return value != null && value.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");
    }
}
