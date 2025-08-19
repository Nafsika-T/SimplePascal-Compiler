# SimplePascal Compiler (Lexer & Parser)

This project implements a basic compiler for the **SimplePascal** language, using **Flex** (Lex) and **Yacc** (or Bison). It performs **lexical** and **syntactic analysis** on Pascal-like code and reports errors if any part of the input violates the language's rules.

---

## 🔧 Components

- **Lexer (`lexer`)**: Recognizes lexical tokens and inserts them into a symbol table. Unknown tokens produce meaningful error messages.
- **Parser (`parser.y`)**: Validates the syntax based on predefined grammar rules using the tokens provided by the lexer. Operator precedence is handled using `%left` and `%right`.

---

## 📁 Project Files

| File | Description |
|------|-------------|
| `lexer` | Flex source file or build script (depending on your setup) |
| `parser.y` | Yacc/Bison grammar rules for SimplePascal |
| `tokens.h` | Token definitions shared between lexer and parser |
| `zyywrap.c` | Provides the `yywrap()` function required by Flex |
| `SimplePascaltest1.p` | Full test program with nested structures and complex expressions |
| `test1`, `test2` | Test files used to check error handling and syntax validation |

---

## ⚙️ Build & Run Instructions

Make sure you have `flex`, `bison` (or `yacc`), and `gcc` installed.

```bash
# Step 1: Generate lexer
flex lexer

# Step 2: Generate parser
yacc -d parser.y   # or bison -d parser.y

# Step 3: Compile everything
gcc lex.yy.c y.tab.c zyywrap.c -o compiler

# Step 4: Run the compiler with a test file
./compiler < test1
