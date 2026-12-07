package com.github.unaimillan.rars.venus.theme;

import com.formdev.flatlaf.FlatDarculaLaf;
import com.formdev.flatlaf.FlatDarkLaf;
import com.formdev.flatlaf.FlatIntelliJLaf;
import com.formdev.flatlaf.FlatLightLaf;
import com.formdev.flatlaf.intellijthemes.FlatDraculaIJTheme;
import com.formdev.flatlaf.intellijthemes.FlatNordIJTheme;
import com.formdev.flatlaf.intellijthemes.FlatOneDarkIJTheme;
import com.formdev.flatlaf.intellijthemes.FlatSolarizedDarkIJTheme;
import com.formdev.flatlaf.intellijthemes.FlatSolarizedLightIJTheme;
import com.formdev.flatlaf.themes.FlatMacDarkLaf;
import com.formdev.flatlaf.themes.FlatMacLightLaf;
import com.formdev.flatlaf.util.SystemInfo;

import javax.swing.LookAndFeel;
import javax.swing.UIManager;

/**
 * Supported Look and Feel themes for the RARS IDE.
 */
public enum RarsTheme {
    SYSTEM("SYSTEM", "System Default", false),
    LIGHT("LIGHT", "Light", false),
    DARK("DARK", "Dark", true),
    INTELLIJ("INTELLIJ", "IntelliJ Light", false),
    DARCULA("DARCULA", "Darcula", true),
    ONE_DARK("ONE_DARK", "One Dark", true),
    SOLARIZED_LIGHT("SOLARIZED_LIGHT", "Solarized Light", false),
    SOLARIZED_DARK("SOLARIZED_DARK", "Solarized Dark", true),
    NORD("NORD", "Nord", true),
    DRACULA("DRACULA", "Dracula", true),
    CLASSIC("CLASSIC", "Classic (JVM Default)", false);

    private final String id;
    private final String displayName;
    private final boolean dark;

    RarsTheme(String id, String displayName, boolean dark) {
        this.id = id;
        this.displayName = displayName;
        this.dark = dark;
    }

    public String getId() {
        return id;
    }

    public String getDisplayName() {
        return displayName;
    }

    public boolean isDark() {
        if (this == SYSTEM) {
            return ThemeManager.detectSystemDarkMode();
        }
        return dark;
    }

    /**
     * Resolves a theme by its persisted identifier, falling back to {@link #SYSTEM}.
     */
    public static RarsTheme fromId(String id) {
        if (id != null) {
            for (RarsTheme theme : values()) {
                if (theme.id.equalsIgnoreCase(id.trim())) {
                    return theme;
                }
            }
        }
        return SYSTEM;
    }

    /**
     * Creates the Swing {@link LookAndFeel} instance for this theme, or returns
     * {@code null} when {@link #CLASSIC} should delegate to the JVM default L&F.
     */
    public LookAndFeel createLookAndFeel() {
        switch (this) {
            case SYSTEM:
                boolean systemDark = ThemeManager.detectSystemDarkMode();
                if (SystemInfo.isMacOS) {
                    return systemDark ? new FlatMacDarkLaf() : new FlatMacLightLaf();
                }
                return systemDark ? new FlatDarkLaf() : new FlatLightLaf();
            case LIGHT:
                return SystemInfo.isMacOS ? new FlatMacLightLaf() : new FlatLightLaf();
            case DARK:
                return SystemInfo.isMacOS ? new FlatMacDarkLaf() : new FlatDarkLaf();
            case INTELLIJ:
                return new FlatIntelliJLaf();
            case DARCULA:
                return new FlatDarculaLaf();
            case ONE_DARK:
                return new FlatOneDarkIJTheme();
            case SOLARIZED_LIGHT:
                return new FlatSolarizedLightIJTheme();
            case SOLARIZED_DARK:
                return new FlatSolarizedDarkIJTheme();
            case NORD:
                return new FlatNordIJTheme();
            case DRACULA:
                return new FlatDraculaIJTheme();
            case CLASSIC:
                return null;
            default:
                return new FlatLightLaf();
        }
    }

    /**
     * Returns the JVM default Look and Feel class name used for {@link #CLASSIC}.
     */
    public static String getClassicLookAndFeelClassName() {
        return SystemInfo.isMacOS
                ? UIManager.getSystemLookAndFeelClassName()
                : UIManager.getCrossPlatformLookAndFeelClassName();
    }
}
