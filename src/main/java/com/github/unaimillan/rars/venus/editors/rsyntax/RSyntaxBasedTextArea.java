package com.github.unaimillan.rars.venus.editors.rsyntax;

import com.formdev.flatlaf.util.SystemInfo;
import com.github.unaimillan.rars.Globals;
import com.github.unaimillan.rars.Settings;
import com.github.unaimillan.rars.assembler.Directives;
import com.github.unaimillan.rars.riscv.BasicInstruction;
import com.github.unaimillan.rars.riscv.Instruction;
import com.github.unaimillan.rars.venus.EditPane;
import com.github.unaimillan.rars.venus.editors.TextEditingArea;
import com.github.unaimillan.rars.venus.editors.jeditsyntax.PopupHelpItem;
import com.github.unaimillan.rars.venus.editors.jeditsyntax.SyntaxStyle;
import com.github.unaimillan.rars.venus.editors.jeditsyntax.SyntaxUtilities;
import com.github.unaimillan.rars.venus.editors.jeditsyntax.tokenmarker.Token;
import com.github.unaimillan.rars.venus.theme.ThemeColors;
import com.github.unaimillan.rars.venus.theme.ThemeManager;
import org.fife.ui.rsyntaxtextarea.AbstractTokenMakerFactory;
import org.fife.ui.rsyntaxtextarea.RSyntaxTextArea;
import org.fife.ui.rsyntaxtextarea.Style;
import org.fife.ui.rsyntaxtextarea.SyntaxScheme;
import org.fife.ui.rsyntaxtextarea.TokenMakerFactory;
import org.fife.ui.rsyntaxtextarea.TokenTypes;
import org.fife.ui.rtextarea.Gutter;
import org.fife.ui.rtextarea.RTextArea;
import org.fife.ui.rtextarea.RTextScrollPane;
import org.fife.ui.rtextarea.RUndoManager;
import org.fife.ui.rtextarea.ToolTipSupplier;

import javax.swing.AbstractAction;
import javax.swing.JMenuItem;
import javax.swing.JPopupMenu;
import javax.swing.KeyStroke;
import javax.swing.MenuElement;
import javax.swing.MenuSelectionManager;
import javax.swing.SwingUtilities;
import javax.swing.UIManager;
import javax.swing.event.CaretEvent;
import javax.swing.event.CaretListener;
import javax.swing.event.UndoableEditEvent;
import javax.swing.text.BadLocationException;
import javax.swing.text.Document;
import javax.swing.undo.UndoManager;
import java.awt.Color;
import java.awt.Component;
import java.awt.Font;
import java.awt.FontMetrics;
import java.awt.GraphicsEnvironment;
import java.awt.Point;
import java.awt.Rectangle;
import java.awt.Toolkit;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.awt.event.InputEvent;
import java.awt.event.KeyAdapter;
import java.awt.event.KeyEvent;
import java.awt.event.MouseEvent;
import java.awt.event.MouseWheelEvent;
import java.awt.event.MouseWheelListener;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.TreeSet;

/**
 * Modern {@link TextEditingArea} implementation backed by {@link RSyntaxTextArea} 3.6.3,
 * providing HiDPI vector line-number gutter, bracket matching, font zoom,
 * Light/Dark syntax themes, RISC-V hover tooltips, and instruction autocomplete.
 */
public class RSyntaxBasedTextArea implements TextEditingArea, CaretListener {

    public static final String SYNTAX_STYLE_RISCV = "text/riscv";
    private static final int MIN_ZOOM_PT = 8;
    private static final int MAX_ZOOM_PT = 48;

    static {
        TokenMakerFactory factory = TokenMakerFactory.getDefaultInstance();
        if (factory instanceof AbstractTokenMakerFactory) {
            ((AbstractTokenMakerFactory) factory).putMapping(
                    SYNTAX_STYLE_RISCV,
                    RISCVRSyntaxTokenMaker.class.getName(),
                    RISCVRSyntaxTokenMaker.class.getClassLoader()
            );
        }
    }

    private final EditPane editPane;
    private final RarsRSyntaxTextArea textArea;
    private final RTextScrollPane scrollPane;
    private final RUndoManager undoManager;
    private JPopupMenu popupMenu;
    private boolean popupCompletable;
    private int popupSelectedIndex = -1;
    private int baseFontSize;

    public RSyntaxBasedTextArea(EditPane editPane) {
        this.editPane = editPane;
        this.textArea = new RarsRSyntaxTextArea();
        this.undoManager = textArea.getRUndoManager();

        Settings settings = Globals.getSettings();
        Font initialFont = settings.getEditorFont();
        this.baseFontSize = initialFont.getSize();

        textArea.setSyntaxEditingStyle(SYNTAX_STYLE_RISCV);
        textArea.setCodeFoldingEnabled(false);
        textArea.setAntiAliasingEnabled(true);
        textArea.setBracketMatchingEnabled(true);
        textArea.setAnimateBracketMatching(true);
        textArea.setMarkOccurrences(true);
        textArea.setTabsEmulated(false);
        textArea.setFont(initialFont);
        textArea.setTabSize(settings.getEditorTabSize());
        textArea.setHighlightCurrentLine(settings.getBooleanSetting(Settings.Bool.EDITOR_CURRENT_LINE_HIGHLIGHTING));
        textArea.setAutoIndentEnabled(settings.getBooleanSetting(Settings.Bool.AUTO_INDENT));
        setCaretBlinkRate(settings.getCaretBlinkRate());

        scrollPane = new RTextScrollPane(textArea,
                settings.getBooleanSetting(Settings.Bool.EDITOR_LINE_NUMBERS_DISPLAYED));

        installHoverTooltips();
        installPopupCompletion();
        installZoomHandlers();
        textArea.addCaretListener(this);
        updateSyntaxStyles();
    }

    public RSyntaxTextArea getTextArea() {
        return textArea;
    }

    public void setLineNumbersEnabled(boolean enabled) {
        scrollPane.setLineNumbersEnabled(enabled);
    }

    @Override
    public Component getOuterComponent() {
        return scrollPane;
    }

    @Override
    public void copy() {
        textArea.copy();
    }

    @Override
    public void cut() {
        textArea.cut();
    }

    @Override
    public void paste() {
        textArea.paste();
    }

    @Override
    public void selectAll() {
        textArea.selectAll();
    }

    @Override
    public int getCaretPosition() {
        return textArea.getCaretPosition();
    }

    @Override
    public void setCaretPosition(int position) {
        int clamped = Math.max(0, Math.min(position, textArea.getDocument().getLength()));
        textArea.setCaretPosition(clamped);
    }

    @Override
    public Document getDocument() {
        return textArea.getDocument();
    }

    @Override
    public String getSelectedText() {
        return textArea.getSelectedText();
    }

    @Override
    public int getSelectionStart() {
        return textArea.getSelectionStart();
    }

    @Override
    public int getSelectionEnd() {
        return textArea.getSelectionEnd();
    }

    @Override
    public void setSelectionStart(int pos) {
        textArea.setSelectionStart(pos);
    }

    @Override
    public void setSelectionEnd(int pos) {
        textArea.setSelectionEnd(pos);
    }

    @Override
    public void select(int selectionStart, int selectionEnd) {
        textArea.select(selectionStart, selectionEnd);
    }

    @Override
    public String getText() {
        return textArea.getText();
    }

    @Override
    public void setText(String text) {
        textArea.setText(text);
    }

    @Override
    public void replaceSelection(String str) {
        textArea.replaceSelection(str);
    }

    @Override
    public UndoManager getUndoManager() {
        return undoManager;
    }

    @Override
    public void undo() {
        textArea.undoLastAction();
        setCaretVisible(true);
    }

    @Override
    public void redo() {
        textArea.redoLastAction();
        setCaretVisible(true);
    }

    @Override
    public void discardAllUndoableEdits() {
        undoManager.discardAllEdits();
    }

    @Override
    public void setEditable(boolean editable) {
        textArea.setEditable(editable);
    }

    @Override
    public void setFont(Font f) {
        if (f != null) {
            baseFontSize = f.getSize();
            textArea.setFont(f);
            if (scrollPane != null && scrollPane.getGutter() != null) {
                scrollPane.getGutter().setLineNumberFont(new Font(f.getFamily(), Font.PLAIN, f.getSize()));
            }
            updateSyntaxStyles();
        }
    }

    @Override
    public Font getFont() {
        return textArea.getFont();
    }

    @Override
    public boolean requestFocusInWindow() {
        return textArea.requestFocusInWindow();
    }

    @Override
    public FontMetrics getFontMetrics(Font f) {
        return textArea.getFontMetrics(f);
    }

    @Override
    public void setBackground(Color c) {
        textArea.setBackground(c);
    }

    @Override
    public void setEnabled(boolean enabled) {
        textArea.setEnabled(enabled);
    }

    @Override
    public void grabFocus() {
        textArea.grabFocus();
    }

    @Override
    public void revalidate() {
        scrollPane.revalidate();
        textArea.revalidate();
    }

    @Override
    public void setSourceCode(String code, boolean editable) {
        textArea.setText(code);
        textArea.setEditable(editable);
        textArea.setEnabled(editable);
        setCaretPosition(0);
        updateSyntaxStyles();
        if (editable) {
            textArea.requestFocusInWindow();
        }
    }

    @Override
    public void setCaretVisible(boolean vis) {
        if (textArea.getCaret() != null) {
            textArea.getCaret().setVisible(vis);
        }
    }

    @Override
    public void setSelectionVisible(boolean vis) {
        if (textArea.getCaret() != null) {
            textArea.getCaret().setSelectionVisible(vis);
        }
    }

    @Override
    public void setLineHighlightEnabled(boolean highlight) {
        textArea.setHighlightCurrentLine(highlight);
    }

    @Override
    public void setCaretBlinkRate(int rate) {
        if (textArea.getCaret() != null && rate >= 0) {
            textArea.getCaret().setBlinkRate(rate);
        }
    }

    @Override
    public void setTabSize(int chars) {
        textArea.setTabSize(chars);
    }

    @Override
    public void updateSyntaxStyles() {
        Settings settings = Globals.getSettings();
        boolean dark = ThemeManager.isDarkTheme();
        boolean editable = textArea.isEditable();

        Color bg = settings.getColorSettingByPosition(Settings.EDITOR_BACKGROUND);
        Color fg = settings.getColorSettingByPosition(Settings.EDITOR_FOREGROUND);
        Color lineHighlight = settings.getColorSettingByPosition(Settings.EDITOR_LINE_HIGHLIGHT);
        Color selBg = settings.getColorSettingByPosition(Settings.EDITOR_SELECTION_COLOR);
        Color caretColor = settings.getColorSettingByPosition(Settings.EDITOR_CARET_COLOR);

        if (!editable) {
            bg = dark ? bg.brighter() : bg.darker();
            fg = dark ? fg.darker() : fg.brighter();
        }

        textArea.setBackground(bg);
        textArea.setForeground(fg);
        textArea.setCurrentLineHighlightColor(lineHighlight);
        textArea.setSelectionColor(selBg);
        textArea.setCaretColor(caretColor);
        textArea.setMatchedBracketBGColor(selBg);
        textArea.setMatchedBracketBorderColor(ThemeColors.getBorderColor());
        textArea.setMarkOccurrencesColor(ThemeColors.getSelectionBackground());

        Font editorFont = textArea.getFont();
        SyntaxScheme scheme = new SyntaxScheme(editorFont, false);
        SyntaxStyle[] defaults = SyntaxUtilities.getDefaultSyntaxStyles();
        SyntaxStyle[] current = SyntaxUtilities.getCurrentSyntaxStyles();

        scheme.setStyle(TokenTypes.IDENTIFIER, new Style(fg));
        scheme.setStyle(TokenTypes.SEPARATOR, new Style(fg));
        scheme.setStyle(TokenTypes.OPERATOR, new Style(fg));
        scheme.setStyle(TokenTypes.COMMENT_EOL, buildTokenStyle(Token.COMMENT1, defaults, current, editorFont,
                dark ? new Color(0x7A, 0x7E, 0x85) : new Color(0x00, 0x99, 0x33), dark));
        scheme.setStyle(TokenTypes.LITERAL_STRING_DOUBLE_QUOTE, buildTokenStyle(Token.LITERAL1, defaults, current, editorFont,
                dark ? new Color(0x6A, 0xAB, 0x73) : new Color(0x00, 0x80, 0x00), dark));
        scheme.setStyle(TokenTypes.LITERAL_CHAR, buildTokenStyle(Token.LITERAL2, defaults, current, editorFont,
                dark ? new Color(0x6A, 0xAB, 0x73) : new Color(0x00, 0x80, 0x00), dark));
        scheme.setStyle(TokenTypes.FUNCTION, buildTokenStyle(Token.LABEL, defaults, current, editorFont,
                dark ? new Color(0xFF, 0xC6, 0x6D) : new Color(0x79, 0x5E, 0x26), dark));
        scheme.setStyle(TokenTypes.RESERVED_WORD, buildTokenStyle(Token.KEYWORD1, defaults, current, editorFont,
                dark ? new Color(0xCF, 0x8E, 0x6D) : new Color(0x00, 0x33, 0xB3), dark));
        scheme.setStyle(TokenTypes.RESERVED_WORD_2, buildTokenStyle(Token.KEYWORD2, defaults, current, editorFont,
                dark ? new Color(0xC7, 0x7D, 0xBB) : new Color(0x87, 0x10, 0x94), dark));
        scheme.setStyle(TokenTypes.VARIABLE, buildTokenStyle(Token.KEYWORD3, defaults, current, editorFont,
                dark ? new Color(0x56, 0xA8, 0xF5) : new Color(0xB3, 0x1D, 0x28), dark));
        scheme.setStyle(TokenTypes.PREPROCESSOR, buildTokenStyle(Token.MACRO_ARG, defaults, current, editorFont,
                dark ? new Color(0xB3, 0xAE, 0x60) : new Color(0x80, 0x80, 0x00), dark));
        Color errorColor = dark ? new Color(0xF7, 0x54, 0x64) : Color.RED;
        scheme.setStyle(TokenTypes.ERROR_STRING_DOUBLE, new Style(errorColor));
        scheme.setStyle(TokenTypes.ERROR_CHAR, new Style(errorColor));
        Color numberColor = dark ? new Color(0x2A, 0xAC, 0xB8) : new Color(0x17, 0x50, 0xEB);
        scheme.setStyle(TokenTypes.LITERAL_NUMBER_DECIMAL_INT, new Style(numberColor));
        scheme.setStyle(TokenTypes.LITERAL_NUMBER_HEXADECIMAL, new Style(numberColor));

        textArea.setSyntaxScheme(scheme);

        if (scrollPane != null) {
            Gutter gutter = scrollPane.getGutter();
            Color gutterBg = UIManager.getColor("Panel.background");
            if (gutterBg == null) {
                gutterBg = ThemeColors.getPanelBackground();
            }
            gutter.setBackground(gutterBg);
            gutter.setBorderColor(ThemeColors.getBorderColor());
            gutter.setLineNumberColor(dark ? new Color(0x6F, 0x73, 0x7A) : new Color(0x78, 0x78, 0x78));
            gutter.setCurrentLineNumberColor(fg);
            gutter.setLineNumberFont(new Font(editorFont.getFamily(), Font.PLAIN, editorFont.getSize()));
        }
    }

    private static Style buildTokenStyle(int tokenId, SyntaxStyle[] defaults, SyntaxStyle[] current,
                                         Font baseFont, Color darkPaletteColor, boolean dark) {
        SyntaxStyle chosen = current[tokenId];
        SyntaxStyle def = defaults[tokenId];
        Color color = chosen.getColor();
        // When running a Dark theme and the user still has the legacy light default color, use the Dark palette color
        if (dark && color.equals(def.getColor())) {
            color = darkPaletteColor;
        }
        int styleFlags = (chosen.isBold() ? Font.BOLD : 0) | (chosen.isItalic() ? Font.ITALIC : 0);
        Font font = (styleFlags == baseFont.getStyle()) ? baseFont : baseFont.deriveFont(styleFlags);
        return new Style(color, null, font);
    }

    @Override
    public int doFindText(String find, boolean caseSensitive) {
        int findPosn = textArea.getCaretPosition();
        int nextPosn = nextIndex(textArea.getText(), find, findPosn, caseSensitive);
        if (nextPosn >= 0) {
            textArea.requestFocusInWindow();
            textArea.select(nextPosn, nextPosn + find.length());
            return TEXT_FOUND;
        }
        return TEXT_NOT_FOUND;
    }

    @Override
    public int doReplace(String find, String replace, boolean caseSensitive) {
        String selected = textArea.getSelectedText();
        boolean matchesSelection = find != null && selected != null
                && (caseSensitive ? find.equals(selected) : find.equalsIgnoreCase(selected));
        if (!matchesSelection || textArea.getSelectionEnd() != textArea.getCaretPosition()) {
            return doFindText(find, caseSensitive);
        }
        int start = textArea.getSelectionStart();
        textArea.grabFocus();
        textArea.select(start, start + find.length());
        textArea.beginAtomicEdit();
        try {
            textArea.replaceSelection(replace);
        } finally {
            textArea.endAtomicEdit();
        }
        if (editPane != null) {
            editPane.updateUndoAndRedoState();
        }
        textArea.setCaretPosition(start + replace.length());
        return (doFindText(find, caseSensitive) == TEXT_NOT_FOUND)
                ? TEXT_REPLACED_NOT_FOUND_NEXT
                : TEXT_REPLACED_FOUND_NEXT;
    }

    @Override
    public int doReplaceAll(String find, String replace, boolean caseSensitive) {
        if (find == null || find.isEmpty()) {
            return 0;
        }
        int findPosn = 0;
        int replaceCount = 0;
        textArea.beginAtomicEdit();
        try {
            while (true) {
                int nextPosn = nextIndex(textArea.getText(), find, findPosn, caseSensitive);
                if (nextPosn < 0 || nextPosn < findPosn) {
                    break;
                }
                textArea.select(nextPosn, nextPosn + find.length());
                textArea.replaceSelection(replace);
                findPosn = nextPosn + replace.length();
                replaceCount++;
            }
        } finally {
            textArea.endAtomicEdit();
        }
        if (replaceCount > 0 && editPane != null) {
            editPane.updateUndoAndRedoState();
        }
        return replaceCount;
    }

    private int nextIndex(String input, String find, int start, boolean caseSensitive) {
        int textPosn = -1;
        if (input != null && find != null && !find.isEmpty() && start <= input.length()) {
            if (caseSensitive) {
                textPosn = input.indexOf(find, start);
                if (start > 0 && textPosn < 0) {
                    textPosn = input.indexOf(find);
                }
            } else {
                String lowerInput = input.toLowerCase();
                String lowerFind = find.toLowerCase();
                textPosn = lowerInput.indexOf(lowerFind, start);
                if (start > 0 && textPosn < 0) {
                    textPosn = lowerInput.indexOf(lowerFind);
                }
            }
        }
        return textPosn;
    }

    @Override
    public void caretUpdate(CaretEvent e) {
        if (editPane != null) {
            editPane.displayCaretPosition(e.getDot());
        }
    }

    private void installZoomHandlers() {
        final int shortcutMask = GraphicsEnvironment.isHeadless()
                ? (SystemInfo.isMacOS ? InputEvent.META_MASK : InputEvent.CTRL_MASK)
                : Toolkit.getDefaultToolkit().getMenuShortcutKeyMask();
        textArea.addMouseWheelListener(new MouseWheelListener() {
            @Override
            public void mouseWheelMoved(MouseWheelEvent e) {
                if ((e.getModifiers() & shortcutMask) != 0 || e.isControlDown()) {
                    adjustFontSize(e.getWheelRotation() < 0 ? 1 : -1);
                } else {
                    scrollPane.dispatchEvent(SwingUtilities.convertMouseEvent(textArea, e, scrollPane));
                }
            }
        });

        textArea.getInputMap().put(KeyStroke.getKeyStroke(KeyEvent.VK_EQUALS, shortcutMask), "rarsZoomIn");
        textArea.getInputMap().put(KeyStroke.getKeyStroke(KeyEvent.VK_ADD, shortcutMask), "rarsZoomIn");
        textArea.getActionMap().put("rarsZoomIn", new AbstractAction() {
            @Override
            public void actionPerformed(ActionEvent e) {
                adjustFontSize(1);
            }
        });

        textArea.getInputMap().put(KeyStroke.getKeyStroke(KeyEvent.VK_MINUS, shortcutMask), "rarsZoomOut");
        textArea.getInputMap().put(KeyStroke.getKeyStroke(KeyEvent.VK_SUBTRACT, shortcutMask), "rarsZoomOut");
        textArea.getActionMap().put("rarsZoomOut", new AbstractAction() {
            @Override
            public void actionPerformed(ActionEvent e) {
                adjustFontSize(-1);
            }
        });

        textArea.getInputMap().put(KeyStroke.getKeyStroke(KeyEvent.VK_0, shortcutMask), "rarsZoomReset");
        textArea.getInputMap().put(KeyStroke.getKeyStroke(KeyEvent.VK_NUMPAD0, shortcutMask), "rarsZoomReset");
        textArea.getActionMap().put("rarsZoomReset", new AbstractAction() {
            @Override
            public void actionPerformed(ActionEvent e) {
                Font current = textArea.getFont();
                applyZoomedFont(current.deriveFont((float) baseFontSize));
            }
        });
    }

    private void adjustFontSize(int delta) {
        Font current = textArea.getFont();
        int nextSize = Math.max(MIN_ZOOM_PT, Math.min(MAX_ZOOM_PT, current.getSize() + delta));
        if (nextSize != current.getSize()) {
            applyZoomedFont(current.deriveFont((float) nextSize));
        }
    }

    private void applyZoomedFont(Font font) {
        textArea.setFont(font);
        if (scrollPane != null && scrollPane.getGutter() != null) {
            scrollPane.getGutter().setLineNumberFont(new Font(font.getFamily(), Font.PLAIN, font.getSize()));
        }
        updateSyntaxStyles();
    }

    private void installHoverTooltips() {
        textArea.setToolTipSupplier(new ToolTipSupplier() {
            @Override
            public String getToolTipText(RTextArea rta, MouseEvent evt) {
                if (evt == null) {
                    return null;
                }
                int offset = textArea.viewToModel(evt.getPoint());
                if (offset < 0) {
                    return null;
                }
                org.fife.ui.rsyntaxtextarea.Token tok = textArea.modelToToken(offset);
                if (tok == null) {
                    return null;
                }
                ArrayList<PopupHelpItem> matches = getExactMatchHelp(tok);
                if (matches == null || matches.isEmpty()) {
                    return null;
                }
                int maxExampleLength = PopupHelpItem.maxExampleLength(matches);
                StringBuilder html = new StringBuilder("<html>");
                for (int i = 0; i < matches.size(); i++) {
                    PopupHelpItem item = matches.get(i);
                    if (i > 0) {
                        html.append("<br>");
                    }
                    html.append("<tt><b>")
                            .append(item.getExamplePaddedToLength(maxExampleLength).replace(" ", "&nbsp;"))
                            .append("</b></tt>&nbsp;&nbsp;")
                            .append(item.getDescription());
                }
                html.append("</html>");
                return html.toString();
            }
        });
    }

    private void installPopupCompletion() {
        textArea.addKeyListener(new KeyAdapter() {
            @Override
            public void keyPressed(KeyEvent e) {
                handlePopupKeyPressed(e, popupMenu != null && popupMenu.isVisible());
            }

            @Override
            public void keyReleased(KeyEvent e) {
                if (e.isConsumed() || e.isControlDown() || e.isMetaDown() || e.isAltDown()) {
                    return;
                }
                int code = e.getKeyCode();
                if (code == KeyEvent.VK_UP || code == KeyEvent.VK_DOWN
                        || code == KeyEvent.VK_LEFT || code == KeyEvent.VK_RIGHT
                        || code == KeyEvent.VK_ENTER
                        || code == KeyEvent.VK_ESCAPE || code == KeyEvent.VK_SHIFT
                        || code == KeyEvent.VK_CONTROL || code == KeyEvent.VK_ALT || code == KeyEvent.VK_META) {
                    return;
                }
                if (Globals.getSettings().getBooleanSetting(Settings.Bool.POPUP_INSTRUCTION_GUIDANCE)) {
                    SwingUtilities.invokeLater(new Runnable() {
                        @Override
                        public void run() {
                            updateInstructionPopup();
                        }
                    });
                } else if (popupMenu != null) {
                    popupMenu.setVisible(false);
                }
            }
        });
    }

    boolean handlePopupKeyPressed(KeyEvent e, boolean popupVisible) {
        if (!popupVisible || popupMenu == null) {
            return false;
        }
        int code = e.getKeyCode();
        if (code == KeyEvent.VK_ESCAPE) {
            hidePopup();
            e.consume();
            return true;
        }
        if (code == KeyEvent.VK_UP || code == KeyEvent.VK_DOWN) {
            if (!popupCompletable || popupMenu.getComponentCount() == 0) {
                hidePopup();
                return false;
            }
            int count = popupMenu.getComponentCount();
            if (popupSelectedIndex < 0) {
                popupSelectedIndex = (code == KeyEvent.VK_DOWN) ? 0 : count - 1;
            } else {
                popupSelectedIndex = (code == KeyEvent.VK_DOWN)
                        ? (popupSelectedIndex + 1) % count
                        : (popupSelectedIndex - 1 + count) % count;
            }
            if (popupMenu.isVisible()) {
                final int targetIndex = popupSelectedIndex;
                SwingUtilities.invokeLater(new Runnable() {
                    @Override
                    public void run() {
                        if (popupMenu != null && popupMenu.isVisible()
                                && targetIndex >= 0 && targetIndex < popupMenu.getComponentCount()) {
                            MenuSelectionManager.defaultManager().setSelectedPath(
                                    new MenuElement[]{popupMenu, (MenuElement) popupMenu.getComponent(targetIndex)});
                        }
                    }
                });
            }
            e.consume();
            return true;
        }
        if (code == KeyEvent.VK_ENTER || code == KeyEvent.VK_TAB) {
            JMenuItem selectedItem = null;
            if (popupCompletable) {
                if (popupSelectedIndex >= 0 && popupSelectedIndex < popupMenu.getComponentCount()) {
                    Component comp = popupMenu.getComponent(popupSelectedIndex);
                    if (comp instanceof JMenuItem) {
                        selectedItem = (JMenuItem) comp;
                    }
                }
                if (selectedItem == null) {
                    MenuElement[] path = MenuSelectionManager.defaultManager().getSelectedPath();
                    if (path.length > 0 && path[path.length - 1] instanceof JMenuItem) {
                        JMenuItem pathItem = (JMenuItem) path[path.length - 1];
                        if (pathItem.getParent() == popupMenu) {
                            selectedItem = pathItem;
                        }
                    }
                }
            }
            if (selectedItem != null && selectedItem.isEnabled() && selectedItem.getActionListeners().length > 0) {
                selectedItem.getActionListeners()[0].actionPerformed(new ActionEvent(
                        selectedItem, ActionEvent.ACTION_PERFORMED, code == KeyEvent.VK_TAB ? "\t" : " "));
                e.consume();
                return true;
            }
            hidePopup();
            return false;
        }
        return false;
    }

    private void updateInstructionPopup() {
        if (!textArea.isShowing() || !textArea.isEditable()) {
            return;
        }
        try {
            int caret = textArea.getCaretPosition();
            int line = textArea.getLineOfOffset(caret);
            int lineStart = textArea.getLineStartOffset(line);
            String lineText = textArea.getText(lineStart, caret - lineStart);
            int commentIdx = lineText.indexOf('#');
            if (commentIdx >= 0) {
                hidePopup();
                return;
            }
            ArrayList<PopupHelpItem> matches = findPopupMatches(lineText);
            if (matches == null || matches.isEmpty()) {
                hidePopup();
                return;
            }
            Rectangle caretRect = textArea.modelToView(caret);
            if (caretRect == null) {
                return;
            }
            populatePopupMenu(matches);
            popupMenu.show(textArea, caretRect.x, caretRect.y + caretRect.height);
            textArea.requestFocusInWindow();
        } catch (BadLocationException ignored) {
            hidePopup();
        }
    }

    void populatePopupMenu(ArrayList<PopupHelpItem> matches) {
        if (popupMenu == null) {
            popupMenu = new JPopupMenu();
        }
        popupMenu.removeAll();
        popupSelectedIndex = -1;
        popupCompletable = false;
        int maxLen = PopupHelpItem.maxExampleLength(matches);
        for (final PopupHelpItem item : matches) {
            String label = "<html><tt>" + item.getExamplePaddedToLength(maxLen + 2).replace(" ", "&nbsp;")
                    + "</tt>" + item.getDescription() + "</html>";
            JMenuItem menuItem = new JMenuItem(label);
            if (!item.getExact()) {
                popupCompletable = true;
                menuItem.addActionListener(new ActionListener() {
                    @Override
                    public void actionPerformed(ActionEvent e) {
                        String prefix = item.getTokenText();
                        String full = item.getExample();
                        String suffix = "\t".equals(e.getActionCommand()) ? "\t" : " ";
                        if (full.length() >= prefix.length()) {
                            textArea.replaceSelection(full.substring(prefix.length()) + suffix);
                        }
                        hidePopup();
                    }
                });
            }
            popupMenu.add(menuItem);
        }
    }

    private void hidePopup() {
        if (popupMenu != null && popupMenu.isVisible()) {
            popupMenu.setVisible(false);
        }
        popupSelectedIndex = -1;
        popupCompletable = false;
    }

    private ArrayList<PopupHelpItem> getExactMatchHelp(org.fife.ui.rsyntaxtextarea.Token tok) {
        if (tok == null) {
            return null;
        }
        String text = tok.getLexeme();
        if (tok.getType() == TokenTypes.RESERVED_WORD) {
            ArrayList<Instruction> matches = Globals.instructionSet.matchOperator(text);
            if (matches != null && !matches.isEmpty()) {
                ArrayList<PopupHelpItem> items = new ArrayList<>();
                boolean extended = Globals.getSettings().getBooleanSetting(Settings.Bool.EXTENDED_ASSEMBLER_ENABLED);
                for (Instruction inst : matches) {
                    if (extended || inst instanceof BasicInstruction) {
                        items.add(new PopupHelpItem(text, inst.getExampleFormat(), inst.getDescription(), true));
                    }
                }
                if (items.isEmpty()) {
                    items.add(new PopupHelpItem(text, text, "(is not a basic instruction)", true));
                }
                return items;
            }
        } else if (tok.getType() == TokenTypes.RESERVED_WORD_2) {
            Directives dir = Directives.matchDirective(text);
            if (dir != null) {
                ArrayList<PopupHelpItem> items = new ArrayList<>();
                items.add(new PopupHelpItem(text, dir.getName(), dir.getDescription(), true));
                return items;
            }
        }
        return null;
    }

    private ArrayList<PopupHelpItem> findPopupMatches(String lineBeforeCaret) {
        String trimmed = lineBeforeCaret.trim();
        if (trimmed.isEmpty()) {
            return null;
        }
        int colon = trimmed.indexOf(':');
        if (colon >= 0) {
            trimmed = trimmed.substring(colon + 1).trim();
        }
        if (trimmed.isEmpty()) {
            return null;
        }
        String[] parts = trimmed.split("\\s+");
        if (parts.length == 1 && !Character.isWhitespace(lineBeforeCaret.charAt(lineBeforeCaret.length() - 1))) {
            String token = parts[0];
            if (token.startsWith(".")) {
                ArrayList<Directives> dirs = Directives.prefixMatchDirectives(token);
                if (dirs == null || dirs.isEmpty()) {
                    return null;
                }
                ArrayList<PopupHelpItem> out = new ArrayList<>();
                for (Directives d : dirs) {
                    out.add(new PopupHelpItem(token, d.getName(), d.getDescription(), false));
                }
                return out;
            }
            if (token.length() >= Globals.getSettings().getEditorPopupPrefixLength()) {
                return prefixInstructions(token);
            }
            return null;
        }
        // Keyword already present earlier on the line -> show exact syntax help for it
        String first = parts[0];
        if (first.startsWith(".")) {
            Directives d = Directives.matchDirective(first);
            if (d != null) {
                ArrayList<PopupHelpItem> out = new ArrayList<>();
                out.add(new PopupHelpItem(first, d.getName(), d.getDescription(), true));
                return out;
            }
        } else {
            ArrayList<Instruction> insts = Globals.instructionSet.matchOperator(first);
            if (insts != null && !insts.isEmpty()) {
                ArrayList<PopupHelpItem> out = new ArrayList<>();
                boolean extended = Globals.getSettings().getBooleanSetting(Settings.Bool.EXTENDED_ASSEMBLER_ENABLED);
                for (Instruction inst : insts) {
                    if (extended || inst instanceof BasicInstruction) {
                        out.add(new PopupHelpItem(first, inst.getExampleFormat(), inst.getDescription(), true));
                    }
                }
                return out.isEmpty() ? null : out;
            }
        }
        return null;
    }

    private ArrayList<PopupHelpItem> prefixInstructions(String prefix) {
        ArrayList<Instruction> matches = Globals.instructionSet.prefixMatchOperator(prefix);
        if (matches == null || matches.isEmpty()) {
            return null;
        }
        boolean extended = Globals.getSettings().getBooleanSetting(Settings.Bool.EXTENDED_ASSEMBLER_ENABLED);
        HashMap<String, String> descByMnemonic = new HashMap<>();
        TreeSet<String> mnemonics = new TreeSet<>();
        for (Instruction inst : matches) {
            if (extended || inst instanceof BasicInstruction) {
                String mnemonic = inst.getExampleFormat().split(" ")[0];
                if (!descByMnemonic.containsKey(mnemonic)) {
                    mnemonics.add(mnemonic);
                    descByMnemonic.put(mnemonic, inst.getDescription());
                }
            }
        }
        if (mnemonics.isEmpty()) {
            return null;
        }
        ArrayList<PopupHelpItem> results = new ArrayList<>();
        for (String mnemonic : mnemonics) {
            results.add(new PopupHelpItem(prefix, mnemonic, descByMnemonic.get(mnemonic), false));
        }
        return results;
    }

    /**
     * Subclass exposing {@link RUndoManager} and forwarding undo state changes to {@link EditPane}.
     */
    private class RarsRSyntaxTextArea extends RSyntaxTextArea {
        private RUndoManager rUndoManager;

        RUndoManager getRUndoManager() {
            return rUndoManager;
        }

        @Override
        protected RUndoManager createUndoManager() {
            rUndoManager = new RUndoManager(this) {
                @Override
                public void undoableEditHappened(UndoableEditEvent e) {
                    super.undoableEditHappened(e);
                    if (editPane != null && Globals.getGui() != null) {
                        editPane.updateUndoAndRedoState();
                    }
                }

                @Override
                public void updateActions() {
                    super.updateActions();
                    if (editPane != null && Globals.getGui() != null) {
                        editPane.updateUndoAndRedoState();
                    }
                }
            };
            return rUndoManager;
        }

        @Override
        protected String getToolTipTextImpl(MouseEvent e) {
            return super.getToolTipTextImpl(e);
        }
    }
}
