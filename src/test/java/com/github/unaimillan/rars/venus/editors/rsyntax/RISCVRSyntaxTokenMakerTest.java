package com.github.unaimillan.rars.venus.editors.rsyntax;

import com.github.unaimillan.rars.Globals;
import org.fife.ui.rsyntaxtextarea.Token;
import org.fife.ui.rsyntaxtextarea.TokenTypes;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

import javax.swing.text.Segment;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class RISCVRSyntaxTokenMakerTest {

    @BeforeAll
    static void initGlobals() {
        Globals.initialize();
    }

    private List<Token> tokenize(String line) {
        RISCVRSyntaxTokenMaker maker = new RISCVRSyntaxTokenMaker();
        char[] chars = line.toCharArray();
        Segment seg = new Segment(chars, 0, chars.length);
        Token tok = maker.getTokenList(seg, TokenTypes.NULL, 0);
        List<Token> tokens = new ArrayList<>();
        while (tok != null && tok.getType() != TokenTypes.NULL) {
            tokens.add(tok);
            tok = tok.getNextToken();
        }
        return tokens;
    }

    @Test
    void tokenizesDirectivesLabelsInstructionsRegistersAndComments() {
        List<Token> dirTokens = tokenize(".text");
        assertEquals(1, dirTokens.size());
        assertEquals(TokenTypes.RESERVED_WORD_2, dirTokens.get(0).getType());

        List<Token> lineTokens = tokenize("main: addi x1, sp, 0x10 # comment");
        assertTrue(hasToken(lineTokens, "main:", TokenTypes.FUNCTION));
        assertTrue(hasToken(lineTokens, "addi", TokenTypes.RESERVED_WORD));
        assertTrue(hasToken(lineTokens, "x1", TokenTypes.VARIABLE));
        assertTrue(hasToken(lineTokens, "sp", TokenTypes.VARIABLE));
        assertTrue(hasToken(lineTokens, "0x10", TokenTypes.LITERAL_NUMBER_HEXADECIMAL));
        assertTrue(hasToken(lineTokens, "# comment", TokenTypes.COMMENT_EOL));
    }

    @Test
    void tokenizesStringsCharsMacroArgsAndUnclosedErrors() {
        assertTrue(hasToken(tokenize(".asciz \"hello\\\"world\""), "\"hello\\\"world\"", TokenTypes.LITERAL_STRING_DOUBLE_QUOTE));
        assertTrue(hasToken(tokenize("li t0, '\\n'"), "'\\n'", TokenTypes.LITERAL_CHAR));
        assertTrue(hasToken(tokenize("mv %dst, %src"), "%dst", TokenTypes.PREPROCESSOR));
        assertTrue(hasToken(tokenize(".asciz \"unclosed"), "\"unclosed", TokenTypes.ERROR_STRING_DOUBLE));
        assertTrue(hasToken(tokenize("li t0, 'x"), "'x", TokenTypes.ERROR_CHAR));
    }

    private boolean hasToken(List<Token> tokens, String lexeme, int expectedType) {
        for (Token t : tokens) {
            if (lexeme.equals(t.getLexeme()) && t.getType() == expectedType) {
                return true;
            }
        }
        return false;
    }
}
