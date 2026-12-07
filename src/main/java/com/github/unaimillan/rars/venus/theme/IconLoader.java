package com.github.unaimillan.rars.venus.theme;

import com.formdev.flatlaf.extras.FlatSVGIcon;
import com.github.unaimillan.rars.Globals;

import javax.swing.ImageIcon;
import java.awt.Color;
import java.net.URL;

/**
 * Loads crisp vector SVG icons for menus and toolbars with automatic Light/Dark
 * theme color adaptation, plus raster application icons.
 */
public final class IconLoader {
    public static final int MENU_ICON_SIZE = 16;
    public static final int TOOLBAR_ICON_SIZE = 20;

    private static final Color BASE_SVG_COLOR = new Color(0x6E, 0x6E, 0x6E);
    private static final Color NEUTRAL_LIGHT = new Color(0x4E, 0x52, 0x58);
    private static final Color NEUTRAL_DARK = new Color(0xCE, 0xD0, 0xD6);
    private static final Color ACCENT_BLUE_LIGHT = new Color(0x1D, 0x6F, 0xE2);
    private static final Color ACCENT_BLUE_DARK = new Color(0x58, 0x9D, 0xF6);
    private static final Color ACCENT_GREEN_LIGHT = new Color(0x2E, 0x9A, 0x45);
    private static final Color ACCENT_GREEN_DARK = new Color(0x57, 0xB9, 0x6A);
    private static final Color ACCENT_RED_LIGHT = new Color(0xD3, 0x38, 0x38);
    private static final Color ACCENT_RED_DARK = new Color(0xEC, 0x6A, 0x6A);

    private static final FlatSVGIcon.ColorFilter NEUTRAL_FILTER = new FlatSVGIcon.ColorFilter()
            .add(BASE_SVG_COLOR, NEUTRAL_LIGHT, NEUTRAL_DARK);
    private static final FlatSVGIcon.ColorFilter BLUE_FILTER = new FlatSVGIcon.ColorFilter()
            .add(BASE_SVG_COLOR, ACCENT_BLUE_LIGHT, ACCENT_BLUE_DARK);
    private static final FlatSVGIcon.ColorFilter GREEN_FILTER = new FlatSVGIcon.ColorFilter()
            .add(BASE_SVG_COLOR, ACCENT_GREEN_LIGHT, ACCENT_GREEN_DARK);
    private static final FlatSVGIcon.ColorFilter RED_FILTER = new FlatSVGIcon.ColorFilter()
            .add(BASE_SVG_COLOR, ACCENT_RED_LIGHT, ACCENT_RED_DARK);

    private IconLoader() {
    }

    /**
     * Loads a 16x16 SVG icon for menu items.
     */
    public static FlatSVGIcon loadMenuIcon(String name) {
        return loadSvgIcon(name, MENU_ICON_SIZE);
    }

    /**
     * Loads a 20x20 SVG icon for toolbar buttons.
     */
    public static FlatSVGIcon loadToolbarIcon(String name) {
        return loadSvgIcon(name, TOOLBAR_ICON_SIZE);
    }

    private static FlatSVGIcon loadSvgIcon(String name, int size) {
        String resourcePath = "icons/" + name + ".svg";
        FlatSVGIcon icon = new FlatSVGIcon(resourcePath, size, size, IconLoader.class.getClassLoader());
        icon.setColorFilter(selectFilter(name));
        return icon;
    }

    private static FlatSVGIcon.ColorFilter selectFilter(String name) {
        if ("play".equals(name)) {
            return GREEN_FILTER;
        }
        if ("stop".equals(name)) {
            return RED_FILTER;
        }
        if ("assemble".equals(name) || "step_forward".equals(name)
                || "step_back".equals(name) || "pause".equals(name)) {
            return BLUE_FILTER;
        }
        return NEUTRAL_FILTER;
    }

    /**
     * Loads the RISC-V application icon from classpath resources.
     */
    public static ImageIcon loadAppIcon() {
        URL url = IconLoader.class.getResource(Globals.imagesPath + "RISC-V.png");
        return url != null ? new ImageIcon(url) : null;
    }
}
