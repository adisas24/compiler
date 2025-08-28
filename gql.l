%{
    #include "gql.tab.h"//generise bison i sadrzi definicije tokena to omogucava se tokeni povezu
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>

    void yyerror(const char *s);//z greske-standardna funkcija za greske

   /* int lexer_started = 0;
    void lexer_start() {//ovo mi je samo da stampa poruku da je lekser krenuo sa radom
        if (!lexer_started) {
            printf("Pocetak leksera\n");
            lexer_started = 1;
        }
    }*/
%}

%%

"query"             {
                        yylval.str = strdup(yytext); 
                        printf("Yoken: QUERY Value: %s\n", yytext); 
                        return QUERY; 
                    }
"result_of_query"   { 
                        yylval.str = strdup(yytext);
                        printf("Token: RESULT_OF_QUERY Value: %s\n", yytext); 
                        return RESULT_OF_QUERY; 
                    }
"exec"              { 
                        yylval.str = strdup(yytext); 
                        printf("Token: EXEC Value: %s\n", yytext); 
                        return EXEC; 
                    }
"if"                 { return IF;}
"for"                { return FOR; }
"begin"              { return BEGIN_T; }
"end"                { return END_T; }
"in"                 { return IN; }
"empty"              { return EMPTY; }
"not_empty"          { return NOT_EMPTY; }
"url_exists"         { return URL_EXISTS; }

"++"                 { return PLUSPLUS; }
"--"                 {  return MINUSMINUS; }
"**"                 {  return STARSTAR; }
"+"                  {  return PLUS; }
"-"                  {  return MINUS; }
"*"                  {  return STAR; }
"|"                  {  return PIPE; }

"<"                  {  return LT; }
">"                  {  return RT; }
"("                  {  return LPAREN; }
")"                  {  return RPAREN; }
"["                  {  return LBRACK; }
"]"                  {  return RBRACK; }
","                  { return COMMA; }
";"                  {  return SEMICOLON; }
"="                  {  return EQUAL; }
":"                  {  return COLON; }

\"([^\"]*)\"          { 
                        yylval.str = strdup(yytext);
                        printf("Token: STRING  Value: %s\n", yylval.str); 
                        return STRING;
                      }
[a-zA-Z_][a-zA-Z0-9_]* { 
                        yylval.str = strdup(yytext); 
                        printf("Token: WORD  Value: %s\n", yytext); 
                        return WORD; 
                        }

[ \t\n\r]+           { }

.                    { printf("Nepoznat karakter: %s\n", yytext); }

%%

int yywrap() {//standarna funkcija koja se poziva kada se dodje do kraja fajla
    //lexer_start();
    printf("KRAJ SKENERA\n");
    return 1;//znak za kraj ulaza
}
