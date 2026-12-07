package com.github.unaimillan.rars.venus.theme;

import com.formdev.flatlaf.FlatLaf;
import com.formdev.flatlaf.extras.FlatAnimatedLafChange;
import com.formdev.flatlaf.fonts.jetbrains_mono.FlatJetBrainsMonoFont;
import com.formdev.flatlaf.util.SystemInfo;
import com.formdev.flatlaf.util.UIScale;
import com.github.unaimillan.rars.Globals;
import com.github.unaimillan.rars.Settings;

import javax.swing.LookAndFeel;
import javax.swing.UIManager;
import java.awt.Font;
import java.awt.GraphicsEnvironment;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.Locale;

/**
 * Coordinates Look and Feel installation, bundled fonts, macOS system properties,
 * HiDPI scaling, and live animated theme switching.
 */
public final class ThemeManager {
    private static volatile boolean fontsInstalled = false;
    private static volatile boolean jetBrainsMonoAvailable = false;
    private static volatile RarsTheme activeTheme = RarsTheme.SYSTEM;

    private ThemeManager() {
    }

    /**
     * Configures macOS and FlatLaf system properties before AWT/Swing classes initialize.
     */
    public static void configureEarlySystemProperties(Settings settings) {
        if (SystemInfo.isMacOS) {
            System.setProperty("apple.laf.useScreenMenuBar", "true");
            System.setProperty("apple.awt.application.name", "RARS");
            System.setProperty("apple.awt.application.appearance", "system");
        }
        if (settings != null) {
            String uiScale = settings.getUIScale();
            if (uiScale != null && !uiScale.trim().isEmpty() && !"auto".equalsIgnoreCase(uiScale.trim())) {
                System.setProperty("flatlaf.uiScale", uiScale.trim());
            }
        }
    }

    /**
     * Installs bundled fonts (JetBrains Mono) if not already installed.
     */
    public static synchronized void installFonts() {
        if (fontsInstalled) {
            return;
        }
        fontsInstalled = true;
        try {
            FlatJetBrainsMonoFont.install();
            String[] families = GraphicsEnvironment.getLocalGraphicsEnvironment().getAvailableFontFamilyNames();
            for (String family : families) {
                if (FlatJetBrainsMonoFont.FAMILY.equalsIgnoreCase(family)) {
                    jetBrainsMonoAvailable = true;
                    break;
                }
            }
        } catch (Throwable ignored) {
            jetBrainsMonoAvailable = false;
        }
    }

    /**
     * Returns the preferred monospace code font family (bundled JetBrains Mono when available).
     */
    public static String getCodeFontFamily() {
        installFonts();
        return jetBrainsMonoAvailable ? FlatJetBrainsMonoFont.FAMILY : Font.MONOSPACED;
    }

    /**
     * Creates a monospace font scaled cleanly with FlatLaf's UI scale.
     */
    public static Font getScaledCodeFont(int style, int basePt) {
        return new Font(getCodeFontFamily(), style, UIScale.scale(basePt));
    }

    /**
     * Installs the requested theme on startup before creating top-level Swing frames.
     */
    public static void installTheme(RarsTheme theme) {
        installFonts();
        RarsTheme resolved = theme != null ? theme : RarsTheme.SYSTEM;
        try {
            LookAndFeel laf = resolved.createLookAndFeel();
            if (laf != null) {
                FlatLaf.setup(laf);
            } else {
                UIManager.setLookAndFeel(RarsTheme.getClassicLookAndFeelClassName());
            }
            UIManager.put("InternalFrame.icon", IconLoader.loadMenuIcon("text_segment"));
            activeTheme = resolved;
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Switches the Look and Feel live across all open windows with a smooth transition,
     * persists the choice in {@link Settings}, and notifies observers.
     */
    public static void switchThemeLive(RarsTheme theme) {
        RarsTheme resolved = theme != null ? theme : RarsTheme.SYSTEM;
        FlatAnimatedLafChange.showSnapshot();
        try {
            installTheme(resolved);
            FlatLaf.updateUI();
            Settings settings = Globals.getSettings();
            if (settings != null) {
                settings.setTheme(resolved.getId());
                settings.notifyThemeChanged();
            }
        } finally {
            FlatAnimatedLafChange.hideSnapshotWithAnimation();
        }
    }

    public static RarsTheme getActiveTheme() {
        return activeTheme;
    }

    public static boolean isDarkTheme() {
        return FlatLaf.isLafDark();
    }

    /**
     * Best-effort OS dark mode detection that remains Java 8 and sandbox safe.
     */
    public static boolean detectSystemDarkMode() {
        String override = System.getProperty("rars.systemDark");
        if (override != null) {
            return Boolean.parseBoolean(override);
        }
        try {
            if (SystemInfo.isMacOS) {
                Process p = new ProcessBuilder("defaults", "read", "-g", "AppleInterfaceStyle").start();
                try (BufferedReader reader = new BufferedReader(
                        new InputStreamReader(p.getInputStream(), StandardCharsets.UTF_8))) {
                    String line = reader.readLine();
                    return line != null && line.toLowerCase(Locale.ROOT).contains("dark");
                }
            }
        } catch (Exception ignored) {
            // Fall back to light mode when OS dark mode cannot be queried.
        }
        String gtkTheme = System.getenv("GTK_THEME");
        return gtkTheme != null && gtkTheme.toLowerCase(Locale.ROOT).contains("dark");
    }
}
