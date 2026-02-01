%{
#include <stdio.h>

// Define token types for Flex and Bison (if we were using Bison, these would be in a header)
// For now, we'll just print them.
typedef enum {
    TOKEN_KEYWORD_SHONKHA,
    TOKEN_KEYWORD_DOSOMIK,
    TOKEN_KEYWORD_DOSHOMIK,
    TOKEN_KEYWORD_LEKHA,
    TOKEN_KEYWORD_JACHAI,
    TOKEN_KEYWORD_DHORI,
    TOKEN_KEYWORD_OKKHOR,
    TOKEN_KEYWORD_SHUNNO,
    TOKEN_KEYWORD_BANAO,
    TOKEN_KEYWORD_DHRUBO,
    TOKEN_KEYWORD_EBONG,
    TOKEN_KEYWORD_OTHOBA,
    TOKEN_KEYWORD_JODI,
    TOKEN_KEYWORD_NAHOLE,
    TOKEN_KEYWORD_JOTOKKHON,
    TOKEN_KEYWORD_GHORO,
    TOKEN_KEYWORD_THEKE,
    TOKEN_KEYWORD_DHAP,
    TOKEN_KEYWORD_CHOLTE_THAKO,
    TOKEN_KEYWORD_SESH,
    TOKEN_KEYWORD_KAJ,
    TOKEN_KEYWORD_FEROT,
    TOKEN_KEYWORD_DEKHAO,
    TOKEN_KEYWORD_NEO,
    TOKEN_KEYWORD_THALA,
    TOKEN_KEYWORD_AKAR,
    TOKEN_KEYWORD_ULTAO,
    TOKEN_KEYWORD_CONSOLE_LOG,

    TOKEN_OPERATOR_ASSIGN,
    TOKEN_OPERATOR_EQ,
    TOKEN_OPERATOR_PLUS,
    TOKEN_OPERATOR_MINUS,
    TOKEN_OPERATOR_MUL,
    TOKEN_OPERATOR_DIV,
    TOKEN_OPERATOR_GT,
    TOKEN_OPERATOR_LT,

    TOKEN_LPAREN,
    TOKEN_RPAREN,
    TOKEN_COLON,
    TOKEN_BLOCK_END,
    TOKEN_COMMA,
    TOKEN_LBRACKET,
    TOKEN_RBRACKET,

    TOKEN_INTEGER,
    TOKEN_FLOAT,
    TOKEN_STRING,
    TOKEN_CHAR,
    TOKEN_BOOLEAN_TRUE,
    TOKEN_BOOLEAN_FALSE,
    TOKEN_IDENTIFIER,
    TOKEN_COMMENT,
    TOKEN_WHITESPACE,
    TOKEN_UNKNOWN
} TokenType;

%}

%option noyywrap
%option yylineno

%%

    /* Keywords */
"shonkha"           { printf("TOKEN_KEYWORD_SHONKHA: %s\n", yytext); }
"dosomik"           { printf("TOKEN_KEYWORD_DOSOMIK: %s\n", yytext); }
"Doshomic"          { printf("TOKEN_KEYWORD_DOSHOMIK: %s\n", yytext); }
"lekha"             { printf("TOKEN_KEYWORD_LEKHA: %s\n", yytext); }
"jachai"            { printf("TOKEN_KEYWORD_JACHAI: %s\n", yytext); }
"dhori"             { printf("TOKEN_KEYWORD_DHORI: %s\n", yytext); }
"okkhor"            { printf("TOKEN_KEYWORD_OKKHOR: %s\n", yytext); }
"shunno"            { printf("TOKEN_KEYWORD_SHUNNO: %s\n", yytext); }
"banao"             { printf("TOKEN_KEYWORD_BANAO: %s\n", yytext); }
"dhrubo"            { printf("TOKEN_KEYWORD_DHRUBO: %s\n", yytext); }
"ebong"             { printf("TOKEN_KEYWORD_EBONG: %s\n", yytext); }
"othoba"            { printf("TOKEN_KEYWORD_OTHOBA: %s\n", yytext); }
"jodi"              { printf("TOKEN_KEYWORD_JODI: %s\n", yytext); }
"nahole"            { printf("TOKEN_KEYWORD_NAHOLE: %s\n", yytext); }
"jotokkhon"         { printf("TOKEN_KEYWORD_JOTOKKHON: %s\n", yytext); }
"ghoro"             { printf("TOKEN_KEYWORD_GHORO: %s\n", yytext); }
"theke"             { printf("TOKEN_KEYWORD_THEKE: %s\n", yytext); }
"dhap"              { printf("TOKEN_KEYWORD_DHAP: %s\n", yytext); }
"cholte_thako"      { printf("TOKEN_KEYWORD_CHOLTE_THAKO: %s\n", yytext); }
"sesh"              { printf("TOKEN_KEYWORD_SESH: %s\n", yytext); }
"kaj"               { printf("TOKEN_KEYWORD_KAJ: %s\n", yytext); }
"ferot"             { printf("TOKEN_KEYWORD_FEROT: %s\n", yytext); }
"dekhao"            { printf("TOKEN_KEYWORD_DEKHAO: %s\n", yytext); }
"neo"               { printf("TOKEN_KEYWORD_NEO: %s\n", yytext); }
"thala"             { printf("TOKEN_KEYWORD_THALA: %s\n", yytext); }
"akar"              { printf("TOKEN_KEYWORD_AKAR: %s\n", yytext); }
"Ultao"             { printf("TOKEN_KEYWORD_ULTAO: %s\n", yytext); }
"Console_log"       { printf("TOKEN_KEYWORD_CONSOLE_LOG: %s\n", yytext); }

    /* Boolean Literals */
"true"              { printf("TOKEN_BOOLEAN_TRUE: %s\n", yytext); }
"false"             { printf("TOKEN_BOOLEAN_FALSE: %s\n", yytext); }

    /* Operators */
"=="                { printf("TOKEN_OPERATOR_EQ: %s\n", yytext); }
"="                 { printf("TOKEN_OPERATOR_ASSIGN: %s\n", yytext); }
"+"                 { printf("TOKEN_OPERATOR_PLUS: %s\n", yytext); }
"-"                 { printf("TOKEN_OPERATOR_MINUS: %s\n", yytext); }
"*"                 { printf("TOKEN_OPERATOR_MUL: %s\n", yytext); }
"/"                 { printf("TOKEN_OPERATOR_DIV: %s\n", yytext); }
">"                 { printf("TOKEN_OPERATOR_GT: %s\n", yytext); }
"<"                 { printf("TOKEN_OPERATOR_LT: %s\n", yytext); }

    /* Delimiters */
"("                 { printf("TOKEN_LPAREN: %s\n", yytext); }
")"                 { printf("TOKEN_RPAREN: %s\n", yytext); }
":"                 { printf("TOKEN_COLON: %s\n", yytext); }
"___"               { printf("TOKEN_BLOCK_END: %s\n", yytext); }
","                 { printf("TOKEN_COMMA: %s\n", yytext); }
"["                 { printf("TOKEN_LBRACKET: %s\n", yytext); }
"]"                 { printf("TOKEN_RBRACKET: %s\n", yytext); }

    /* Literals */
[0-9]+              { printf("TOKEN_INTEGER: %s\n", yytext); }
[0-9]+\.[0-9]+      { printf("TOKEN_FLOAT: %s\n", yytext); }
\"[^\"]*\"          { printf("TOKEN_STRING: %s\n", yytext); }
\'[^\']\'           { printf("TOKEN_CHAR: %s\n", yytext); }

    /* Identifiers */
[a-zA-Z_][a-zA-Z0-9_]* { printf("TOKEN_IDENTIFIER: %s\n", yytext); }

    /* Comments */
#.*                { printf("TOKEN_COMMENT: %s\n", yytext); }

    /* Whitespace */
[ \t\n]+            { /* Ignore whitespace */ }

    /* Catch-all for unrecognized characters */
.                   { printf("TOKEN_UNKNOWN: %s (line %d)\n", yytext, yylineno); return TOKEN_UNKNOWN; }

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
