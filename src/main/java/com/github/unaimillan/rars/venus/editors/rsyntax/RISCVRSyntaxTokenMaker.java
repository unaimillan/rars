package com.github.unaimillan.rars.venus.editors.rsyntax;

import com.github.unaimillan.rars.Globals;
import com.github.unaimillan.rars.assembler.Directives;
import com.github.unaimillan.rars.riscv.Instruction;
import com.github.unaimillan.rars.riscv.hardware.FloatingPointRegisterFile;
import com.github.unaimillan.rars.riscv.hardware.Register;
import com.github.unaimillan.rars.riscv.hardware.RegisterFile;
import org.fife.ui.rsyntaxtextarea.AbstractTokenMaker;
import org.fife.ui.rsyntaxtextarea.Token;
import org.fife.ui.rsyntaxtextarea.TokenMap;
import org.fife.ui.rsyntaxtextarea.TokenTypes;

import javax.swing.text.Segment;

/**
 * RSyntaxTextArea lexer for RISC-V assembly source code.
 */
public class RISCVRSyntaxTokenMaker extends AbstractTokenMaker {

    public RISCVRSyntaxTokenMaker() {
        if (Globals.instructionSet == null) {
            Globals.initialize();
        }
        wordsToHighlight = getWordsToHighlight();
    }

    @Override
    public TokenMap getWordsToHighlight() {
        TokenMap tokenMap = new TokenMap(false);
        if (Globals.instructionSet != null) {
            for (Instruction inst : Globals.instructionSet.getInstructionList()) {
                tokenMap.put(inst.getName(), TokenTypes.RESERVED_WORD);
            }
        }
        for (Directives directive : Directives.getDirectiveList()) {
            tokenMap.put(directive.getName(), TokenTypes.RESERVED_WORD_2);
        }
        for (Register r : RegisterFile.getRegisters()) {
            tokenMap.put(r.getName(), TokenTypes.VARIABLE);
            tokenMap.put("x" + r.getNumber(), TokenTypes.VARIABLE);
        }
        tokenMap.put("fp", TokenTypes.VARIABLE);
        for (Register r : FloatingPointRegisterFile.getRegisters()) {
            tokenMap.put(r.getName(), TokenTypes.VARIABLE);
            tokenMap.put("f" + r.getNumber(), TokenTypes.VARIABLE);
        }
        return tokenMap;
    }

    @Override
    public String[] getLineCommentStartAndEnd(int languageIndex) {
        return new String[]{"#", null};
    }

    @Override
    public Token getTokenList(Segment text, int initialTokenType, int startOffset) {
        resetTokenList();

        char[] array = text.array;
        int offset = text.offset;
        int count = text.count;
        int end = offset + count;
        int newStartOffset = startOffset - offset;

        int currentTokenStart = offset;
        int currentTokenType = TokenTypes.NULL;
        boolean escaped = false;

        for (int i = offset; i < end; i++) {
            char c = array[i];

            if (currentTokenType == TokenTypes.LITERAL_STRING_DOUBLE_QUOTE) {
                if (escaped) {
                    escaped = false;
                } else if (c == '\\') {
                    escaped = true;
                } else if (c == '"') {
                    addToken(text, currentTokenStart, i, TokenTypes.LITERAL_STRING_DOUBLE_QUOTE, newStartOffset + currentTokenStart);
                    currentTokenType = TokenTypes.NULL;
                    currentTokenStart = i + 1;
                }
                continue;
            }

            if (currentTokenType == TokenTypes.LITERAL_CHAR) {
                if (escaped) {
                    escaped = false;
                } else if (c == '\\') {
                    escaped = true;
                } else if (c == '\'') {
                    addToken(text, currentTokenStart, i, TokenTypes.LITERAL_CHAR, newStartOffset + currentTokenStart);
                    currentTokenType = TokenTypes.NULL;
                    currentTokenStart = i + 1;
                }
                continue;
            }

            if (currentTokenType == TokenTypes.WHITESPACE) {
                if (c == ' ' || c == '\t') {
                    continue;
                }
                addToken(text, currentTokenStart, i - 1, TokenTypes.WHITESPACE, newStartOffset + currentTokenStart);
                currentTokenStart = i;
                currentTokenType = TokenTypes.NULL;
            } else if (currentTokenType == TokenTypes.IDENTIFIER) {
                if (isWordChar(c)) {
                    continue;
                }
                if (c == ':') {
                    String candidate = new String(array, currentTokenStart, i - currentTokenStart).trim();
                    if (com.github.unaimillan.rars.assembler.TokenTypes.isValidIdentifier(candidate)) {
                        addToken(text, currentTokenStart, i, TokenTypes.FUNCTION, newStartOffset + currentTokenStart);
                        currentTokenStart = i + 1;
                        currentTokenType = TokenTypes.NULL;
                        continue;
                    }
                }
                emitWordToken(text, currentTokenStart, i - 1, newStartOffset);
                currentTokenStart = i;
                currentTokenType = TokenTypes.NULL;
            }

            // currentTokenType == TokenTypes.NULL here
            if (c == ' ' || c == '\t') {
                currentTokenStart = i;
                currentTokenType = TokenTypes.WHITESPACE;
            } else if (c == '#') {
                addToken(text, i, end - 1, TokenTypes.COMMENT_EOL, newStartOffset + i);
                currentTokenStart = end;
                currentTokenType = TokenTypes.NULL;
                break;
            } else if (c == '"') {
                currentTokenStart = i;
                currentTokenType = TokenTypes.LITERAL_STRING_DOUBLE_QUOTE;
                escaped = false;
            } else if (c == '\'') {
                currentTokenStart = i;
                currentTokenType = TokenTypes.LITERAL_CHAR;
                escaped = false;
            } else if (isWordChar(c)) {
                currentTokenStart = i;
                currentTokenType = TokenTypes.IDENTIFIER;
            } else {
                int tokenType = isOperatorChar(c) ? TokenTypes.OPERATOR : TokenTypes.SEPARATOR;
                addToken(text, i, i, tokenType, newStartOffset + i);
                currentTokenStart = i + 1;
            }
        }

        if (currentTokenStart < end) {
            if (currentTokenType == TokenTypes.WHITESPACE) {
                addToken(text, currentTokenStart, end - 1, TokenTypes.WHITESPACE, newStartOffset + currentTokenStart);
            } else if (currentTokenType == TokenTypes.IDENTIFIER) {
                emitWordToken(text, currentTokenStart, end - 1, newStartOffset);
            } else if (currentTokenType == TokenTypes.LITERAL_STRING_DOUBLE_QUOTE) {
                addToken(text, currentTokenStart, end - 1, TokenTypes.ERROR_STRING_DOUBLE, newStartOffset + currentTokenStart);
            } else if (currentTokenType == TokenTypes.LITERAL_CHAR) {
                addToken(text, currentTokenStart, end - 1, TokenTypes.ERROR_CHAR, newStartOffset + currentTokenStart);
            }
        }

        addNullToken();
        return firstToken;
    }

    private void emitWordToken(Segment text, int start, int end, int newStartOffset) {
        char[] array = text.array;
        int tokenType;
        if (array[start] == '%') {
            tokenType = TokenTypes.PREPROCESSOR;
        } else {
            int mapped = wordsToHighlight.get(array, start, end);
            if (mapped > TokenTypes.NULL) {
                tokenType = mapped;
            } else if (isNumericLiteral(array, start, end)) {
                tokenType = isHexLiteral(array, start, end)
                        ? TokenTypes.LITERAL_NUMBER_HEXADECIMAL
                        : TokenTypes.LITERAL_NUMBER_DECIMAL_INT;
            } else {
                tokenType = TokenTypes.IDENTIFIER;
            }
        }
        addToken(text, start, end, tokenType, newStartOffset + start);
    }

    private static boolean isWordChar(char c) {
        return Character.isLetterOrDigit(c) || c == '_' || c == '.' || c == '$' || c == '%';
    }

    private static boolean isOperatorChar(char c) {
        return c == '+' || c == '-' || c == '*' || c == '/' || c == '|' || c == '&'
                || c == '^' || c == '~' || c == '<' || c == '>' || c == '=';
    }

    private static boolean isHexLiteral(char[] array, int start, int end) {
        int len = end - start + 1;
        return len > 2 && array[start] == '0' && (array[start + 1] == 'x' || array[start + 1] == 'X');
    }

    private static boolean isNumericLiteral(char[] array, int start, int end) {
        int len = end - start + 1;
        if (len <= 0) {
            return false;
        }
        if (isHexLiteral(array, start, end)) {
            for (int i = start + 2; i <= end; i++) {
                char ch = array[i];
                if (!((ch >= '0' && ch <= '9') || (ch >= 'a' && ch <= 'f') || (ch >= 'A' && ch <= 'F'))) {
                    return false;
                }
            }
            return true;
        }
        if (len > 2 && array[start] == '0' && (array[start + 1] == 'b' || array[start + 1] == 'B')) {
            for (int i = start + 2; i <= end; i++) {
                if (array[i] != '0' && array[i] != '1') {
                    return false;
                }
            }
            return true;
        }
        for (int i = start; i <= end; i++) {
            if (array[i] < '0' || array[i] > '9') {
                return false;
            }
        }
        return true;
    }
}
