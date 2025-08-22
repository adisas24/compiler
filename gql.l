%{
    #include "gql.tab.h"//generise bison i sadrzi definicije tokena
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>

    void yyerror(const char *s);//z greske

    int lexer_started = 0;
    void lexer_start() {//ovo mi je samo da stampa poruku da je lekser krenuo sa radom
        if (!lexer_started) {
            printf("Starting lexer...\n");
            lexer_started = 1;
        }
    }
%}

%%

"query"             { lexer_start(); yylval.str = strdup(yytext); printf("Lexer token: QUERY           Value: %s\n", yytext); return QUERY; }
"result_of_query"    { lexer_start(); yylval.str = strdup(yytext); printf("Lexer token: RESULT_OF_QUERY Value: %s\n", yytext); return RESULT_OF_QUERY; }
"exec"               { lexer_start(); yylval.str = strdup(yytext); printf("Lexer token: EXEC            Value: %s\n", yytext); return EXEC; }
"if"                 { lexer_start(); printf("Lexer token: IF             Value: %s\n", yytext); return IF; }
"for"                { lexer_start(); printf("Lexer token: FOR            Value: %s\n", yytext); return FOR; }
"begin"              { lexer_start(); return BEGIN_T; }
"end"                { lexer_start(); return END_T; }
"in"                 { lexer_start(); return IN; }
"empty"              { lexer_start(); return EMPTY; }
"not_empty"          { lexer_start(); return NOT_EMPTY; }
"url_exists"         { lexer_start(); return URL_EXISTS; }

"++"                 { lexer_start(); return PLUSPLUS; }
"--"                 { lexer_start(); return MINUSMINUS; }
"**"                 { lexer_start(); return STARSTAR; }
"+"                  { lexer_start(); return PLUS; }
"-"                  { lexer_start(); return MINUS; }
"*"                  { lexer_start(); return STAR; }
"|"                  { lexer_start(); return PIPE; }

"<"                  { lexer_start(); return LT; }
">"                  { lexer_start(); return RT; }
"("                  { lexer_start(); return LPAREN; }
")"                  { lexer_start(); return RPAREN; }
"["                  { lexer_start(); return LBRACK; }
"]"                  { lexer_start(); return RBRACK; }
","                  { lexer_start(); return COMMA; }
";"                  { lexer_start(); return SEMICOLON; }
"="                  { lexer_start(); return EQUAL; }
":"                  { lexer_start(); return COLON; }

\"([^\"]*)\"          { lexer_start(); yylval.str = strdup(yytext); printf("Lexer token: STRING          Value: %s\n", yytext); return STRING; }
[a-zA-Z_][a-zA-Z0-9_]* { lexer_start(); yylval.str = strdup(yytext); printf("Lexer token: WORD            Value: %s\n", yytext); return WORD; }

[ \t\n\r]+           { /* ignore whitespace */ }

.                    { lexer_start(); printf("Unknown char: %s\n", yytext); }

%%

int yywrap() {
    printf("Lexer finished.\n");
    return 1;
}
