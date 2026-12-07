package com.github.unaimillan.rars.venus.theme;

import com.github.unaimillan.rars.Settings;
import org.junit.jupiter.api.Test;

import java.awt.Color;

import static org.junit.jupiter.api.Assertions.*;

class ThemeManagerTest {

    @Test
    void themeFromIdResolvesAndFallsBackToSystem() {
        assertEquals(RarsTheme.SYSTEM, RarsTheme.fromId(null));
        assertEquals(RarsTheme.SYSTEM, RarsTheme.fromId("unknown_theme"));
        assertEquals(RarsTheme.DARK, RarsTheme.fromId("dark"));
        assertEquals(RarsTheme.ONE_DARK, RarsTheme.fromId("ONE_DARK"));
        assertEquals(RarsTheme.CLASSIC, RarsTheme.fromId("classic"));
    }

    @Test
    void themeColorsProvideAllSettingsSlotsForLightAndDark() {
        for (int pos = 0; pos <= Settings.EDITOR_CARET_COLOR; pos++) {
            Color light = ThemeColors.getSettingsSystemColor(pos, false);
            Color dark = ThemeColors.getSettingsSystemColor(pos, true);
            assertNotNull(light, "Light color missing for slot " + pos);
            assertNotNull(dark, "Dark color missing for slot " + pos);
        }
        assertNotEquals(
                ThemeColors.getSettingsSystemColor(Settings.ODD_ROW_BACKGROUND, false),
                ThemeColors.getSettingsSystemColor(Settings.ODD_ROW_BACKGROUND, true)
        );
    }

    @Test
    void installThemeWorksHeadlesslyForLightAndDark() {
        ThemeManager.installTheme(RarsTheme.LIGHT);
        assertFalse(ThemeManager.isDarkTheme());

        ThemeManager.installTheme(RarsTheme.DARK);
        assertTrue(ThemeManager.isDarkTheme());

        ThemeManager.installTheme(RarsTheme.LIGHT);
        assertNotNull(ThemeManager.getCodeFontFamily());
        assertFalse(ThemeManager.getCodeFontFamily().trim().isEmpty());
    }

    @Test
    void settingsPersistNewThemeUiScaleAndEditorTypeAndSystemColorPreview() {
        Settings settings = new Settings();
        assertNotNull(settings.getTheme());
        assertNotNull(settings.getUIScale());
        assertNotNull(settings.getEditorType());

        for (int pos = 0; pos <= Settings.EDITOR_CARET_COLOR; pos++) {
            assertNotNull(
                    settings.previewColorModeByPosition(pos, Settings.ColorMode.SYSTEM),
                    "SYSTEM color preview null for slot " + pos
            );
        }
    }
}
