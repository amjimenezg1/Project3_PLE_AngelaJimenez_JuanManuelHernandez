module Syntax

// Layout: whitespace and comments
layout Layout = WhitespaceAndComment* !>> [\ \t\n\r#];
lexical WhitespaceAndComment
  = [\ \t\n\r]
  | @category="Comment" "#" ![\n]* $;

// START SYMBOL
start syntax Module
  = verilangModule: 'defmodule' ID name Import* imports Declaration* decls 'end';

// IMPORTS
syntax Import
  = importDecl: 'using' ID moduleName;

// DECLARATIONS
syntax Declaration
  = ruleD:       RuleDecl
  | operatorD:   OperatorDecl
  | expressionD: ExpressionDecl
  | spaceD:      SpaceDecl
  | varD:        VarDecl;

// RULES
syntax RuleDecl
  = ruleDecl: 'defrule' OperatorApplication '-\>' OperatorApplication 'end';

syntax OperatorApplication
  = operatorApp: '(' ID op Expression+ args ')';

// EXPRESSIONS
syntax Expression
  = expr:   Primary
  | infix:  Expression InfixOperator Expression;

syntax Primary
  = primaryId:    ID
  | primaryLit:   Literal
  | primaryApp:   OperatorApplication
  | primaryQuant: QuantifiedExpression;

// Literals with types
syntax Literal
  = litInt:    IntLit
  | litBool:   BoolLit
  | litChar:   CharLit
  | litString: StringLit;

lexical IntLit    = [0-9]+;
lexical BoolLit   = "true" | "false";
lexical CharLit   = "\'" ![\'] "\'";
lexical StringLit = "\"" ![\"]* "\"";

syntax InfixOperator
  = infixId:     ID
  | infixMul:    '*'
  | infixDiv:    '/'
  | infixMinus:  '-'
  | infixPlus:   '+'
  | infixPow:    '**'
  | infixMod:    '%'
  | infixLt:     '\<'
  | infixGt:     '\>'
  | infixLeq:    '\<='
  | infixGeq:    '\>='
  | infixNeq:    '\<\>'
  | infixEq:     '='
  | infixAnd:    'and'
  | infixOr:     'or'
  | infixNeg:    'neg'
  | infixArrow:  '-\>'
  | infixIn:     'in'
  | infixEquiv:  '≡'
  | infixDArrow: '=\>'
  | infixDot:    '.';

syntax QuantifiedExpression
  = forallExpr: 'forall' ID var 'in' ID domain '.' Expression body
  | existsExpr: 'exists' ID var 'in' ID domain '.' Expression body;

// OPERATORS
syntax OperatorDecl
  = operatorDecl: 'defoperator' ID name ':' OperatorType opType Attributes? attrs 'end';

syntax OperatorType
  = operatorType: TypeOrID first ArrowTypeOrID* rest;

syntax TypeOrID
  = typeAnnotation: Type
  | typeId: ID;

syntax ArrowTypeOrID
  = arrowId: '-\>' TypeOrID target;

// Type annotations
syntax Type
  = typeInt:    'Int'
  | typeBool:   'Bool'
  | typeChar:   'Char'
  | typeString: 'String';

// ATTRIBUTES
syntax Attributes
  = attributes: '[' Attribute+ attrList ']';

syntax Attribute
  = attrSimple: ID
  | attrPair:   ID ':' AttrValue;

syntax AttrValue
  = attrValId:   ID
  | attrValBool: BoolLit
  | attrValInt:  IntLit;

// EXPRESSION, SPACE, AND VAR DECLARATIONS
syntax ExpressionDecl
  = expressionDecl: 'defexpression' Expression expr Attributes? attrs 'end';

syntax SpaceDecl
  = spaceDecl: 'defspace' ID name ('\<' ID parent)? 'end';

syntax VarDecl
  = varDecl: 'defvar' {VarBinding ","}+ bindings 'end';

syntax VarBinding
  = varBinding:      ID varName ':' ID spaceType
  | varBindingTyped: ID varName ':' Type literalType '=' Literal litVal;

// TOKENS
lexical ID = ([a-zA-Z][a-zA-Z0-9\-]* !>> [a-zA-Z0-9\-]) \ Reserved;

keyword Reserved
  = 'defmodule' | 'using'      | 'defspace'    | 'defrule'
  | 'defvar'    | 'end'        | 'defoperator' | 'defexpression'
  | 'forall'    | 'exists'     | 'and'         | 'or'
  | 'neg'       | 'in'         | 'Int'         | 'Bool'
  | 'Char'      | 'String'     | 'true'        | 'false';