package com.github.unaimillan.rars.venus.theme;

import com.formdev.flatlaf.extras.FlatSVGIcon;
import org.junit.jupiter.api.Test;

import javax.swing.ImageIcon;
import javax.swing.JLabel;
import java.awt.Graphics2D;
import java.awt.image.BufferedImage;

import static org.junit.jupiter.api.Assertions.*;

class IconLoaderTest {

    private static final String[] EXPECTED_ICONS = {
            "new", "open", "save", "save_as", "dump",
            "undo", "redo", "cut", "copy", "paste", "find",
            "assemble", "play", "step_forward", "step_back", "pause", "stop", "reset",
            "help", "previous", "next",
            "text_segment", "data_segment", "labels"
    };

    @Test
    void allSvgIconsLoadAndRenderInLightAndDarkThemes() {
        ThemeManager.installTheme(RarsTheme.LIGHT);
        verifyAllIconsRender();

        ThemeManager.installTheme(RarsTheme.DARK);
        verifyAllIconsRender();

        ThemeManager.installTheme(RarsTheme.LIGHT);
    }

    private void verifyAllIconsRender() {
        JLabel dummy = new JLabel();
        for (String name : EXPECTED_ICONS) {
            FlatSVGIcon menuIcon = IconLoader.loadMenuIcon(name);
            assertTrue(menuIcon.hasFound(), "Missing menu SVG icon: " + name);
            assertEquals(IconLoader.MENU_ICON_SIZE, menuIcon.getIconWidth());
            assertEquals(IconLoader.MENU_ICON_SIZE, menuIcon.getIconHeight());
            paintToImage(dummy, menuIcon);

            FlatSVGIcon toolbarIcon = IconLoader.loadToolbarIcon(name);
            assertTrue(toolbarIcon.hasFound(), "Missing toolbar SVG icon: " + name);
            assertEquals(IconLoader.TOOLBAR_ICON_SIZE, toolbarIcon.getIconWidth());
            assertEquals(IconLoader.TOOLBAR_ICON_SIZE, toolbarIcon.getIconHeight());
            paintToImage(dummy, toolbarIcon);
        }
    }

    private void paintToImage(JLabel component, FlatSVGIcon icon) {
        BufferedImage img = new BufferedImage(icon.getIconWidth(), icon.getIconHeight(), BufferedImage.TYPE_INT_ARGB);
        Graphics2D g2 = img.createGraphics();
        try {
            icon.paintIcon(component, g2, 0, 0);
        } finally {
            g2.dispose();
        }
    }

    @Test
    void appIconLoadsFromClasspath() {
        ImageIcon appIcon = IconLoader.loadAppIcon();
        assertNotNull(appIcon);
        assertTrue(appIcon.getIconWidth() > 0);
        assertTrue(appIcon.getIconHeight() > 0);
    }
}
