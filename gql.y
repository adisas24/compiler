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
    AST_OPERATOR,
    AST_SET_OPERATOR,
    AST_DIRECTIVE,
    AST_VALUE,
    AST_CONDITION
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
        case AST_SET_OPERATOR: return "AST_SET_OPERATOR";
        case AST_CONDITION: return "AST_CONDITION";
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

%start program

%left PIPE
%left PLUS MINUS STAR

%%

program
    :declarations commands
        {
            root = new_ast_node(AST_PROGRAM, NULL); // Inicijalizacija root čvora
            add_child(root, $1);
            add_child(root, $2);
            $$ = root; // vraćamo root kao rezultat pravila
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
            add_child($1, $2);
            $$ = $1;
        }
    ;

declaration
    : QUERY WORD EQUAL query SEMICOLON
        {
            print_token("QUERY", $2);
            $$ = new_ast_node(AST_QUERY_DECL, $2);
            add_child($$, $4);
        }
    | QUERY WORD EQUAL list_of_queries SEMICOLON
        { 
            print_token("QUERY_LIST", $2); 
            $$ = new_ast_node(AST_QUERY_DECL, $2);
            add_child($$, $4);
        }
    | RESULT_OF_QUERY WORD SEMICOLON
        { 
            print_token("RESULT_OF_QUERY", $2); 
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
            add_child($1, $2);
            $$ = $1;
        }
    ;

command
    : EXEC WORD SEMICOLON
        { 
            print_token("EXEC", $2);
            $$ = new_ast_node(AST_EXEC,$2); 
        }
    | IF condition BEGIN_T commands END_T
        { 
            printf("IF"); 
            $$ = new_ast_node(AST_IF,NULL);
            add_child($$, $2);
            add_child($$, $4);
        }
    | FOR WORD IN list_of_queries BEGIN_T commands END_T
        { 
            print_token("FOR", $2); 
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
            print_token("Assign EXEC", $1); 
            $$ = new_ast_node(AST_ASSIGN,$1);
            add_child($$, new_ast_node(AST_EXEC, $4)); 
        }
    | WORD EQUAL WORD set_operator WORD
        { 
            print_token("Assign SET", $1); 
            $$ = new_ast_node(AST_ASSIGN,$1);
            add_child($$, new_ast_node(AST_VALUE, $3));
            add_child($$, new_ast_node(AST_VALUE, $5)); 
        }
    ;

condition
    : EMPTY LPAREN WORD RPAREN
        { 
            print_token("Condition EMPTY", $3); 
            $$ = new_ast_node(AST_VALUE, $3);
        }
    | URL_EXISTS LPAREN WORD COMMA STRING RPAREN
        { 
            print_token("Condition URL_EXISTS", $3); 
            $$ = new_ast_node(AST_VALUE, $3);
            add_child($$, new_ast_node(AST_VALUE, $5));
        }
    | NOT_EMPTY LPAREN WORD RPAREN
        { 
            print_token("Condition NOT_EMPTY", $3);
            $$ = new_ast_node(AST_VALUE,$3); 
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
           //$$ = new_ast_node(AST_QUERY_LIST,NULL);
           // add_child($$, $1);
           $$ = $1;
        }
    | query_list COMMA query
        { 
            $$ = $1; 
            add_child($1, $3);
        }
    ;

query
    : LT terms RT
        { 
            printf("Query");
            $$ = new_ast_node(AST_QUERY,NULL);
            add_child($$, $2);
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
    : term { $$ = $1; }
    | juxtaposition term { 
        $$ = new_ast_node(AST_JUXTAPOSITION, NULL); 
        add_child($$, $1); 
        add_child($$, $2); 
    }
    ;

term
    : directive
        { 
            $$ = $1; 
        }
    | operator term
        { 
            $$ = new_ast_node(AST_TERM,NULL); 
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
        { 
            print_token("Directive", $1); 
            $$ = new_ast_node(AST_DIRECTIVE, $1);
            add_child($$, $3); 
        }
    ;

VALUE
    : WORD
        { $$ = new_ast_node(AST_VALUE, $1); }
    | STRING
        { $$ = new_ast_node(AST_VALUE, $1); }
    ;

%%

void yyerror(const char *s){
    fprintf(stderr, "Parse error: %s\n", s);
}


int main() {
    if(yyparse()==0){
        printf("Parsing finished!\n");
        print_ast(root,0);
        free_ast(root);
    } else {
        printf("Parsing failed.\n");
    }
    return 0;
}
