%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void yyerror(const char *s);
int yylex(void);//poziva lekser da dobije sledeci token

void print_token(const char* name, const char* value) {//samo stampa
    if(value)
        printf("Parser token: %-15s Value: %s\n", name, value);
    else
        printf("Parser token: %s\n", name);
}
%}

%union {
    char* str;
}

%token QUERY RESULT_OF_QUERY EXEC IF FOR BEGIN_T END_T IN EMPTY NOT_EMPTY URL_EXISTS
%token PLUS MINUS STAR PIPE PLUSPLUS MINUSMINUS STARSTAR
%token LT RT LBRACK RBRACK LPAREN RPAREN COMMA SEMICOLON EQUAL COLON
%token <str> WORD STRING

%type <str> VALUE term query terms directive assign_command list_of_queries query_list
%start program

%left PIPE
%left PLUS MINUS STAR

%%

program
    : declarations commands
    | declarations
    | commands
    ;

declarations
    : declaration
    | declarations declaration
    ;

declaration
    : QUERY WORD EQUAL query SEMICOLON
        { print_token("QUERY", $2); }
    | QUERY WORD EQUAL list_of_queries SEMICOLON
        { print_token("QUERY_LIST", $2); }
    | RESULT_OF_QUERY WORD SEMICOLON
        { print_token("RESULT_OF_QUERY", $2); }
    ;

commands
    : command
    | commands command
    ;

command
    : EXEC WORD SEMICOLON
        { print_token("EXEC", $2); }
    | IF condition BEGIN_T commands END_T
        { printf("IF block detected\n"); }
    | FOR WORD IN list_of_queries BEGIN_T commands END_T
        { print_token("FOR", $2); }
    | assign_command SEMICOLON
    | directive SEMICOLON
    ;

assign_command
    : WORD EQUAL EXEC WORD
        { print_token("Assign EXEC", $1); $$ = $1; }
    | WORD EQUAL WORD set_operator WORD
        { print_token("Assign SET", $1); $$ = $1; }
    ;

condition
    : EMPTY LPAREN WORD RPAREN
        { print_token("Condition EMPTY", $3); }
    | URL_EXISTS LPAREN WORD COMMA STRING RPAREN
        { print_token("Condition URL_EXISTS", $3); }
    | NOT_EMPTY LPAREN WORD RPAREN
        { print_token("Condition NOT_EMPTY", $3); }
    ;

list_of_queries
    : LBRACK query_list RBRACK
        { $$ = $2; }
    ;

query_list
    : query
    | query_list COMMA query
        { $$ = $1; }
    ;

query
    : LT terms RT
        { printf("Query detected\n"); }
    ;

terms
    : term
    | terms term
    | terms PIPE term
    ;

term
    : directive
        { $$ = $1; }
    | operator term
        { $$ = $2; }
    | WORD
        { $$ = $1; }
    | STRING
        { $$ = $1; }
    ;

operator
    : PLUS
    | MINUS
    | STAR
    ;

set_operator
    : PLUSPLUS
    | MINUSMINUS
    | STARSTAR
    ;

directive
    : WORD COLON VALUE
        { print_token("Directive", $1); $$ = $1; }
    ;

VALUE
    : WORD
        { $$ = $1; }
    | STRING
        { $$ = $1; }
    ;

%%

void yyerror(const char *s){
    fprintf(stderr, "Parse error: %s\n", s);
}

int main() {
    printf("Starting parser...\n");
    yyparse();
    printf("Parsing finished successfully!\n");
    return 0;
}
