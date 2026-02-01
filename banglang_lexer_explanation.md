# Understanding the BANGLANG Lexical Analyzer (Lexer)

This document explains the `banglang.l` file, which is the "Flex part" of your BANGLANG compiler. We'll break down what a lexical analyzer is, what Flex does, and then go through the `banglang.l` file line by line, explaining what each part does and why it's there.

---

## 1. What is a Lexical Analyzer (Lexer/Tokenizer)?

Imagine you're reading a book. Before you can understand the story, you first need to recognize the individual **words**, punctuation marks, and numbers. You don't try to understand the entire sentence at once; you identify its components.

A **Lexical Analyzer**, often called a **lexer** or **tokenizer**, does exactly this for programming code. It's the very first step in a compiler. Its job is to:

1.  Read the raw text of your program (e.g., your `test.bgl` file).
2.  Break that raw text down into a stream of meaningful "chunks" called **tokens**.
3.  Each token represents a basic unit of the language, like a keyword (`dhori`), an operator (`=`), a number (`5`), or a variable name (`x`).

**Why is it important?**
Because it simplifies the job for the next stage of the compiler, called the **parser**. The parser doesn't have to deal with individual characters anymore; it works with these clean, recognized tokens, making it much easier to understand the structure and grammar of your program.

---

## 2. What is Flex?

**Flex** (Fast Lexical Analyzer Generator) is a powerful tool that helps you create lexical analyzers.

You don't write the lexer code directly in C (which would be very tedious and error-prone). Instead, you write a set of **rules** in a special file (usually with a `.l` extension). These rules describe the patterns that correspond to the tokens in your language.

**How Flex works:**

1.  You provide Flex with a `.l` file (like `banglang.l`).
2.  Flex reads these rules and automatically **generates a C source code file** (named `lex.yy.c`). This C file *is* your lexical analyzer.
3.  You then **compile this `lex.yy.c` file** using a standard C compiler (like `gcc`) to create an executable program (like `banglang_lexer`).
4.  When you run this executable and feed it your BANGLANG code, it will read the code and output the stream of tokens according to the rules you defined.

It's like telling a machine: "If you see *this* pattern of letters, that's a 'keyword'. If you see *that* pattern, that's a 'number'." Flex then builds the machine that can actually do this work.

---

## 3. Understanding `banglang.l` - Section by Section

The `banglang.l` file is divided into three main sections, separated by `%%` (double percent signs).

```flex
%{ 
    // C code section
%}

// Flex definitions section (options and regular expression macros)

%%
    // Rules section (patterns and actions)
%%

    // User code section (main function, helper functions)
```

### 3.1. The C Code Section (`%{ ... %}`)

```c
%{ 
#include <stdio.h>

// Define token types for Flex and Bison (if we were using Bison, these would be in a header)
// For now, we'll just print them.
typedef enum { 
    TOKEN_KEYWORD_SHONKHA,
    TOKEN_KEYWORD_DOSOMIK,
    // ... many more TOKEN_KEYWORD_...
    TOKEN_OPERATOR_ASSIGN,
    // ... many more TOKEN_OPERATOR_...
    TOKEN_LPAREN,
    TOKEN_RPAREN,
    // ... many more TOKEN_...
    TOKEN_INTEGER,
    // ... and so on for all token types
    TOKEN_UNKNOWN
} TokenType;

%}
```

*   **`%{` and `%}`:** These special markers tell Flex: "Everything between these curly braces is plain C code. Just copy it directly into the `lex.yy.c` file exactly as it is."
*   **`#include <stdio.h>`:** This line includes the standard input/output library from C. We need this for functions like `printf` (to print the tokens we find), `fopen` (to open input files), and `perror` (to print error messages).
*   **`typedef enum { ... } TokenType;`:** This defines an `enum` (short for enumeration) named `TokenType`. An `enum` is a way to assign names to integer values. Think of it as a list of all the different *types* of tokens our BANGLANG language can have.
    *   `TOKEN_KEYWORD_SHONKHA`, `TOKEN_OPERATOR_ASSIGN`, `TOKEN_INTEGER`, etc., are all distinct names for different kinds of tokens.
    *   Even though we're just printing the token names for this basic lexer, in a full compiler, these `TokenType` values would be passed to the parser to tell it what kind of token was found.

### 3.2. Flex Options Section

```flex
%option noyywrap
%option yylineno
```

*   **`%option noyywrap`:** By default, Flex tries to call a function called `yywrap()` when it reaches the end of an input file. `yywrap()` is supposed to return 1 if there's no more input, or 0 if there's another file to process. For our simple lexer, we just want it to stop at the end of the file. `noyywrap` tells Flex: "Don't bother with `yywrap()`; just assume there's no more input when you reach the end of the file." This simplifies things.
*   **`%option yylineno`:** This is a very useful option! It tells Flex to automatically keep track of the current line number in the input file. The current line number will be stored in a global variable called `yylineno`. This is crucial for giving helpful error messages (e.g., "Error on line 32: Unrecognized character").

### 3.3. The Rules Section (`%% ... %%`)

This is the core of your lexer. Each line here has two parts: a **pattern** (a regular expression) and an **action** (what to do when that pattern is matched).

```flex
%%

    /* Keywords */
"shonkha"           { printf("TOKEN_KEYWORD_SHONKHA: %s\n", yytext); }
"dosomik"           { printf("TOKEN_KEYWORD_DOSOMIK: %s\n", yytext); }
// ... (many more keywords)

    /* Boolean Literals */
"true"              { printf("TOKEN_BOOLEAN_TRUE: %s\n", yytext); }
"false"             { printf("TOKEN_BOOLEAN_FALSE: %s\n", yytext); }

    /* Operators */
"=="                { printf("TOKEN_OPERATOR_EQ: %s\n", yytext); }
"="                 { printf("TOKEN_OPERATOR_ASSIGN: %s\n", yytext); }
// ... (many more operators)

    /* Delimiters */
"("                 { printf("TOKEN_LPAREN: %s\n", yytext); }
")"                 { printf("TOKEN_RPAREN: %s\n", yytext); }
// ... (many more delimiters including [ and ])

    /* Literals */
[0-9]+              { printf("TOKEN_INTEGER: %s\n", yytext); }
[0-9]+\.[0-9]+      { printf("TOKEN_FLOAT: %s\n", yytext); }
"[^"\]*"          { printf("TOKEN_STRING: %s\n", yytext); }
'[^\']'           { printf("TOKEN_CHAR: %s\n", yytext); }

    /* Identifiers */
[a-zA-Z_][a-zA-Z0-9_]* { printf("TOKEN_IDENTIFIER: %s\n", yytext); }

    /* Comments */
#.*                { printf("TOKEN_COMMENT: %s\n", yytext); }

    /* Whitespace */
[ \t\n]+            { /* Ignore whitespace */ }

    /* Catch-all for unrecognized characters */
.                   { printf("TOKEN_UNKNOWN: %s (line %d)\n", yytext, yylineno); return TOKEN_UNKNOWN; }

%%
```

Let's break down these rules:

*   **`yytext`**: This is a special variable provided by Flex. When a pattern is matched, `yytext` contains the actual text that matched the pattern. For example, if the input is `dhori` and the rule ` "dhori" ` matches, `yytext` will be `"dhori"`.
*   **`printf("TOKEN_TYPE: %s\n", yytext);`**: This is the action for most tokens. It simply prints the name of the token type (e.g., `TOKEN_KEYWORD_SHONKHA`) followed by the text that matched it (`yytext`). This helps us see what tokens the lexer is finding.

**Order of Rules (Very Important!)**

Flex follows two main principles when matching patterns:

1.  **Longest Match:** It always tries to match the *longest possible string* that fits any rule.
2.  **First Rule Wins:** If two rules match the *same length* of string, the rule that appears *first* in `banglang.l` wins.

This is why the order of rules is crucial.

*   **Keywords (`"shonkha"`, etc.):**
    *   These are exact string matches.
    *   **Why they come first:** If `dhori` was defined after the `IDENTIFIER` rule, Flex would see `dhori` and, because it starts with a letter, would mistakenly classify it as an `IDENTIFIER` instead of a `KEYWORD`. By putting keywords first, they get matched as keywords because their patterns are more specific.
*   **Boolean Literals (`"true"`, `"false"`):** Similar to keywords, these are exact string matches for boolean values.
*   **Operators (`"=="`, `"="`, `"+"`, etc.):**
    *   Notice `==` comes before `=`. This is because of the "Longest Match" rule. If `=` came first, Flex would see `==` and match the first `=` as `TOKEN_OPERATOR_ASSIGN`, leaving the second `=` for later, which is incorrect. By putting `==` first, it matches the longest possible operator.
*   **Delimiters (`"("`, `")"`, `":"`, `"___"`, `","`, `"["`, `"]"`):** These are single characters or short sequences that structure the code.
    *   `"___"` is a special case for BANGLANG's block end marker.
*   **Literals:**
    *   **`[0-9]+` (Integer):** This regular expression means "match one or more digits (0 through 9)". Examples: `5`, `10`, `123`.
    *   **`[0-9]+\.[0-9]+` (Float):** This means "match one or more digits, followed by a literal dot (`.`), followed by one or more digits". Examples: `3.14`, `1.0`, `0.5`.
    *   **`"[^"\]*"` (String):** This is a bit more complex:
        *   `"`: Matches a literal double quote.
        *   `[^"\]*`: Matches *any character except a double quote* (`^` inside `[]` means "not") *zero or more times* (`*`). Note: `"` is escaped as `\"` within the string literal itself.
        *   `"`: Matches the closing literal double quote.
        *   This captures anything inside double quotes, like `"Hello World"`.
    *   **`'[^\']'` (Char):** Similar to strings, but for single characters enclosed in single quotes.
        *   `'`: Matches a literal single quote.
        *   `[^\']`: Matches *any character except a single quote*. Note: `\'` is escaped as `\\''` within the string literal itself.
        *   `'`: Matches the closing literal single quote.
        *   This captures characters like `'A'`.
*   **Identifiers (`[a-zA-Z_][a-zA-Z0-9_]*`):**
    *   This pattern is for variable names, function names, etc.
    *   `[a-zA-Z_]`: Means "must start with a letter (uppercase or lowercase) OR an underscore."
    *   `[a-zA-Z0-9_]*`: Means "can be followed by zero or more letters, digits (0-9), OR underscores."
    *   **Why this is after keywords/boolean literals:** This ensures that words like `dhori` or `true` are recognized as keywords/booleans first, not as general identifiers.
*   **Comments (`#.*`):**
    *   `#`: Matches a literal hash symbol.
    *   `.*`: Matches *any character* (`.`) *zero or more times* (`*`) until the end of the line.
    *   **Why no `return` in the action `{ printf("TOKEN_COMMENT: %s\n", yytext); }`:** For testing, we print comments to see them. In a real compiler, comments are usually *ignored* (not passed to the parser). By not `return`ing, `yylex()` continues to scan for the next token after it prints the comment.
*   **Whitespace (`[ \t\n]+`):**
    *   `[ \t\n]+`: Matches one or more spaces, tabs, or newline characters.
    *   **Why the action `{ /* Ignore whitespace */ }` is empty:** We don't want to print whitespace, and we definitely don't want to pass it as a token to the parser. An empty action makes Flex simply consume the whitespace and move on, effectively ignoring it.
*   **Catch-all for Unrecognized Characters (`.`):**
    *   `.`: This is the ultimate fallback rule. It matches *any single character* that hasn't been matched by any other rule.
    *   **Why it's at the very end:** Because of the "First Rule Wins" principle, if this rule were earlier, it would match everything! By putting it last, it only matches characters that are truly unexpected or invalid in our language.
    *   **`printf("TOKEN_UNKNOWN: %s (line %d)\n", yytext, yylineno); return TOKEN_UNKNOWN;`**: This action prints an error message, including the line number (`yylineno`), and then `return TOKEN_UNKNOWN;`. The `return` here makes the `yylex()` loop stop, signaling that an unrecoverable error occurred.

### 3.4. The User Code Section (After the second `%%`)

```c
%%

// User code section
int main(int argc, char **argv) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            perror(argv[1]);
            return 1;
        }
    } else {
        yyin = stdin;
    }

    while (yylex() != 0); // Loop to process all tokens
    return 0;
}
```

*   **`int main(int argc, char **argv)`:** This is the standard entry point for any C program. When you run your `banglang_lexer` executable, this `main` function is called first.
*   **`if (argc > 1) { ... } else { ... }`:** This block checks if you provided a filename as a command-line argument.
    *   If you run `./banglang_lexer mycode.bgl`, `argc` (argument count) will be 2 (the program name + the filename). `argv[1]` will be `"mycode.bgl"`. In this case, `fopen` tries to open `mycode.bgl` for reading, and `yyin` (a special Flex file pointer for input) is set to that file.
    *   If you just run `./banglang_lexer`, `argc` will be 1. `yyin` is then set to `stdin` (standard input), meaning the lexer will read input directly from your keyboard until you press Ctrl+D (EOF).
*   **`while (yylex() != 0);`**: This is the magic loop!
    *   `yylex()`: This is the main function generated by Flex. Each time it's called, `yylex()` reads from `yyin`, finds the *next* token according to your rules, performs its associated action (e.g., printing the token), and then implicitly allows the loop to continue.
    *   The loop continues as long as `yylex()` doesn't return `0`. `yylex()` returns `0` when it reaches the end of the input (EOF), because we used `%option noyywrap`.
    *   So, this loop ensures that the lexer keeps scanning and processing *all* tokens in your input file until there's nothing left to read.
*   **`return 0;`:** Indicates that the program finished successfully.

---

## 4. How to Use Your BANGLANG Lexer

Here are the steps to turn your `banglang.l` file into a working lexer:

1.  **Save the file:** Make sure your `banglang.l` file is saved in your project directory.
2.  **Generate the C code:** Open your terminal or command prompt in the directory where `banglang.l` is saved and run:
    ```bash
    flex banglang.l
    ```
    This command uses the Flex tool to read your rules and generate `lex.yy.c`. If there are any errors in your `banglang.l` file, Flex will tell you here.
3.  **Compile the C code:** Now you have `lex.yy.c`. Compile it into an executable program using a C compiler (like `gcc`):
    ```bash
    gcc lex.yy.c -o banglang_lexer
    ```
    This creates an executable file named `banglang_lexer`.
4.  **Create a test file:** Make a new file, for example, `my_test_code.bgl`, and put some BANGLANG code in it (like the example code from your proposal).
5.  **Run your lexer!**
    ```bash
    ./banglang_lexer my_test_code.bgl
    ```
    You will see the lexer outputting a list of all the tokens it found in your `my_test_code.bgl` file, along with their values!

---

## 5. How to Edit/Troubleshoot Your Lexer

You might need to adjust your `banglang.l` file as your BANGLANG language evolves.

*   **Adding New Keywords/Operators/Symbols:**
    *   Identify the new keyword/operator/symbol.
    *   Add a new `TokenType` entry in the `enum` section (e.g., `TOKEN_NEW_KEYWORD`).
    *   Add a new rule in the `%% ... %%` section, ensuring it's in the correct order (e.g., keywords before identifiers).
    *   Remember to `flex` and `gcc` again after any changes to `banglang.l`!

*   **Modifying Existing Patterns:**
    *   If a token's definition changes (e.g., how numbers are written), just update the regular expression for that token in the rules section.

*   **Troubleshooting Common Issues:**
    *   **"Longest Match" and "First Rule Wins"**: If your lexer isn't recognizing something correctly, check if a broader rule (like `IDENTIFIER`) is accidentally matching something that should be a more specific token (like a `KEYWORD`). Adjust the order of your rules.
    *   **`TOKEN_UNKNOWN` appearing too often**: This means your lexer is encountering characters or sequences it doesn't have rules for.
        *   Did you forget a character (like `.` or `,`)?
        *   Is there a typo in your input code?
        *   Is there a missing rule for a new language construct?
    *   **Flex errors during `flex banglang.l`**: Pay close attention to the line number and error message Flex provides. It's often an unclosed brace, a syntax error in a regular expression, or a misplaced section boundary (`%%`).

By understanding these basics, you'll be able to confidently modify and extend your BANGLANG lexer as your language project grows!
