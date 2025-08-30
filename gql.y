%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef enum {
    AST_PROGRAM,
    AST_DECLARATIONS,
    AST_COMMANDS,
    AST_QUERY_DECL,
    AST_RESULT_DECL,
    AST_QUERY_LIST_DECL,
    AST_EXEC,
    AST_IF,
    AST_FOR,
    AST_ASSIGN,
    AST_QUERY,
    AST_QUERY_LIST,
    AST_OR,
    AST_JUXTAPOSITION,
    AST_TERM,
    AST_DIRECTIVE,
    AST_VALUE,
    AST_PLUS,
    AST_MINUS,
    AST_STAR,
    AST_SET_PLUSPLUS,
    AST_SET_DIFF,
    AST_SET_INTER,
    AST_EMPTY,
    AST_NOT_EMPTY,
    AST_URL_EXISTS
} ASTNodeType;

typedef struct ASTNode{
    ASTNodeType type;
    char *value;
    struct ASTNode **children;
    int child_count;
}ASTNode;

ASTNode* new_ast_node(ASTNodeType type, const char* value){
    ASTNode* node = malloc(sizeof(ASTNode));
    node->type = type;
    node->value = value ? strdup(value) : NULL;
    node->children = NULL;
    node->child_count = 0;
    return node;
}
void add_child(ASTNode* parent, ASTNode* child){
    parent->children = realloc(parent->children, sizeof(ASTNode*) * (parent->child_count+1));
    parent->children[parent->child_count++] = child;

}

const char* ast_type_name(ASTNodeType type) {
    switch(type) {
        case AST_PROGRAM: return "AST_PROGRAM";
        case AST_DECLARATIONS: return "AST_DECLARATIONS";
        case AST_COMMANDS: return "AST_COMMANDS";
        case AST_QUERY_DECL: return "AST_QUERY_DECL";
        case AST_QUERY_LIST_DECL: return "AST_QUERY_LIST_DECL";
        case AST_RESULT_DECL: return "AST_RESULT_DECL";
        case AST_EXEC: return "AST_EXEC";
        case AST_IF: return "AST_IF";
        case AST_FOR: return "AST_FOR";
        case AST_ASSIGN: return "AST_ASSIGN";
        case AST_QUERY: return "AST_QUERY";
        case AST_QUERY_LIST: return "AST_QUERY_LIST";
        case AST_OR: return "AST_OR";
        case AST_JUXTAPOSITION: return "AST_JUXTAPOSITION";
        case AST_TERM: return "AST_TERM";
        case AST_DIRECTIVE: return "AST_DIRECTIVE";
        case AST_VALUE: return "AST_VALUE";
        case AST_PLUS: return "AST_PLUS";
        case AST_MINUS: return "AST_MINUS";
        case AST_STAR: return "AST_STAR";
        case AST_SET_PLUSPLUS: return "AST_SET_PLUSPLUS";
        case AST_SET_DIFF: return "AST_SET_DIFF";
        case AST_SET_INTER: return "AST_SET_INTER";
        case AST_EMPTY: return "AST_EMPTY";
        case AST_NOT_EMPTY: return "AST_NOT_EMPTY";
        case AST_URL_EXISTS: return "AST_URL_EXISTS";

        
        default: return "UNKNOWN";
    }
}

void print_ast(ASTNode* node, int indent) {
    if(!node) return;
    int i; // deklaracija promenljive van for petlje
    for(i = 0; i < indent; i++) printf("  ");
    printf("%s: %s\n", ast_type_name(node->type), node->value ? node->value : "-");
    for(i = 0; i < node->child_count; i++) {
        print_ast(node->children[i], indent+1);
    }
}
void free_ast(ASTNode* node) {
    if(!node) return;
    int i;  // deklaracija van for petlje
    for(i = 0; i < node->child_count; i++) {
        free_ast(node->children[i]);
    }
    free(node->children);
    if(node->value) free(node->value);
    free(node);
}




typedef enum { SYM_QUERY, SYM_RESULT, SYM_VAR, SYM_DIRECTIVE, SYM_UNKNOWN } SymbolType;

typedef struct {
    char* name;
    SymbolType type;
    char* value; // za direktive
} Symbol;

typedef struct {
    Symbol* symbols;
    int count;
} SymbolTable;

SymbolTable symtab = {NULL,0};

void add_symbol(const char* name, SymbolType type, const char* value) {
    int i;
    for(i=0;i<symtab.count;i++)
        if(strcmp(symtab.symbols[i].name, name)==0) return;
    symtab.symbols = realloc(symtab.symbols, sizeof(Symbol)*(symtab.count+1));
    symtab.symbols[symtab.count].name = strdup(name);
    symtab.symbols[symtab.count].type = type;
    symtab.symbols[symtab.count].value = value ? strdup(value) : NULL;
    symtab.count++;
}

void print_symbol_table() {
    printf("\n===== SYMBOL TABLE =====\n");
    printf("%-4s %-12s %-12s %s\n", "ID", "Name", "Type", "Value");
    printf("----------------------------------------\n");
    int i;
    for(i=0;i<symtab.count;i++){
        const char* t;
        switch(symtab.symbols[i].type){
            case SYM_QUERY: t="QUERY"; break;
            case SYM_RESULT: t="RESULT"; break;
            case SYM_VAR: t="VAR"; break;
            case SYM_DIRECTIVE: t="DIRECTIVE"; break;
            default: t="UNKNOWN"; break;
        }
        printf("%-4d %-12s %-12s %s\n", i+1,
               symtab.symbols[i].name,
               t,
               symtab.symbols[i].value ? symtab.symbols[i].value : "-");
    }
    printf("========================\n");
}

void free_symbol_table() {
    int i;
    for(i=0;i<symtab.count;i++){
        free(symtab.symbols[i].name);
        if(symtab.symbols[i].value) free(symtab.symbols[i].value);
    }
    free(symtab.symbols);
    symtab.symbols = NULL;
    symtab.count = 0;
}


void yyerror(const char *s);
int yylex(void);//poziva lekser da dobije sledeci token

void print_token(const char* name, const char* value) {//samo stampa
    if(value)
        printf("Parser token: %-15s Value: %s\n", name, value);
    else
        printf("Parser token: %s\n", name);
}

ASTNode* root;

%}

%union {
    char* str;
    struct ASTNode* node;
}

%token QUERY RESULT_OF_QUERY EXEC IF FOR BEGIN_T END_T IN EMPTY NOT_EMPTY URL_EXISTS
%token PLUS MINUS STAR PIPE PLUSPLUS MINUSMINUS STARSTAR
%token LT RT LBRACK RBRACK LPAREN RPAREN COMMA SEMICOLON EQUAL COLON
%token <str> WORD STRING

%type <node> program declarations declaration commands command assign_command condition query_list query terms term directive VALUE list_of_queries juxtaposition
%type <node> set_operator operator


%start program

%left PIPE
%left PLUS MINUS STAR
%left PLUSPLUS MINUSMINUS STARSTAR

%%

program
    :declarations commands
        {
            root = new_ast_node(AST_PROGRAM, NULL); //inicijalizacija root čvora
            add_child(root, $1);//dodavanje djece
            add_child(root, $2);
            $$ = root; //vraćamo root kao rezultat pravila
        }
    |declarations
        {
            root = new_ast_node(AST_PROGRAM, NULL);
            add_child(root, $1);
            $$ = root;
        }
    |commands
        {
            root = new_ast_node(AST_PROGRAM, NULL);
            add_child(root, $1);
            $$ = root;
        }
;



declarations
    : declaration
        {
            $$ = new_ast_node(AST_DECLARATIONS,NULL);
            add_child($$, $1);
        }
    | declarations declaration
        {
            ASTNode* node = new_ast_node(AST_DECLARATIONS,NULL);
            add_child(node, $1);   
            add_child(node, $2);
            $$ = node;
        }
    ;

declaration
    : QUERY WORD EQUAL query SEMICOLON
        {
            print_token("QUERY\n", $2);
            add_symbol($2, SYM_QUERY,NULL);
            $$ = new_ast_node(AST_QUERY_DECL, $2);
            add_child($$, $4);
        }
    | QUERY WORD EQUAL list_of_queries SEMICOLON
        { 
            print_token("QUERY_LIST\n", $2); 
            add_symbol($2, SYM_QUERY,NULL);
            $$ = new_ast_node(AST_QUERY_LIST_DECL, $2);
            add_child($$, $4);
        }
    | RESULT_OF_QUERY WORD SEMICOLON
        { 
            print_token("RESULT_OF_QUERY\n", $2); 
            add_symbol($2, SYM_QUERY,NULL);
            $$ = new_ast_node(AST_RESULT_DECL, $2);
        }
    ;

commands
    : command
        {
            $$ = new_ast_node(AST_COMMANDS,NULL);
            add_child($$, $1);
        }
    | commands command
        {
            ASTNode* node = new_ast_node(AST_COMMANDS,NULL);
            add_child(node, $1);  
            add_child(node, $2);
            $$ = node;
        }
    ;

command
    : EXEC WORD SEMICOLON
        { 
            print_token("EXEC\n", $2);
            add_symbol($2, SYM_VAR,NULL);
            $$ = new_ast_node(AST_EXEC,$2); 
        }
    | IF condition BEGIN_T commands END_T
        { 
            printf("IF\n"); 
            $$ = new_ast_node(AST_IF,NULL);
            add_child($$, $2);
            add_child($$, $4);
        }
    | FOR WORD IN list_of_queries BEGIN_T commands END_T
        { 
            print_token("FOR\n", $2);
            add_symbol($2, SYM_VAR,NULL);
            $$ = new_ast_node(AST_FOR,$2);
            add_child($$, $4);
            add_child($$, $6);
        }
    | assign_command SEMICOLON
        {
            $$ = $1;
        }
    | directive SEMICOLON
        {
            $$ = $1;
        }
    ;

assign_command
    : WORD EQUAL EXEC WORD
        { 
            print_token("Assign EXEC\n", $1); 
            add_symbol($1, SYM_VAR,NULL);
            add_symbol($4, SYM_VAR,NULL);
            $$ = new_ast_node(AST_ASSIGN,$1);
            add_child($$, new_ast_node(AST_EXEC, $4)); 
        }
    | WORD EQUAL WORD set_operator WORD
        { 
            print_token("Assign SET\n", $1);
            add_symbol($1, SYM_VAR,NULL);
            add_symbol($3, SYM_VAR,NULL);
            add_symbol($5, SYM_VAR,NULL);
            $$ = new_ast_node(AST_ASSIGN, $1);
            ASTNode* left = new_ast_node(AST_VALUE, $3); 
            ASTNode* right = new_ast_node(AST_VALUE, $5); 
            ASTNode* op = $4;                         
            add_child(op, left);
            add_child(op, right);
            add_child($$, op);
        }
    ;

condition
    : EMPTY LPAREN WORD RPAREN
        { 
            print_token("Condition EMPTY\n", $3); 
            add_symbol($3, SYM_VAR,NULL);
            $$ = new_ast_node(AST_EMPTY, $3);
        }
    | URL_EXISTS LPAREN WORD COMMA STRING RPAREN
        { 
            print_token("Condition URL_EXISTS\n", $3); 
            add_symbol($3, SYM_VAR,NULL);
            add_symbol($5, SYM_VAR,NULL);
            $$ = new_ast_node(AST_URL_EXISTS, $3);
            add_child($$, new_ast_node(AST_VALUE, $5));
        }
    | NOT_EMPTY LPAREN WORD RPAREN
        { 
            print_token("Condition NOT_EMPTY\n", $3);
            add_symbol($3, SYM_VAR,NULL);
            $$ = new_ast_node(AST_NOT_EMPTY,$3); 
        }
    ;

list_of_queries
    : LBRACK query_list RBRACK
        { 
            $$ = new_ast_node(AST_QUERY_LIST,NULL);
            add_child($$, $2);
        }
    ;

query_list
    : query
        {
           $$ = $1;
        }
    | query_list COMMA query
        { 
            if ($1->type != AST_QUERY_LIST) {
                ASTNode* list = new_ast_node(AST_QUERY_LIST, NULL);
                add_child(list, $1);
                add_child(list, $3);
                $$ = list;
            } else {
                add_child($1, $3);
                $$ = $1;
            }
        }
    ;

query
    : LT terms RT
        { 
            $$ = new_ast_node(AST_QUERY,NULL);
            add_child($$, $2);
        }
    | WORD
        {
            add_symbol($1, SYM_VAR,NULL);
            $$ = new_ast_node(AST_QUERY,NULL);
            add_child($$, new_ast_node(AST_VALUE,$1));
        }
;

terms
    : juxtaposition
        {
            $$ = $1;
        }
    | terms PIPE juxtaposition
        { 
            $$ = new_ast_node(AST_OR, NULL); 
            add_child($$, $1); 
            add_child($$, $3); 
        }
    ;

juxtaposition
    : term
        { $$ = $1; }
    | juxtaposition term
        {

            if ($1->type == AST_JUXTAPOSITION) {
                add_child($1, $2);
                $$ = $1;
            } else {
                ASTNode* node = new_ast_node(AST_JUXTAPOSITION, NULL);
                add_child(node, $1);
                add_child(node, $2);
                $$ = node;
            }
        }
;

term
    : directive
        { 
            $$ = $1; 
        }
    | operator term
        { 
             $$ = $1;
             add_child($$, $2);
        }
    | WORD
        { 
            $$ = new_ast_node(AST_TERM, $1); 
        }
    | STRING
        { 
            $$ = new_ast_node(AST_TERM, $1); 
        }
    ;

operator
    : PLUS
        { $$ = new_ast_node(AST_PLUS, NULL); }
    | MINUS
        { $$ = new_ast_node(AST_MINUS, NULL); }
    | STAR
        { $$ = new_ast_node(AST_STAR, NULL); }
;

set_operator
    : PLUSPLUS
        { $$ = new_ast_node(AST_SET_PLUSPLUS, NULL); }
    | MINUSMINUS
        { $$ = new_ast_node(AST_SET_DIFF, NULL); }
    | STARSTAR
        { $$ = new_ast_node(AST_SET_INTER, NULL); }
;
directive
    : WORD COLON VALUE
        { 
            print_token("Directive\n", $1); 
            add_symbol($1, SYM_DIRECTIVE,$3->value);
            $$ = new_ast_node(AST_DIRECTIVE, $1);
            add_child($$, $3); 
        }
    ;

VALUE
    : WORD
        { 
            $$ = new_ast_node(AST_VALUE, $1); 
        }
    | STRING
        {
             $$ = new_ast_node(AST_VALUE, $1); 
        }
    ;

%%

void yyerror(const char *s){
    fprintf(stderr, "GRESKA: %s\n", s);//za gresku
}


int main() {
    if(yyparse()==0){
        printf("KRAJ PARSERA\n");
        print_ast(root,0);
        print_symbol_table();
        free_ast(root);
        free_symbol_table();
    } else { printf("Parsiranje nije uradjeno.\n"); }
    return 0;
}
   