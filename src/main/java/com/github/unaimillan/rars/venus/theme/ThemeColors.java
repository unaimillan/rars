package com.github.unaimillan.rars.venus.theme;

import com.formdev.flatlaf.FlatLaf;
import com.github.unaimillan.rars.Settings;

import javax.swing.UIManager;
import java.awt.Color;

/**
 * Theme-aware color palette resolving Light and Dark values for Settings color slots,
 * Swing UI components, and RARS tools.
 */
public final class ThemeColors {
    private ThemeColors() {
    }

    /**
     * Returns whether the active Look and Feel is dark.
     */
    public static boolean isDark() {
        return FlatLaf.isLafDark();
    }

    /**
     * Returns the theme-aware system color for one of the 17 {@link Settings} color indices.
     */
    public static Color getSettingsSystemColor(int position) {
        return getSettingsSystemColor(position, isDark());
    }

    /**
     * Returns the palette color for a {@link Settings} color index in the requested polarity.
     */
    public static Color getSettingsSystemColor(int position, boolean dark) {
        switch (position) {
            case Settings.EVEN_ROW_BACKGROUND:
                return dark ? new Color(0x2B, 0x2D, 0x30) : new Color(0xEC, 0xEF, 0xF4);
            case Settings.EVEN_ROW_FOREGROUND:
                return dark ? new Color(0xD8, 0xDE, 0xE9) : new Color(0x1E, 0x1E, 0x1E);
            case Settings.ODD_ROW_BACKGROUND:
                return dark ? new Color(0x32, 0x35, 0x3A) : Color.WHITE;
            case Settings.ODD_ROW_FOREGROUND:
                return dark ? new Color(0xD8, 0xDE, 0xE9) : new Color(0x1E, 0x1E, 0x1E);
            case Settings.TEXTSEGMENT_HIGHLIGHT_BACKGROUND:
                return dark ? new Color(0x52, 0x4A, 0x1D) : new Color(0xFF, 0xF3, 0xA8);
            case Settings.TEXTSEGMENT_HIGHLIGHT_FOREGROUND:
                return dark ? new Color(0xF8, 0xF8, 0xF2) : Color.BLACK;
            case Settings.TEXTSEGMENT_DELAYSLOT_HIGHLIGHT_BACKGROUND:
                return dark ? new Color(0x28, 0x52, 0x2A) : new Color(0xB9, 0xF6, 0xCA);
            case Settings.TEXTSEGMENT_DELAYSLOT_HIGHLIGHT_FOREGROUND:
                return dark ? new Color(0xF0, 0xFF, 0xF4) : Color.BLACK;
            case Settings.DATASEGMENT_HIGHLIGHT_BACKGROUND:
                return dark ? new Color(0x23, 0x47, 0x6B) : new Color(0xBB, 0xDE, 0xFB);
            case Settings.DATASEGMENT_HIGHLIGHT_FOREGROUND:
                return dark ? new Color(0xF0, 0xF6, 0xFC) : Color.BLACK;
            case Settings.REGISTER_HIGHLIGHT_BACKGROUND:
                return dark ? new Color(0x2B, 0x52, 0x36) : new Color(0xC8, 0xE6, 0xC9);
            case Settings.REGISTER_HIGHLIGHT_FOREGROUND:
                return dark ? new Color(0xF0, 0xFF, 0xF4) : Color.BLACK;
            case Settings.EDITOR_BACKGROUND:
                return uiColor("TextArea.background", dark ? new Color(0x1E, 0x1F, 0x22) : Color.WHITE);
            case Settings.EDITOR_FOREGROUND:
                return uiColor("TextArea.foreground", dark ? new Color(0xBC, 0xBE, 0xC4) : new Color(0x1E, 0x1E, 0x1E));
            case Settings.EDITOR_LINE_HIGHLIGHT:
                Color bg = getSettingsSystemColor(Settings.EDITOR_BACKGROUND, dark);
                Color sel = getSettingsSystemColor(Settings.EDITOR_SELECTION_COLOR, dark);
                return mix(sel, bg, dark ? 0.22f : 0.16f);
            case Settings.EDITOR_SELECTION_COLOR:
                return uiColor("TextArea.selectionBackground", dark ? new Color(0x21, 0x42, 0x83) : new Color(0xCC, 0xE0, 0xFF));
            case Settings.EDITOR_CARET_COLOR:
                return uiColor("TextArea.caretForeground", dark ? new Color(0xEB, 0xEC, 0xEF) : Color.BLACK);
            default:
                return dark ? Color.LIGHT_GRAY : Color.BLACK;
        }
    }

    public static Color getBorderColor() {
        return uiColor("Component.borderColor", isDark() ? new Color(0x4E, 0x51, 0x57) : new Color(0xC4, 0xC4, 0xC4));
    }

    public static Color getTableAlternateRow() {
        return uiColor("Table.alternateRowColor", getSettingsSystemColor(Settings.EVEN_ROW_BACKGROUND));
    }

    public static Color getPanelBackground() {
        return uiColor("Panel.background", isDark() ? new Color(0x2B, 0x2D, 0x30) : new Color(0xF2, 0xF2, 0xF2));
    }

    public static Color getTextForeground() {
        return uiColor("Label.foreground", isDark() ? new Color(0xDF, 0xE1, 0xE5) : new Color(0x1E, 0x1E, 0x1E));
    }

    public static Color getSelectionBackground() {
        return isDark() ? new Color(0x2E, 0x43, 0x6E) : new Color(0xD4, 0xE2, 0xFF);
    }

    public static Color getSelectionForeground() {
        return isDark() ? new Color(0xF5, 0xF7, 0xFA) : Color.BLACK;
    }

    public static Color getMessageHighlightBackground() {
        return isDark() ? new Color(0x5A, 0x4E, 0x1C) : new Color(0xFF, 0xF5, 0x9D);
    }

    public static Color getMessageHighlightForeground() {
        return isDark() ? new Color(0xFF, 0xF8, 0xE1) : Color.BLACK;
    }

    public static Color getRegisterSelectionBackground() {
        return isDark() ? new Color(0x2E, 0x59, 0x39) : new Color(0xA5, 0xD6, 0xA7);
    }

    public static Color getToolSuccessBackground() {
        return isDark() ? new Color(0x26, 0x54, 0x34) : new Color(0xC8, 0xE6, 0xC9);
    }

    public static Color getToolWarningBackground() {
        return isDark() ? new Color(0x5C, 0x4B, 0x1A) : new Color(0xFF, 0xF5, 0x9D);
    }

    public static Color getToolErrorBackground() {
        return isDark() ? new Color(0x66, 0x29, 0x29) : new Color(0xFF, 0xCD, 0xD2);
    }

    public static Color getToolAccentBlue() {
        return isDark() ? new Color(0x6C, 0xB6, 0xFF) : new Color(0x0B, 0x57, 0xD0);
    }

    public static Color getToolAccentRed() {
        return isDark() ? new Color(0xFF, 0x7B, 0x72) : new Color(0xC6, 0x28, 0x28);
    }

    public static Color getUnlitSegmentColor() {
        return isDark() ? new Color(0x45, 0x48, 0x4E) : new Color(0xD8, 0xD8, 0xD8);
    }

    public static Color getHelpRemarksBackground() {
        return isDark() ? new Color(0x2A, 0x44, 0x2F) : new Color(0xDC, 0xF2, 0xDC);
    }

    private static Color uiColor(String key, Color fallback) {
        Color c = UIManager.getColor(key);
        return c != null ? new Color(c.getRGB()) : fallback;
    }

    private static Color mix(Color a, Color b, float ratio) {
        float inv = 1.0f - ratio;
        int r = Math.min(255, Math.max(0, Math.round(a.getRed() * ratio + b.getRed() * inv)));
        int g = Math.min(255, Math.max(0, Math.round(a.getGreen() * ratio + b.getGreen() * inv)));
        int bl = Math.min(255, Math.max(0, Math.round(a.getBlue() * ratio + b.getBlue() * inv)));
        return new Color(r, g, bl);
    }
}
