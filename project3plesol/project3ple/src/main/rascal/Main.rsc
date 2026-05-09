module Main

import load;
import AST;
import IO;
import Map;

// ── PRETTY PRINT ──────────────────────────────────────────────────────────────
void main() {
  loc file = |project://project3ple/instance/spec1.veri|;
  Module m = load(file);
  switch (m) {
    case verilangModule(str name, list[Import] imports, list[Declaration] decls): {
      println("=== Module: <name> ===\n");
      for (importDecl(str modName) <- imports)
        println("  using <modName>");
      println("");
      for (Declaration d <- decls) {
        switch (d) {
          case spaceD(spaceDecl(str sname, [])):
            println("Space: <sname>");
          case spaceD(spaceDecl(str sname, list[str] parents)):
            println("Space: <sname> extends <parents[0]>");
          case varD(varDecl(list[VarBinding] bindings)): {
            println("Variables:");
            for (VarBinding b <- bindings) {
              switch (b) {
                case varBinding(str vn, str st):
                  println("  <vn> : <st>");
                case varBindingTyped(str vn, Type t, Literal lit):
                  println("  <vn> : <t> = <lit>");
              }
            }
          }
          case operatorD(operatorDecl(str oname, OperatorType ot, _)):
            println("Operator: <oname> : <printOpType(ot)>");
          case expressionD(expressionDecl(Expression e, _)):
            println("Expression: <printExpr(e)>");
          case ruleD(ruleDecl(OperatorApplication lhs, OperatorApplication rhs)):
            println("Rule: <printOpApp(lhs)> -\> <printOpApp(rhs)>");
        }
      }
    }
  }
}

str printTypeOrID(typeAnnotation(Type t)) = "<t>";
str printTypeOrID(typeId(str n))          = n;

str printOpType(operatorType(TypeOrID first, list[ArrowTypeOrID] rest)) {
  str sig = printTypeOrID(first);
  for (arrowId(TypeOrID t) <- rest)
    sig += " -\> <printTypeOrID(t)>";
  return sig;
}

str printOpApp(operatorApp(str op, list[Expression] exprs)) {
  str result = "(" + op;
  for (Expression e <- exprs)
    result += " <printExpr(e)>";
  return result + ")";
}

str printExpr(expr(Primary p))                                        = printPrimary(p);
str printExpr(infix(Expression l, InfixOperator op, Expression r))   = "<printExpr(l)> <printInfixOp(op)> <printExpr(r)>";

str printPrimary(primaryId(str n))                    = n;
str printPrimary(primaryLit(Literal lit))             = printLit(lit);
str printPrimary(primaryApp(OperatorApplication app)) = printOpApp(app);
str printPrimary(primaryQuant(QuantifiedExpression _)) = "...quant...";

str printLit(litInt(int v))    = "<v>";
str printLit(litBool(bool v))  = "<v>";
str printLit(litChar(str v))   = v;
str printLit(litString(str v)) = v;

str printInfixOp(infixPlus())    = "+";
str printInfixOp(infixMinus())   = "-";
str printInfixOp(infixMul())     = "*";
str printInfixOp(infixDiv())     = "/";
str printInfixOp(infixMod())     = "%";
str printInfixOp(infixLt())      = "\<";
str printInfixOp(infixGt())      = "\>";
str printInfixOp(infixLeq())     = "\<=";
str printInfixOp(infixGeq())     = "\>=";
str printInfixOp(infixNeq())     = "\<\>";
str printInfixOp(infixEq())      = "=";
str printInfixOp(infixAnd())     = "and";
str printInfixOp(infixOr())      = "or";
str printInfixOp(infixNeg())     = "neg";
str printInfixOp(infixArrow())   = "-\>";
str printInfixOp(infixIn())      = "in";
str printInfixOp(infixEquiv())   = "≡";
str printInfixOp(infixDArrow())  = "=\>";
str printInfixOp(infixDot())     = ".";
str printInfixOp(infixId(str n)) = n;

// ── EVALUADOR ─────────────────────────────────────────────────────────────────
// Construye el entorno inicial solo de variables con valor literal concreto
map[str, value] buildEnv(list[Declaration] decls) {
  map[str, value] env = ();
  for (Declaration d <- decls) {
    if (varD(varDecl(list[VarBinding] bindings)) := d) {
      for (VarBinding b <- bindings) {
        switch (b) {
          case varBindingTyped(str vn, typeInt(),    litInt(int v)):    env[vn] = v;
          case varBindingTyped(str vn, typeBool(),   litBool(bool v)):  env[vn] = v;
          case varBindingTyped(str vn, typeChar(),   litChar(str v)):   env[vn] = v;
          case varBindingTyped(str vn, typeString(), litString(str v)): env[vn] = v;
        }
      }
    }
  }
  return env;
}

value evalExpr(expr(Primary p), map[str, value] env) = evalPrimary(p, env);

value evalExpr(infix(Expression l, InfixOperator op, Expression r), map[str, value] env) {
  value lv = evalExpr(l, env);
  value rv = evalExpr(r, env);
  switch (op) {
    case infixPlus():  if (int a := lv, int b := rv) return a + b;
    case infixMinus(): if (int a := lv, int b := rv) return a - b;
    case infixMul():   if (int a := lv, int b := rv) return a * b;
    case infixDiv():   if (int a := lv, int b := rv) return a / b;
    case infixMod():   if (int a := lv, int b := rv) return a % b;
    case infixLt():    if (int a := lv, int b := rv) return a < b;
    case infixGt():    if (int a := lv, int b := rv) return a > b;
    case infixLeq():   if (int a := lv, int b := rv) return a <= b;
    case infixGeq():   if (int a := lv, int b := rv) return a >= b;
    case infixEq():    return lv == rv;
    case infixAnd():   if (bool a := lv, bool b := rv) return a && b;
    case infixOr():    if (bool a := lv, bool b := rv) return a || b;
    default: return "no-eval: <printInfixOp(op)>";
  }
  return "eval-error";
}

value evalPrimary(primaryId(str name), map[str, value] env) {
  if (name in env) return env[name];
  return "unbound:<name>";
}
value evalPrimary(primaryLit(litInt(int v)),    map[str, value] _) = v;
value evalPrimary(primaryLit(litBool(bool v)),  map[str, value] _) = v;
value evalPrimary(primaryLit(litChar(str v)),   map[str, value] _) = v;
value evalPrimary(primaryLit(litString(str v)), map[str, value] _) = v;
value evalPrimary(primaryApp(OperatorApplication _), map[str, value] _) = "operator-app";
value evalPrimary(primaryQuant(QuantifiedExpression _), map[str, value] _) = "quantified";

// Función principal para ejecutar el programa y mostrar resultados
void run(loc file) {
  Module m = load(file);
  if (verilangModule(str name, _, list[Declaration] decls) := m) {
    println("=== Running module: <name> ===\n");
    map[str, value] env = buildEnv(decls);
    if (!isEmpty(env)) {
      println("Variable values:");
      for (str vn <- env)
        println("  <vn> = <env[vn]>");
      println("");
    }
    println("Evaluating expressions:");
    bool found = false;
    for (Declaration d <- decls) {
      if (expressionD(expressionDecl(Expression e, _)) := d) {
        value result = evalExpr(e, env);
        println("  <printExpr(e)> = <result>");
        found = true;
      }
    }
    if (!found) println("  (no defexpression found in this module)");
  }
}