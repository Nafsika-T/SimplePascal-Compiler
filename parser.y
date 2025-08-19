

%{
	#include <stdio.h>
	#include <stdlib.h>
	#include <stdbool.h>
	extern FILE *yyin;
	extern int yylex();
	extern int yyparse();
	extern int fromHash();

%}

	%union{
		int intNumber;
		float floatNumber;
		bool booleanVar;
		char charVar;
		char* stringVar;
	}


%token T_PROGRAM 
%token T_CONST  
%token T_TYPE
%token T_ARRAY
%token T_SET
%token T_OF
%token T_RECORD
%token T_VAR
%token T_FORWARD
%token T_FUNCTION
%token T_PROCEDURE
%token T_INTEGER
%token T_REAL
%token T_BOOLEAN
%token T_CHAR
%token T_BEGIN
%token T_END
%token T_IF
%token T_THEN
%token T_ELSE
%token T_WHILE
%token T_DO
%token T_FOR
%token T_DOWNTO
%token T_TO
%token T_WITH
%token T_READ
%token T_WRITE

%left T_RELOP
%left T_ADDOP
%left T_OROP
%left T_MULDIVANDOP
%right T_NOTOP
%left T_INOP

%left T_LPAREN
%left T_RPAREN
%token T_SEMI
%left T_DOT
%left T_COMMA
%right T_EQU
%token T_COLON
%left T_LBRACK
%left T_RBRACK
%right T_ASSIGN
%token T_DOTDOT

%token <stringVar>T_ID
%token <intNumber> T_ICONST
%token <floatNumber> T_RCONST
%token <charVar> T_CCONST
%token <stringVar> T_STRING
%token <booleanVar> T_BCONST

%token T_EOF   0


%%

program: 		header declarations subprograms comp_statement T_DOT
				;
header: 		T_PROGRAM T_ID T_SEMI 
				;
declarations: 	constdefs typedefs vardefs
				;
constdefs: 		T_CONST constant_defs T_SEMI
				| /* empty */
				;
constant_defs:  constant_defs T_SEMI T_ID T_EQU expression	
             	| T_ID T_EQU expression
				;
expression: 	expression T_RELOP expression
			 	| expression T_EQU expression 
			 	| expression T_INOP expression 
			 	| expression T_OROP expression 
			 	| expression T_ADDOP expression 
			 	| expression T_MULDIVANDOP expression
			 	| T_ADDOP expression 
			 	| T_NOTOP expression 
				| variable 
				| T_ID T_LPAREN expressions T_RPAREN 
				| constant 
				| T_LPAREN expression T_RPAREN 
				| setexpression
				;
variable:     	T_ID 
				| variable T_DOT T_ID 
				| variable T_LBRACK expressions T_RBRACK
				;
expressions:	expressions T_COMMA expression 
				| expression
				;
constant: 		T_ICONST 
				| T_RCONST 
				| T_BCONST 
				| T_CCONST
				;
setexpression:	T_LBRACK elexpressions T_RBRACK 
				| T_LBRACK T_RBRACK
				;
elexpressions:	elexpressions T_COMMA elexpression 
				| elexpression
				;
elexpression: 	expression T_DOTDOT expression 
				| expression
typedefs: 	  	T_TYPE type_defs T_SEMI 
				| /* empty */
				;
type_defs: 	  	type_defs T_SEMI T_ID T_EQU type_def | T_ID T_EQU type_def
				;
type_def: 	  	T_ARRAY T_LBRACK dims T_RBRACK T_OF typename 
				| T_SET T_OF typename 
				| T_RECORD fields T_END 
				| T_LPAREN identifiers T_RPAREN 
				| limit T_DOTDOT limit
				;
dims: 		    dims T_COMMA limits 
				| limits
				;
limits: 		limit T_DOTDOT limit 
				| T_ID
				;
limit: 			T_ADDOP T_ICONST 
				| T_ADDOP T_ID 
				| T_ICONST 
				| T_CCONST 
				| T_BCONST 
				| T_ID
				;
typename: 		standard_type 
				| T_ID
				;
standard_type: 	T_INTEGER | T_REAL | T_BOOLEAN | T_CHAR
				;
fields: 		fields T_SEMI field 
				| field
				;
field: 			identifiers T_COLON typename
				;
identifiers: 	identifiers T_COMMA T_ID 
				| T_ID
				;
vardefs: 		T_VAR variable_defs T_SEMI 
				| /* empty */
				;
variable_defs: 	variable_defs T_SEMI identifiers T_COLON typename
				| identifiers T_COLON typename
				;
subprograms:	 subprograms subprogram T_SEMI 
				| /* empty */
				;
subprogram: 	sub_header T_SEMI T_FORWARD
				| sub_header T_SEMI declarations subprograms comp_statement
				;
sub_header: 	T_FUNCTION T_ID formal_parameters T_COLON standard_type 
				| T_PROCEDURE T_ID formal_parameters 
				| T_FUNCTION T_ID
				;
formal_parameters: T_LPAREN parameter_list T_RPAREN 
				| /* empty */
				;
parameter_list: parameter_list T_SEMI pass identifiers T_COLON typename 
				| pass identifiers T_COLON typename
				;
pass: 			T_VAR
				| /* empty */
				;
comp_statement: T_BEGIN statements T_END
				;
statements: 	statements T_SEMI statement 
				| statement
				;
statement: 		assignment
				| if_statement
				| while_statement 
				| for_statement 
				| with_statement 
				| subprogram_call 
				| io_statement 
				| comp_statement 
				| /* empty */
				;
assignment: 	variable T_ASSIGN expression 
				| variable T_ASSIGN T_STRING
				;
if_statement:	T_IF expression T_THEN statement if_tail
				;
if_tail: 		T_ELSE statement 
				| /* empty */ 
				;
while_statement: T_WHILE expression T_DO statement
				;
for_statement: 	T_FOR T_ID T_ASSIGN iter_space T_DO statement
				;
iter_space: 	expression T_TO expression 
				| expression T_DOWNTO expression
				;
with_statement: T_WITH variable T_DO statement
				;
subprogram_call: T_ID
				| T_ID T_LPAREN expressions T_RPAREN
				;
io_statement: 	T_READ T_LPAREN read_list T_RPAREN 
				| T_WRITE T_LPAREN write_list T_RPAREN
				;
read_list: 		read_list T_COMMA read_item 
				| read_item
				;
read_item: 		variable
				;
write_list: 	write_list T_COMMA write_item 
				| write_item
				;
write_item: 	expression 
				| T_STRING
				;


%%

void yyerror (const char * msg)
{
  fprintf(stderr, "%s\n", msg);
  exit(1);
}

int main(int argc, char* argv[])
{
	int token;
	
	fromHash();
	if (argc > 1)
	{
		yyin = fopen(argv[1], "r");
		if (yyin = NULL)
		{
			perror("error opening file");
			return -1;
		}
	}
	yyparse();
	
	fclose(yyin);
	//hashtbl_destroy(hashtbl);
	return 0;
}