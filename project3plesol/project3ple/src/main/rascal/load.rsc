module load

import Syntax;
import AST;
import ParseTree;

Module load(loc file) {
    return implode(#Module, parse(#start[Module], file).top);
}