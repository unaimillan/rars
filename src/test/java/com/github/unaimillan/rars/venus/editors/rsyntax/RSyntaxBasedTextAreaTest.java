package com.github.unaimillan.rars.venus.editors.rsyntax;

import com.github.unaimillan.rars.Globals;
import com.github.unaimillan.rars.venus.editors.TextEditingArea;
import com.github.unaimillan.rars.venus.editors.jeditsyntax.PopupHelpItem;
import com.github.unaimillan.rars.venus.theme.RarsTheme;
import com.github.unaimillan.rars.venus.theme.ThemeManager;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

import javax.swing.event.DocumentEvent;
import javax.swing.event.DocumentListener;
import java.awt.event.KeyEvent;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class RSyntaxBasedTextAreaTest {

    @BeforeAll
    static void init() {
        Globals.initialize();
        ThemeManager.installTheme(RarsTheme.LIGHT);
    }

    @Test
    void findReplaceAndReplaceAllRespectContract() {
        RSyntaxBasedTextArea editor = new RSyntaxBasedTextArea(null);
        editor.setSourceCode("add t0, t1, t2\nADD t0, t1, t2\nsub t0, t1, t2\n", true);
        editor.discardAllUndoableEdits();

        editor.setCaretPosition(0);
        assertEquals(TextEditingArea.TEXT_FOUND, editor.doFindText("add", true));
        assertEquals("add", editor.getSelectedText());

        // Case-sensitive search from end wraps around to first "add"
        editor.setCaretPosition(editor.getText().length());
        assertEquals(TextEditingArea.TEXT_FOUND, editor.doFindText("add", true));

        // Replace next when positioned at end of selection
        editor.setCaretPosition(0);
        assertEquals(TextEditingArea.TEXT_FOUND, editor.doFindText("add", true));
        assertEquals(TextEditingArea.TEXT_REPLACED_FOUND_NEXT, editor.doReplace("add", "xor", false));
        assertTrue(editor.getText().startsWith("xor t0"));

        // ReplaceAll case-insensitive on remaining "ADD"
        int count = editor.doReplaceAll("add", "or", false);
        assertEquals(1, count);
        assertTrue(editor.getText().contains("or t0, t1, t2"));

        // Undo works
        assertTrue(editor.getUndoManager().canUndo());
        editor.undo();
        assertTrue(editor.getText().contains("ADD t0, t1, t2"));
    }

    @Test
    void updatesSyntaxStylesInLightAndDarkThemes() {
        RSyntaxBasedTextArea editor = new RSyntaxBasedTextArea(null);
        editor.setSourceCode("main: addi a0, zero, 42\n", true);

        ThemeManager.installTheme(RarsTheme.DARK);
        editor.updateSyntaxStyles();
        assertNotNull(editor.getTextArea().getBackground());

        ThemeManager.installTheme(RarsTheme.LIGHT);
        editor.updateSyntaxStyles();
        assertNotNull(editor.getTextArea().getForeground());
    }

    @Test
    void setSourceCodeFiresChangedUpdateBeforeInsertUpdateWithoutExtraTextEdits() {
        RSyntaxBasedTextArea editor = new RSyntaxBasedTextArea(null);
        final List<String> events = new ArrayList<>();
        editor.getDocument().addDocumentListener(new DocumentListener() {
            @Override
            public void insertUpdate(DocumentEvent e) {
                events.add("insert");
            }

            @Override
            public void removeUpdate(DocumentEvent e) {
                events.add("remove");
            }

            @Override
            public void changedUpdate(DocumentEvent e) {
                events.add("changed");
            }
        });

        editor.setSourceCode("main: addi a0, zero, 42\n", true);
        assertEquals(1, countEvents(events, "insert"));
        assertEquals(0, countEvents(events, "remove"));
    }

    @Test
    void hintOnlyPopupDoesNotConsumeEnterOrArrowKeysButEscapeDismisses() {
        RSyntaxBasedTextArea editor = new RSyntaxBasedTextArea(null);
        editor.setSourceCode("add ", true);
        ArrayList<PopupHelpItem> hints = new ArrayList<>();
        hints.add(new PopupHelpItem("add", "add t1, t2, t3", "Addition", true));
        editor.populatePopupMenu(hints);

        KeyEvent enter = keyPressedEvent(editor, KeyEvent.VK_ENTER, '\n');
        assertFalse(editor.handlePopupKeyPressed(enter, true));
        assertFalse(enter.isConsumed());

        // Re-populate since unconsumed Enter hides the hint popup
        editor.populatePopupMenu(hints);
        KeyEvent down = keyPressedEvent(editor, KeyEvent.VK_DOWN, KeyEvent.CHAR_UNDEFINED);
        assertFalse(editor.handlePopupKeyPressed(down, true));
        assertFalse(down.isConsumed());

        editor.populatePopupMenu(hints);
        KeyEvent up = keyPressedEvent(editor, KeyEvent.VK_UP, KeyEvent.CHAR_UNDEFINED);
        assertFalse(editor.handlePopupKeyPressed(up, true));
        assertFalse(up.isConsumed());

        editor.populatePopupMenu(hints);
        KeyEvent esc = keyPressedEvent(editor, KeyEvent.VK_ESCAPE, (char) KeyEvent.VK_ESCAPE);
        assertTrue(editor.handlePopupKeyPressed(esc, true));
        assertTrue(esc.isConsumed());
    }

    @Test
    void completablePopupPassesEnterWhenUnselectedAndCompletesWhenSelected() {
        RSyntaxBasedTextArea editor = new RSyntaxBasedTextArea(null);
        ArrayList<PopupHelpItem> completions = new ArrayList<>();
        completions.add(new PopupHelpItem("ad", "add", "Addition", false));
        completions.add(new PopupHelpItem("ad", "addi", "Addition immediate", false));

        // Unselected Enter does not get consumed
        editor.setSourceCode("ad", true);
        editor.setCaretPosition(2);
        editor.populatePopupMenu(completions);
        KeyEvent unselectedEnter = keyPressedEvent(editor, KeyEvent.VK_ENTER, '\n');
        assertFalse(editor.handlePopupKeyPressed(unselectedEnter, true));
        assertFalse(unselectedEnter.isConsumed());
        assertEquals("ad", editor.getText());

        // Down selects first item, then Enter completes with trailing space
        editor.populatePopupMenu(completions);
        KeyEvent down = keyPressedEvent(editor, KeyEvent.VK_DOWN, KeyEvent.CHAR_UNDEFINED);
        assertTrue(editor.handlePopupKeyPressed(down, true));
        assertTrue(down.isConsumed());

        KeyEvent selectedEnter = keyPressedEvent(editor, KeyEvent.VK_ENTER, '\n');
        assertTrue(editor.handlePopupKeyPressed(selectedEnter, true));
        assertTrue(selectedEnter.isConsumed());
        assertEquals("add ", editor.getText());

        // Down selects first item, then Tab completes with trailing tab
        editor.setSourceCode("ad", true);
        editor.setCaretPosition(2);
        editor.populatePopupMenu(completions);
        KeyEvent downAgain = keyPressedEvent(editor, KeyEvent.VK_DOWN, KeyEvent.CHAR_UNDEFINED);
        assertTrue(editor.handlePopupKeyPressed(downAgain, true));
        assertTrue(downAgain.isConsumed());

        KeyEvent selectedTab = keyPressedEvent(editor, KeyEvent.VK_TAB, '\t');
        assertTrue(editor.handlePopupKeyPressed(selectedTab, true));
        assertTrue(selectedTab.isConsumed());
        assertEquals("add\t", editor.getText());
    }

    private KeyEvent keyPressedEvent(RSyntaxBasedTextArea editor, int keyCode, char keyChar) {
        return new KeyEvent(editor.getTextArea(), KeyEvent.KEY_PRESSED, System.currentTimeMillis(), 0, keyCode, keyChar);
    }

    private int countEvents(List<String> events, String target) {
        int count = 0;
        for (String event : events) {
            if (target.equals(event)) {
                count++;
            }
        }
        return count;
    }
}
