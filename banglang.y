%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

extern int yylex();
extern int yylineno;
extern char* yytext;
void yyerror(const char *s);

typedef enum {
    OUTPUT_TAC,
    OUTPUT_AST,
    OUTPUT_RUN
} OutputMode;

OutputMode output_mode = OUTPUT_TAC;
FILE* out_stream = NULL;

void print_ast_header() {
    if (out_stream && output_mode == OUTPUT_AST) {
        fprintf(out_stream, "AST (minimal parser-level view)\n");
        fprintf(out_stream, "Program\n");
    }
}

void ast_print_line(int depth, const char* text) {
    int i;
    if (!out_stream || output_mode != OUTPUT_AST) {
        return;
    }
    for (i = 0; i < depth; i++) {
        fprintf(out_stream, "  ");
    }
    fprintf(out_stream, "%s\n", text);
}

#define OUT_PRINTF(...) do { if (output_mode == OUTPUT_TAC) fprintf(out_stream, __VA_ARGS__); } while (0)

int starts_with(const char* s, const char* prefix) {
    return strncmp(s, prefix, strlen(prefix)) == 0;
}

int starts_with_ci(const char* s, const char* prefix) {
    size_t i = 0;
    while (prefix[i] != '\0') {
        if (s[i] == '\0') {
            return 0;
        }
        if (tolower((unsigned char)s[i]) != tolower((unsigned char)prefix[i])) {
            return 0;
        }
        i++;
    }
    return 1;
}

int contains_ci(const char* s, const char* needle) {
    size_t nlen = strlen(needle);
    size_t i;
    if (nlen == 0) {
        return 1;
    }
    for (i = 0; s[i] != '\0'; i++) {
        size_t j = 0;
        while (needle[j] != '\0' && s[i + j] != '\0' &&
               tolower((unsigned char)s[i + j]) == tolower((unsigned char)needle[j])) {
            j++;
        }
        if (j == nlen) {
            return 1;
        }
    }
    return 0;
}

void rstrip_inplace(char* s) {
    int len = (int)strlen(s);
    while (len > 0 && (s[len - 1] == '\n' || s[len - 1] == '\r' || isspace((unsigned char)s[len - 1]))) {
        s[len - 1] = '\0';
        len--;
    }
}

char* lstrip_ptr(char* s) {
    while (*s && isspace((unsigned char)*s)) {
        s++;
    }
    return s;
}

void replace_all(char* s, const char* from, const char* to, size_t maxlen) {
    char buffer[4096];
    char* cursor = s;
    char* pos;
    size_t from_len = strlen(from);

    buffer[0] = '\0';
    if (from_len == 0) {
        return;
    }

    while ((pos = strstr(cursor, from)) != NULL) {
        size_t head_len = (size_t)(pos - cursor);
        if (strlen(buffer) + head_len + strlen(to) + 1 >= maxlen) {
            break;
        }
        strncat(buffer, cursor, head_len);
        strcat(buffer, to);
        cursor = pos + from_len;
    }

    strncat(buffer, cursor, maxlen - strlen(buffer) - 1);
    strncpy(s, buffer, maxlen - 1);
    s[maxlen - 1] = '\0';
}

void rewrite_common_tokens(char* line, size_t maxlen) {
    char temp[4096];
    temp[0] = '\0';
    strncpy(temp, line, sizeof(temp) - 1);
    temp[sizeof(temp) - 1] = '\0';

    replace_all(temp, " ebong ", " and ", sizeof(temp));
    replace_all(temp, " othoba ", " or ", sizeof(temp));
    replace_all(temp, " true", " True", sizeof(temp));
    replace_all(temp, " false", " False", sizeof(temp));
    replace_all(temp, "dekhao(", "print(", sizeof(temp));
    replace_all(temp, "dekhao (", "print(", sizeof(temp));
    replace_all(temp, "Ultao(", "Ultao(", sizeof(temp));
    replace_all(temp, "akao rekha(", "akao_rekha(", sizeof(temp));
    replace_all(temp, "akao borgo(", "akao_borgo(", sizeof(temp));
    replace_all(temp, "akao britto(", "akao_britto(", sizeof(temp));
    replace_all(temp, "akao ayoto(", "akao_ayoto(", sizeof(temp));
    replace_all(temp, " pass ", " pass_ ", sizeof(temp));
    replace_all(temp, " pass=", " pass_=", sizeof(temp));
    replace_all(temp, " pass)", " pass_)", sizeof(temp));
    replace_all(temp, "(pass", "(pass_", sizeof(temp));
    replace_all(temp, ",pass", ",pass_", sizeof(temp));
    replace_all(temp, ", pass", ", pass_", sizeof(temp));

    if (starts_with(temp, "pass ")) {
        char shifted[4096];
        snprintf(shifted, sizeof(shifted), "pass_%s", temp + 4);
        strncpy(temp, shifted, sizeof(temp) - 1);
        temp[sizeof(temp) - 1] = '\0';
    }
    if (starts_with(temp, "pass=")) {
        char shifted2[4096];
        snprintf(shifted2, sizeof(shifted2), "pass_%s", temp + 4);
        strncpy(temp, shifted2, sizeof(temp) - 1);
        temp[sizeof(temp) - 1] = '\0';
    }

    strncpy(line, temp, maxlen - 1);
    line[maxlen - 1] = '\0';
}

void strip_type_prefix(char* line) {
    const char* two_word_types[] = {
        "thala shonkha ", "thala doshomic ", "thala dosomik ", "thala dosomic ",
        "thala lekha ", "thala jachai ", "thala okkhor "
    };
    const char* one_word_types[] = {
        "shonkha ", "doshomic ", "dosomik ", "dosomic ", "lekha ",
        "jachai ", "okkhor ", "thala ", "bindu ", "chitra ", "rong "
    };
    int i;

    for (i = 0; i < (int)(sizeof(two_word_types) / sizeof(two_word_types[0])); i++) {
        if (starts_with_ci(line, two_word_types[i])) {
            memmove(line, line + strlen(two_word_types[i]), strlen(line + strlen(two_word_types[i])) + 1);
            return;
        }
    }
    for (i = 0; i < (int)(sizeof(one_word_types) / sizeof(one_word_types[0])); i++) {
        if (starts_with_ci(line, one_word_types[i])) {
            memmove(line, line + strlen(one_word_types[i]), strlen(line + strlen(one_word_types[i])) + 1);
            return;
        }
    }
}

void write_indent(FILE* out, int level) {
    int i;
    for (i = 0; i < level; i++) {
        fprintf(out, "    ");
    }
}

void write_runtime_prelude(FILE* out) {
    fprintf(out, "from collections import Counter\n");
    fprintf(out, "import math\n");
    fprintf(out, "import builtins\n\n");
    fprintf(out, "def Ultao(s):\n    return str(s)[::-1]\n\n");
    fprintf(out, "def gor(arr):\n    return builtins.sum(arr)/builtins.len(arr) if arr else 0\n\n");
    fprintf(out, "def jogfol(arr):\n    return builtins.sum(arr)\n\n");
    fprintf(out, "def gonona(arr):\n    return builtins.len(arr)\n\n");
    fprintf(out, "def modhyok(arr):\n    if not arr: return 0\n    s=builtins.sorted(arr)\n    n=builtins.len(s)\n    m=n//2\n    return s[m] if n%%2==1 else (s[m-1]+s[m])/2\n\n");
    fprintf(out, "def procholok(arr):\n    if not arr: return 0\n    return Counter(arr).most_common(1)[0][0]\n\n");
    fprintf(out, "def shima(arr):\n    return (builtins.max(arr)-builtins.min(arr)) if arr else 0\n\n");
    fprintf(out, "def bichyuti(arr):\n    if not arr: return 0\n    m = gor(arr)\n    return builtins.sum((x-m)**2 for x in arr)/builtins.len(arr)\n\n");
    fprintf(out, "def bindu(x, y):\n    return (x, y)\n\n");
    fprintf(out, "def chitra(w, h):\n    return {\"width\": w, \"height\": h}\n\n");
    fprintf(out, "def akao_rekha(*args):\n    return None\n\n");
    fprintf(out, "def akao_borgo(*args):\n    return None\n\n");
    fprintf(out, "def akao_britto(*args):\n    return None\n\n");
    fprintf(out, "def akao_ayoto(*args):\n    return None\n\n");
    fprintf(out, "def __set_idx(arr, idx, value):\n    i = int(idx)\n    if i < 0: raise IndexError('negative index not supported in runtime helper')\n    if i >= len(arr):\n        arr.extend([None] * (i - len(arr) + 1))\n    arr[i] = value\n\n");
}

int translate_to_python(const char* input_path, const char* output_path) {
    FILE* in = fopen(input_path, "r");
    FILE* out;
    char raw[4096];
    int indent = 0;

    if (!in) {
        perror(input_path);
        return 1;
    }

    out = fopen(output_path, "w");
    if (!out) {
        fclose(in);
        perror(output_path);
        return 1;
    }

    write_runtime_prelude(out);

    while (fgets(raw, sizeof(raw), in) != NULL) {
        char line[4096];
        char lhs_arr[256], lhs_idx[256], rhs_expr[2048];
        char* s;
        int is_array_decl = 0;
        int from_declaration = 0;
        strncpy(line, raw, sizeof(line) - 1);
        line[sizeof(line) - 1] = '\0';
        rstrip_inplace(line);
        s = lstrip_ptr(line);

        if (strlen(s) == 0) {
            fprintf(out, "\n");
            continue;
        }

        if (starts_with(s, "___")) {
            if (indent > 0) {
                indent--;
            }
            continue;
        }

        if (starts_with(s, "nahole:")) {
            if (indent > 0) {
                indent--;
            }
            write_indent(out, indent);
            fprintf(out, "else:\n");
            indent++;
            continue;
        }

        if (starts_with(s, "jodi ")) {
            char* p = strstr(s, " tahole:");
            if (p) {
                char cond[2048];
                *p = '\0';
                strncpy(cond, s + 5, sizeof(cond) - 1);
                cond[sizeof(cond) - 1] = '\0';
                rewrite_common_tokens(cond, sizeof(cond));
                write_indent(out, indent);
                fprintf(out, "if %s:\n", cond);
                indent++;
                continue;
            }
        }

        if (starts_with(s, "jotokkhon ")) {
            size_t n = strlen(s);
            if (n > 0 && s[n - 1] == ':') {
                char cond[2048];
                s[n - 1] = '\0';
                strncpy(cond, s + 10, sizeof(cond) - 1);
                cond[sizeof(cond) - 1] = '\0';
                rewrite_common_tokens(cond, sizeof(cond));
                write_indent(out, indent);
                fprintf(out, "while %s:\n", cond);
                indent++;
                continue;
            }
        }

        if (starts_with(s, "ghoro ")) {
            char var[128], start[128], end[128], step[128];
            if (sscanf(s, "ghoro %127s %127s theke %127s dhap %127[^:]", var, start, end, step) == 4) {
                write_indent(out, indent);
                fprintf(out, "for %s in range(%s, (%s) + 1, %s):\n", var, start, end, step);
                indent++;
                continue;
            }
            if (sscanf(s, "ghoro %127s %127s theke %127[^:]", var, start, end) == 3) {
                write_indent(out, indent);
                fprintf(out, "for %s in range(%s, (%s) + 1):\n", var, start, end);
                indent++;
                continue;
            }
        }

        if (starts_with(s, "kaj ")) {
            write_indent(out, indent);
            fprintf(out, "def %s\n", s + 4);
            indent++;
            continue;
        }

        if (starts_with(s, "ferot ")) {
            write_indent(out, indent);
            fprintf(out, "return %s\n", s + 6);
            continue;
        }

        if (starts_with(s, "neo(")) {
            char name[128];
            if (sscanf(s, "neo(%127[^)])", name) == 1) {
                write_indent(out, indent);
                fprintf(out, "%s = input()\n", name);
                continue;
            }
        }

        if (strcmp(s, "sesh") == 0) {
            write_indent(out, indent);
            fprintf(out, "break\n");
            continue;
        }

        if (strcmp(s, "cholte_thako") == 0) {
            write_indent(out, indent);
            fprintf(out, "continue\n");
            continue;
        }

        if (starts_with(s, "#")) {
            write_indent(out, indent);
            fprintf(out, "%s\n", s);
            continue;
        }

        if (starts_with(s, "dhori ")) {
            from_declaration = 1;
            is_array_decl = contains_ci(s, "thala ");
            s += 6;
            s = lstrip_ptr(s);
        }

        strip_type_prefix(s);
        rewrite_common_tokens(s, sizeof(line));

        if (sscanf(s, "%255[^[][%255[^]]] = %2047[^\n]", lhs_arr, lhs_idx, rhs_expr) == 3) {
            write_indent(out, indent);
            fprintf(out, "__set_idx(%s, %s, %s)\n", lhs_arr, lhs_idx, rhs_expr);
            continue;
        }

        if (from_declaration && strchr(s, '=') == NULL && strchr(s, '(') == NULL && strchr(s, '[') == NULL && strchr(s, ' ') == NULL) {
            write_indent(out, indent);
            if (is_array_decl) {
                fprintf(out, "%s = []\n", s);
            } else {
                fprintf(out, "%s = None\n", s);
            }
            continue;
        }

        write_indent(out, indent);
        fprintf(out, "%s\n", s);
    }

    fclose(out);
    fclose(in);
    return 0;
}

int run_generated_python(const char* script_path) {
    char command[1024];
    int rc;
#ifdef _WIN32
    snprintf(command, sizeof(command), "py -3 \"%s\"", script_path);
    rc = system(command);
    if (rc != 0) {
        snprintf(command, sizeof(command), "python \"%s\"", script_path);
        rc = system(command);
    }
#else
    snprintf(command, sizeof(command), "python3 \"%s\"", script_path);
    rc = system(command);
    if (rc != 0) {
        snprintf(command, sizeof(command), "python \"%s\"", script_path);
        rc = system(command);
    }
#endif
    return rc == 0 ? 0 : 1;
}

int temp_count = 0;
int label_count = 0;
int loop_depth = 0;
int error_count = 0;

char* new_temp() {
    char* s = malloc(10);
    sprintf(s, "t%d", temp_count++);
    return s;
}

char* new_label() {
    char* s = malloc(10);
    sprintf(s, "L%d", label_count++);
    return s;
}

void emit(const char* res, const char* arg1, const char* op, const char* arg2) {
    if (output_mode != OUTPUT_TAC) {
        return;
    }
    if (op && arg2)
        OUT_PRINTF("%s = %s %s %s\n", res, arg1, op, arg2);
    else if (op)
        OUT_PRINTF("%s = %s %s\n", res, op, arg1);
    else
        OUT_PRINTF("%s = %s\n", res, arg1);
}

void emit_label(const char* label) {
    if (output_mode != OUTPUT_TAC) {
        return;
    }
    OUT_PRINTF("%s:\n", label);
}

void emit_goto(const char* label) {
    if (output_mode != OUTPUT_TAC) {
        return;
    }
    OUT_PRINTF("goto %s\n", label);
}

void emit_if(const char* cond, const char* label) {
    if (output_mode != OUTPUT_TAC) {
        return;
    }
    OUT_PRINTF("if %s goto %s\n", cond, label);
}

void emit_call(const char* res, const char* func, const char* arg) {
    if (output_mode != OUTPUT_TAC) {
        return;
    }
    OUT_PRINTF("param %s\n", arg);
    OUT_PRINTF("%s = call %s, 1\n", res, func);
}

%}

%union {
    char* str;
}

%token <str> TOKEN_INTEGER TOKEN_FLOAT TOKEN_STRING TOKEN_CHAR TOKEN_IDENTIFIER
%token TOKEN_KEYWORD_SHONKHA TOKEN_KEYWORD_DOSOMIK TOKEN_KEYWORD_DOSHOMIK TOKEN_KEYWORD_LEKHA TOKEN_KEYWORD_JACHAI
%token TOKEN_KEYWORD_DHORI TOKEN_KEYWORD_OKKHOR TOKEN_KEYWORD_SHUNNO TOKEN_KEYWORD_BANAO TOKEN_KEYWORD_DHRUBO
%token TOKEN_KEYWORD_EBONG TOKEN_KEYWORD_OTHOBA TOKEN_KEYWORD_JODI TOKEN_KEYWORD_TAHOLE TOKEN_KEYWORD_NAHOLE
%token TOKEN_KEYWORD_JOTOKKHON TOKEN_KEYWORD_GHORO TOKEN_KEYWORD_THEKE TOKEN_KEYWORD_DHAP TOKEN_KEYWORD_CHOLTE_THAKO
%token TOKEN_KEYWORD_SESH TOKEN_KEYWORD_KAJ TOKEN_KEYWORD_FEROT TOKEN_KEYWORD_DEKHAO TOKEN_KEYWORD_NEO
%token TOKEN_KEYWORD_THALA TOKEN_KEYWORD_AKAR TOKEN_KEYWORD_ULTAO
%token TOKEN_KEYWORD_GOR TOKEN_KEYWORD_MODHYOK TOKEN_KEYWORD_PROCHOLOK TOKEN_KEYWORD_SHIMA TOKEN_KEYWORD_BICHYUTI TOKEN_KEYWORD_JOGFOL TOKEN_KEYWORD_GONONA
%token TOKEN_KEYWORD_CHITRA TOKEN_KEYWORD_AKAO TOKEN_KEYWORD_BINDU TOKEN_KEYWORD_REKHA TOKEN_KEYWORD_BORGO TOKEN_KEYWORD_BRITTO TOKEN_KEYWORD_AYOTO TOKEN_KEYWORD_RONG
%token TOKEN_BOOLEAN_TRUE TOKEN_BOOLEAN_FALSE
%token TOKEN_OPERATOR_ASSIGN TOKEN_OPERATOR_EQ TOKEN_OPERATOR_NE TOKEN_OPERATOR_GE TOKEN_OPERATOR_LE TOKEN_OPERATOR_PLUS TOKEN_OPERATOR_MINUS TOKEN_OPERATOR_MUL TOKEN_OPERATOR_DIV TOKEN_OPERATOR_GT TOKEN_OPERATOR_LT TOKEN_OPERATOR_AND TOKEN_OPERATOR_OR
%token TOKEN_LPAREN TOKEN_RPAREN TOKEN_COLON TOKEN_BLOCK_END TOKEN_COMMA TOKEN_LBRACKET TOKEN_RBRACKET

%type <str> expression variable_declaration assignment statement statement_list if_statement while_statement for_statement print_statement graph_statement stat_function function_declaration return_statement neo_statement optional_else loop_scope_start

%left TOKEN_OPERATOR_OR
%left TOKEN_OPERATOR_AND
%left TOKEN_OPERATOR_EQ TOKEN_OPERATOR_NE TOKEN_OPERATOR_GE TOKEN_OPERATOR_LE TOKEN_OPERATOR_GT TOKEN_OPERATOR_LT
%left TOKEN_OPERATOR_PLUS TOKEN_OPERATOR_MINUS
%left TOKEN_OPERATOR_MUL TOKEN_OPERATOR_DIV

%%

program:
    statement_list
    ;

statement_list:
    %empty { $$ = NULL; }
    | statement_list statement { $$ = NULL; }
    ;

statement:
    variable_declaration
    | assignment
    | if_statement
    | while_statement
    | for_statement
    | print_statement
    | neo_statement
    | graph_statement
    | function_declaration
    | return_statement
    | TOKEN_KEYWORD_SESH {
        if (loop_depth <= 0) {
            yyerror("'sesh' used outside loop");
        } else {
            if (output_mode == OUTPUT_AST) {
                ast_print_line(1, "Break");
            } else {
                OUT_PRINTF("break\n");
            }
        }
    }
    | TOKEN_KEYWORD_CHOLTE_THAKO {
        if (loop_depth <= 0) {
            yyerror("'cholte_thako' used outside loop");
        } else {
            if (output_mode == OUTPUT_AST) {
                ast_print_line(1, "Continue");
            } else {
                OUT_PRINTF("continue\n");
            }
        }
    }
    ;

neo_statement:
    TOKEN_KEYWORD_NEO TOKEN_LPAREN TOKEN_IDENTIFIER TOKEN_RPAREN {
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "Input(name=%s)", $3);
            ast_print_line(1, buffer);
        } else {
            OUT_PRINTF("neo %s\n", $3);
        }
        $$ = NULL;
    }
    ;

for_statement:
    TOKEN_KEYWORD_GHORO TOKEN_IDENTIFIER expression TOKEN_KEYWORD_THEKE expression TOKEN_COLON loop_scope_start statement_list TOKEN_BLOCK_END {
        loop_depth--;
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "For(var=%s, start=%s, end=%s)", $2, $3, $5);
            ast_print_line(1, buffer);
            $$ = NULL;
        } else {
        emit($2, $3, NULL, NULL);
        char* L1 = new_label();
        emit_label(L1);
        char* t = new_temp();
        emit(t, $2, "<=", $5);
        char* L2 = new_label();
        emit_if(t, L2);
        char* L3 = new_label();
        emit_goto(L3);
        emit_label(L2);
        OUT_PRINTF("goto %s\n", L1);
        emit_label(L3);
        }
    }
    | TOKEN_KEYWORD_GHORO TOKEN_IDENTIFIER expression TOKEN_KEYWORD_THEKE expression TOKEN_KEYWORD_DHAP expression TOKEN_COLON loop_scope_start statement_list TOKEN_BLOCK_END {
        loop_depth--;
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "For(var=%s, start=%s, end=%s, step=%s)", $2, $3, $5, $7);
            ast_print_line(1, buffer);
            $$ = NULL;
        } else {
        emit($2, $3, NULL, NULL);
        char* L1 = new_label();
        emit_label(L1);
        char* t = new_temp();
        emit(t, $2, "<=", $5);
        char* L2 = new_label();
        emit_if(t, L2);
        char* L3 = new_label();
        emit_goto(L3);
        emit_label(L2);
        OUT_PRINTF("t_step = %s + %s\n", $2, $7);
        OUT_PRINTF("%s = t_step\n", $2);
        OUT_PRINTF("goto %s\n", L1);
        emit_label(L3);
        }
    }
    ;

function_declaration:
    TOKEN_KEYWORD_KAJ TOKEN_IDENTIFIER TOKEN_LPAREN parameter_list TOKEN_RPAREN TOKEN_COLON statement_list TOKEN_BLOCK_END {
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "FunctionDecl(name=%s)", $2);
            ast_print_line(1, buffer);
        } else {
            OUT_PRINTF("begin func %s\n", $2);
            OUT_PRINTF("end func %s\n", $2);
        }
    }
    ;

parameter_list:
    TOKEN_IDENTIFIER
    | TOKEN_IDENTIFIER TOKEN_COMMA parameter_list
    | %empty
    ;

return_statement:
    TOKEN_KEYWORD_FEROT expression {
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "Return(expr=%s)", $2);
            ast_print_line(1, buffer);
        } else {
            OUT_PRINTF("return %s\n", $2);
        }
        $$ = NULL;
    }
    ;

variable_declaration:
    TOKEN_KEYWORD_DHORI type_list TOKEN_IDENTIFIER TOKEN_OPERATOR_ASSIGN expression {
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "VarDecl(name=%s, init=%s)", $3, $5);
            ast_print_line(1, buffer);
        } else {
            emit($3, $5, NULL, NULL);
        }
    }
    | type_list TOKEN_IDENTIFIER TOKEN_OPERATOR_ASSIGN expression {
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "VarDecl(name=%s, init=%s)", $2, $4);
            ast_print_line(1, buffer);
        } else {
            emit($2, $4, NULL, NULL);
        }
    }
    | TOKEN_KEYWORD_DHORI type_list TOKEN_IDENTIFIER {
        // Declaration without assignment
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "VarDecl(name=%s)", $3);
            ast_print_line(1, buffer);
        } else {
            OUT_PRINTF("declare %s\n", $3);
        }
    }
    | type_list TOKEN_IDENTIFIER {
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "VarDecl(name=%s)", $2);
            ast_print_line(1, buffer);
        } else {
            OUT_PRINTF("declare %s\n", $2);
        }
    }
    | TOKEN_KEYWORD_DHORI TOKEN_IDENTIFIER TOKEN_IDENTIFIER TOKEN_OPERATOR_ASSIGN expression {
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "VarDecl(name=%s, init=%s)", $3, $5);
            ast_print_line(1, buffer);
        } else {
            emit($3, $5, NULL, NULL);
        }
    }
    ;

type_list:
    type
    | type type_list
    ;

type:
    TOKEN_KEYWORD_SHONKHA
    | TOKEN_KEYWORD_DOSOMIK
    | TOKEN_KEYWORD_DOSHOMIK
    | TOKEN_KEYWORD_LEKHA
    | TOKEN_KEYWORD_JACHAI
    | TOKEN_KEYWORD_OKKHOR
    | TOKEN_KEYWORD_THALA
    | TOKEN_KEYWORD_CHITRA
    | TOKEN_KEYWORD_RONG
    | TOKEN_KEYWORD_BINDU
    ;

assignment:
    TOKEN_IDENTIFIER TOKEN_OPERATOR_ASSIGN expression {
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "Assign(name=%s, expr=%s)", $1, $3);
            ast_print_line(1, buffer);
        } else {
            emit($1, $3, NULL, NULL);
        }
    }
    | TOKEN_IDENTIFIER TOKEN_LBRACKET expression TOKEN_RBRACKET TOKEN_OPERATOR_ASSIGN expression {
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "ArrayAssign(name=%s, index=%s, expr=%s)", $1, $3, $6);
            ast_print_line(1, buffer);
        } else {
            OUT_PRINTF("%s[%s] = %s\n", $1, $3, $6);
        }
    }
    ;

expression:
    TOKEN_INTEGER { $$ = strdup($1); }
    | TOKEN_FLOAT { $$ = strdup($1); }
    | TOKEN_STRING { $$ = strdup($1); }
    | TOKEN_CHAR { $$ = strdup($1); }
    | TOKEN_BOOLEAN_TRUE { $$ = strdup("true"); }
    | TOKEN_BOOLEAN_FALSE { $$ = strdup("false"); }
    | TOKEN_IDENTIFIER { $$ = strdup($1); }
    | TOKEN_IDENTIFIER TOKEN_LBRACKET expression TOKEN_RBRACKET {
        char* t = new_temp();
        if (output_mode != OUTPUT_AST) {
            OUT_PRINTF("%s = %s[%s]\n", t, $1, $3);
        }
        $$ = t;
    }
    | expression TOKEN_OPERATOR_PLUS expression {
        char* t = new_temp();
        emit(t, $1, "+", $3);
        $$ = t;
    }
    | expression TOKEN_OPERATOR_MINUS expression {
        char* t = new_temp();
        emit(t, $1, "-", $3);
        $$ = t;
    }
    | expression TOKEN_OPERATOR_MUL expression {
        char* t = new_temp();
        emit(t, $1, "*", $3);
        $$ = t;
    }
    | expression TOKEN_OPERATOR_DIV expression {
        char* t = new_temp();
        emit(t, $1, "/", $3);
        $$ = t;
    }
    | expression TOKEN_OPERATOR_GT expression {
        char* t = new_temp();
        emit(t, $1, ">", $3);
        $$ = t;
    }
    | expression TOKEN_OPERATOR_LT expression {
        char* t = new_temp();
        emit(t, $1, "<", $3);
        $$ = t;
    }
    | expression TOKEN_OPERATOR_EQ expression {
        char* t = new_temp();
        emit(t, $1, "==", $3);
        $$ = t;
    }
    | expression TOKEN_OPERATOR_NE expression {
        char* t = new_temp();
        emit(t, $1, "!=", $3);
        $$ = t;
    }
    | expression TOKEN_OPERATOR_GE expression {
        char* t = new_temp();
        emit(t, $1, ">=", $3);
        $$ = t;
    }
    | expression TOKEN_OPERATOR_LE expression {
        char* t = new_temp();
        emit(t, $1, "<=", $3);
        $$ = t;
    }
    | expression TOKEN_OPERATOR_AND expression {
        char* t = new_temp();
        emit(t, $1, "&&", $3);
        $$ = t;
    }
    | expression TOKEN_OPERATOR_OR expression {
        char* t = new_temp();
        emit(t, $1, "||", $3);
        $$ = t;
    }
    | stat_function { $$ = $1; }
    | TOKEN_KEYWORD_ULTAO TOKEN_LPAREN expression TOKEN_RPAREN {
        char* t = new_temp();
        emit_call(t, "Ultao", $3);
        $$ = t;
    }
    | TOKEN_LPAREN expression TOKEN_RPAREN { $$ = $2; }
    | TOKEN_LBRACKET list_elements TOKEN_RBRACKET { $$ = strdup("ARRAY_LITERAL"); }
    | TOKEN_KEYWORD_BINDU TOKEN_LPAREN expression TOKEN_COMMA expression TOKEN_RPAREN {
        char* t = new_temp();
        if (output_mode != OUTPUT_AST) {
            OUT_PRINTF("param %s\n", $5);
            OUT_PRINTF("param %s\n", $3);
            OUT_PRINTF("%s = call bindu, 2\n", t);
        }
        $$ = t;
    }
    | TOKEN_KEYWORD_CHITRA TOKEN_LPAREN expression TOKEN_COMMA expression TOKEN_RPAREN {
        char* t = new_temp();
        if (output_mode != OUTPUT_AST) {
            OUT_PRINTF("param %s\n", $5);
            OUT_PRINTF("param %s\n", $3);
            OUT_PRINTF("%s = call chitra, 2\n", t);
        }
        $$ = t;
    }
    ;

list_elements:
    expression
    | expression TOKEN_COMMA list_elements
    | %empty
    ;

stat_function:
    TOKEN_KEYWORD_GOR TOKEN_LPAREN expression TOKEN_RPAREN {
        char* t = new_temp();
        emit_call(t, "gor", $3);
        $$ = t;
    }
    | TOKEN_KEYWORD_JOGFOL TOKEN_LPAREN expression TOKEN_RPAREN {
        char* t = new_temp();
        emit_call(t, "jogfol", $3);
        $$ = t;
    }
    | TOKEN_KEYWORD_GONONA TOKEN_LPAREN expression TOKEN_RPAREN {
        char* t = new_temp();
        emit_call(t, "gonona", $3);
        $$ = t;
    }
    | TOKEN_KEYWORD_MODHYOK TOKEN_LPAREN expression TOKEN_RPAREN {
        char* t = new_temp();
        emit_call(t, "modhyok", $3);
        $$ = t;
    }
    | TOKEN_KEYWORD_PROCHOLOK TOKEN_LPAREN expression TOKEN_RPAREN {
        char* t = new_temp();
        emit_call(t, "procholok", $3);
        $$ = t;
    }
    | TOKEN_KEYWORD_SHIMA TOKEN_LPAREN expression TOKEN_RPAREN {
        char* t = new_temp();
        emit_call(t, "shima", $3);
        $$ = t;
    }
    | TOKEN_KEYWORD_BICHYUTI TOKEN_LPAREN expression TOKEN_RPAREN {
        char* t = new_temp();
        emit_call(t, "bichyuti", $3);
        $$ = t;
    }
    ;

if_statement:
    TOKEN_KEYWORD_JODI expression TOKEN_KEYWORD_TAHOLE TOKEN_COLON statement_list optional_else TOKEN_BLOCK_END {
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "If(condition=%s)", $2);
            ast_print_line(1, buffer);
            $$ = NULL;
        } else {
        char* L_then = new_label();
        char* L_else = new_label();
        char* L_end = new_label();

        emit_if($2, L_then);
        emit_goto(L_else);
        emit_label(L_then);
        emit_goto(L_end);
        emit_label(L_else);
        emit_label(L_end);
        $$ = NULL;
        }
    }
    ;

optional_else:
    TOKEN_KEYWORD_NAHOLE TOKEN_COLON statement_list { $$ = NULL; }
    | %empty { $$ = NULL; }
    ;

while_statement:
    TOKEN_KEYWORD_JOTOKKHON {
        if (output_mode == OUTPUT_AST) {
            $<str>$ = strdup("AST_WHILE_START");
        } else {
            char* L1 = new_label();
            emit_label(L1);
            $<str>$ = L1;
        }
    } expression TOKEN_COLON loop_scope_start {
        if (output_mode == OUTPUT_AST) {
            $<str>$ = strdup($3);
        } else {
            char* L2 = new_label();
            emit_if($3, L2);
            char* L3 = new_label();
            emit_goto(L3);
            emit_label(L2);
            $<str>$ = L3; // Save L3 for end of while
        }
    } statement_list TOKEN_BLOCK_END {
        loop_depth--;
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "While(condition=%s)", $<str>6);
            ast_print_line(1, buffer);
        } else {
            emit_goto($<str>2);
            emit_label($<str>6);
        }
    }
    ;

loop_scope_start:
    %empty {
        loop_depth++;
        $$ = NULL;
    }
    ;

print_statement:
    TOKEN_KEYWORD_DEKHAO TOKEN_LPAREN expression TOKEN_RPAREN {
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "Print(expr=%s)", $3);
            ast_print_line(1, buffer);
        } else {
            OUT_PRINTF("param %s\n", $3);
            OUT_PRINTF("call dekhao, 1\n");
        }
        $$ = NULL;
    }
    ;

graph_statement:
    TOKEN_KEYWORD_AKAO TOKEN_IDENTIFIER TOKEN_LPAREN expression_list TOKEN_RPAREN {
        if (output_mode == OUTPUT_AST) {
            char buffer[256];
            snprintf(buffer, sizeof(buffer), "GraphCall(name=%s)", $2);
            ast_print_line(1, buffer);
        } else {
            OUT_PRINTF("call akao_%s, %d\n", $2, 0); // Simplified
        }
        $$ = NULL;
    }
    | TOKEN_KEYWORD_AKAO TOKEN_KEYWORD_REKHA TOKEN_LPAREN expression TOKEN_COMMA expression TOKEN_RPAREN {
        if (output_mode == OUTPUT_AST) {
            ast_print_line(1, "GraphCall(name=rekha)");
        } else {
            OUT_PRINTF("param %s\n", $6);
            OUT_PRINTF("param %s\n", $4);
            OUT_PRINTF("call akao_rekha, 2\n");
        }
    }
    | TOKEN_KEYWORD_AKAO TOKEN_KEYWORD_BORGO TOKEN_LPAREN expression TOKEN_COMMA expression TOKEN_RPAREN {
        if (output_mode == OUTPUT_AST) {
            ast_print_line(1, "GraphCall(name=borgo)");
        } else {
            OUT_PRINTF("param %s\n", $6);
            OUT_PRINTF("param %s\n", $4);
            OUT_PRINTF("call akao_borgo, 2\n");
        }
    }
    | TOKEN_KEYWORD_AKAO TOKEN_KEYWORD_BRITTO TOKEN_LPAREN expression TOKEN_COMMA expression TOKEN_RPAREN {
        if (output_mode == OUTPUT_AST) {
            ast_print_line(1, "GraphCall(name=britto)");
        } else {
            OUT_PRINTF("param %s\n", $6);
            OUT_PRINTF("param %s\n", $4);
            OUT_PRINTF("call akao_britto, 2\n");
        }
    }
    | TOKEN_KEYWORD_AKAO TOKEN_KEYWORD_BRITTO TOKEN_LPAREN expression TOKEN_RPAREN {
        if (output_mode == OUTPUT_AST) {
            ast_print_line(1, "GraphCall(name=britto)");
        } else {
            OUT_PRINTF("param %s\n", $4);
            OUT_PRINTF("call akao_britto, 1\n");
        }
    }
    | TOKEN_KEYWORD_AKAO TOKEN_KEYWORD_AYOTO TOKEN_LPAREN expression_list TOKEN_RPAREN {
        if (output_mode == OUTPUT_AST) {
            ast_print_line(1, "GraphCall(name=ayoto)");
        } else {
            OUT_PRINTF("call akao_ayoto, 0\n");
        }
    }
    ;

expression_list:
    expression
    | expression TOKEN_COMMA expression_list
    | %empty
    ;

%%

void yyerror(const char *s) {
    error_count++;
    fprintf(stderr, "Error: %s at line %d\n", s, yylineno);
}

int main(int argc, char **argv) {
    int parse_status;
    int i;
    const char* input_path = NULL;
    const char* runtime_script = "banglang_runtime_generated.py";

    out_stream = stdout;

    for (i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--ast") == 0) {
            output_mode = OUTPUT_AST;
        } else if (strcmp(argv[i], "--tac") == 0) {
            output_mode = OUTPUT_TAC;
        } else if (strcmp(argv[i], "--run") == 0) {
            output_mode = OUTPUT_RUN;
        } else if (argv[i][0] != '-') {
            input_path = argv[i];
        }
    }

    if (output_mode == OUTPUT_RUN && !input_path) {
        fprintf(stderr, "Error: --run requires an input file\n");
        return 1;
    }

    if (input_path) {
        extern FILE *yyin;
        yyin = fopen(input_path, "r");
        if (!yyin) {
            perror(input_path);
            return 1;
        }
    }

    if (output_mode == OUTPUT_AST) {
        print_ast_header();
    }

    parse_status = yyparse();
    if (parse_status != 0 || error_count > 0) {
        return 1;
    }

    if (output_mode == OUTPUT_RUN) {
        if (translate_to_python(input_path, runtime_script) != 0) {
            return 1;
        }
        return run_generated_python(runtime_script);
    }

    return 0;
}
