module Checker

import Syntax;
import ParseTree;
import IO;

extend analysis::typepal::TypePal;

data AType
  = intType()
  | boolType()
  | charType()
  | stringType()
  | spaceType(str name);

data IdRole
  = spaceId()
  | variableId()
  | operatorId();

void collect(current: (Module) `defmodule <ID _> <Import* _> <Declaration* decls> end`, Collector c) {
  c.enterScope(current);
  collect(decls, c);
  c.leaveScope(current);
}

void collect(current: (Declaration) `<RuleDecl rd>`, Collector c) {
  collect(rd, c);
}

void collect(current: (Declaration) `<OperatorDecl od>`, Collector c) {
  collect(od, c);
}

void collect(current: (Declaration) `<ExpressionDecl ed>`, Collector c) {
  collect(ed, c);
}

void collect(current: (Declaration) `<SpaceDecl sd>`, Collector c) {
  collect(sd, c);
}

void collect(current: (Declaration) `<VarDecl vd>`, Collector c) {
  collect(vd, c);
}

void collect(current: (SpaceDecl) `defspace <ID name> end`, Collector c) {
  c.define("<name>", spaceId(), current, defType(spaceType("<name>")));
}

void collect(current: (SpaceDecl) `defspace <ID name> \< <ID parent> end`, Collector c) {
  c.define("<name>", spaceId(), current, defType(spaceType("<name>")));
  c.use(parent, {spaceId()});
}

void collect(current: (VarDecl) `defvar <{VarBinding ","}+ bindings> end`, Collector c) {
  collect(bindings, c);
}

void collect(current: (VarBinding) `<ID name> : <ID spaceRef>`, Collector c) {
  c.define("<name>", variableId(), current, defType(spaceType("<spaceRef>")));
  c.use(spaceRef, {spaceId()});
}

void collect(current: (VarBinding) `<ID name> : Int = <IntLit _>`, Collector c) {
  c.define("<name>", variableId(), current, defType(intType()));
}

void collect(current: (VarBinding) `<ID name> : Bool = <BoolLit _>`, Collector c) {
  c.define("<name>", variableId(), current, defType(boolType()));
}

void collect(current: (VarBinding) `<ID name> : Char = <CharLit _>`, Collector c) {
  c.define("<name>", variableId(), current, defType(charType()));
}

void collect(current: (VarBinding) `<ID name> : String = <StringLit _>`, Collector c) {
  c.define("<name>", variableId(), current, defType(stringType()));
}

void collect(current: (OperatorDecl) `defoperator <ID name> : <OperatorType _> end`, Collector c) {
  c.define("<name>", operatorId(), current, defType(spaceType("operator")));
}

void collect(current: (OperatorDecl) `defoperator <ID name> : <OperatorType _> <Attributes _> end`, Collector c) {
  c.define("<name>", operatorId(), current, defType(spaceType("operator")));
}

void collect(current: (RuleDecl) `defrule <OperatorApplication lhs> -\> <OperatorApplication rhs> end`, Collector c) {
  collect(lhs, c);
  collect(rhs, c);
}

void collect(current: (OperatorApplication) `( <ID op> <Expression+ args> )`, Collector c) {
  c.use(op, {operatorId()});
  collect(args, c);
}

void collect(current: (ExpressionDecl) `defexpression <Expression expr> end`, Collector c) {
  collect(expr, c);
}

void collect(current: (ExpressionDecl) `defexpression <Expression expr> <Attributes _> end`, Collector c) {
  collect(expr, c);
}

void collect(current: (Expression) `<Expression lhs> <InfixOperator _> <Expression rhs>`, Collector c) {
  collect(lhs, c);
  collect(rhs, c);
}

void collect(current: (Expression) `<Primary p>`, Collector c) {
  collect(p, c);
}

void collect(current: (Primary) `<ID name>`, Collector c) {
  c.use(name, {variableId()});
}

void collect(current: (Primary) `<Literal _>`, Collector c) { }

// Primary: OperatorApplication
void collect(current: (Primary) `<OperatorApplication app>`, Collector c) {
  collect(app, c);
}

// Primary: QuantifiedExpression
void collect(current: (Primary) `<QuantifiedExpression qe>`, Collector c) {
  collect(qe, c);
}


void collect(current: (QuantifiedExpression) `forall <ID var> in <ID domain> . <Expression body>`, Collector c) {
  c.enterScope(current);
  c.define("<var>", variableId(), current, defType(spaceType("<domain>")));
  c.use(domain, {spaceId()});
  collect(body, c);
  c.leaveScope(current);
}

void collect(current: (QuantifiedExpression) `exists <ID var> in <ID domain> . <Expression body>`, Collector c) {
  c.enterScope(current);
  c.define("<var>", variableId(), current, defType(spaceType("<domain>")));
  c.use(domain, {spaceId()});
  collect(body, c);
  c.leaveScope(current);
}

void check(loc file) {
  pt = parse(#start[Module], file).top;
  model = collectAndSolve(pt, config = tconfig());
  msgs = model.messages;
  if (isEmpty(msgs))
    println("OK: no type errors found");
  else
    for (msg <- msgs)
      println("ERROR: <msg>");
}
