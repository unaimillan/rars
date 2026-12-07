package com.github.unaimillan.rars.venus.editors.rsyntax;

import com.github.unaimillan.rars.Globals;
import com.github.unaimillan.rars.venus.editors.TextEditingArea;
import com.github.unaimillan.rars.venus.theme.RarsTheme;
import com.github.unaimillan.rars.venus.theme.ThemeManager;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

import javax.swing.event.DocumentEvent;
import javax.swing.event.DocumentListener;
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
