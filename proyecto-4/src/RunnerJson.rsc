module RunnerJson

import Exception;
import IO;
import List;
import Message;
import Node;
import ParseTree;
import String;
import lang::json::IO;
import Parser;
import Syntax;
import AST;
import Implode;
import TypeChecker;
import Interprete;

data Modulo = modulo(str tipo, str nombre, int linea, str detalle);

data Resultado = resultado(
  bool success = false,
  str \module = "",
  bool parseOk = false,
  bool typeCheckOk = false,
  bool semanticOk = false,
  list[str] typeErrors = [],
  list[str] semanticErrors = [],
  list[str] output = [],
  str error = "",
  str resumen = "",
  list[Modulo] modulos = []
);

list[str] prefijosDeExistencia = ["Undefined", "No definition", "No existe", "Reference to name"];

bool esDeExistencia(str mensaje) = any(p <- prefijosDeExistencia, startsWith(mensaje, p));

str conLinea(str mensaje, loc donde) =
  donde.begin? ? "Línea <donde.begin.line>: <trim(mensaje)>" : trim(mensaje);

str unaLinea(Tree arbol) = intercalate(" ", [trim(l) | l <- split("\n", "<arbol>"), trim(l) != ""]);

str encabezadoObjeto(ObjetoCreador objeto) =
  trim("<objeto.genericos> <objeto.constructor> <objeto.extiende>");

str firmaMetodo(MetodoExterno metodo) =
  "(<intercalate(", ", [unaLinea(p) | p <- metodo.parametros])>)<unaLinea(metodo.tipo)>";

list[Modulo] modulosDe(start[S] arbol) {
  list[Modulo] encontrados = [];
  for (Instruccion instruccion <- arbol.top.instrucciones) {
    int linea = instruccion.src.begin.line;
    if (/ObjetoCreador objeto := instruccion, objeto.src == instruccion.src) {
      encontrados += [modulo("objeto", "<objeto.nombre>", linea, encabezadoObjeto(objeto))];
    } else if (/MetodoExterno metodo := instruccion, metodo.src == instruccion.src) {
      encontrados += [modulo("método", "<metodo.nombre>.<metodo.ruta>", linea, firmaMetodo(metodo))];
    } else if (/MetodoPrincipal principal := instruccion, principal.src == instruccion.src) {
      encontrados += [modulo("main", "main", linea, "")];
    }
  }
  return encontrados;
}

str contar(int cantidad, str singular, str plural) = "<cantidad> <cantidad == 1 ? singular : plural>";

str resumenDe(start[S] arbol, list[Modulo] modulos) {
  int total = size([i | i <- arbol.top.instrucciones]);
  int objetos = size([m | m <- modulos, m.tipo == "objeto"]);
  int metodos = size([m | m <- modulos, m.tipo == "método"]);
  int principales = size([m | m <- modulos, m.tipo == "main"]);
  return intercalate(", ", [
    contar(objetos, "objeto", "objetos"),
    contar(metodos, "método externo", "métodos externos"),
    contar(principales, "main", "bloques main"),
    contar(total - size(modulos), "instrucción global", "instrucciones globales")
  ]);
}

list[str] lineasDe(str texto) {
  // `split` descarta las líneas vacías del final, así que se corta a mano.
  list[str] lineas = [];
  int inicio = 0;
  for (int salto <- sort(findAll(texto, "\n"))) {
    lineas += [substring(texto, inicio, salto)];
    inicio = salto + 1;
  }
  return inicio < size(texto) ? lineas + [substring(texto, inicio)] : lineas;
}

Resultado ejecutarPrograma(Resultado base, AstPrograma programa) {
  try {
    base.output = lineasDe(ejecutarAst(programa, false));
    base.success = true;
  } catch errorEjecucion(str mensaje): {
    base.output = lineasDe(salidaActual());
    base.error = "Error de ejecución: <mensaje>";
  }
  return base;
}

tuple[Resultado, value] analizar(loc archivo) {
  Resultado r = resultado(\module = archivo.file);
  start[S] arbol;
  try {
    arbol = parsearArchivo(archivo);
  } catch ParseError(loc donde): {
    r.error = "ParseError(<donde>)\nError de sintaxis en la línea <donde.begin.line>, columna <donde.begin.column>";
    return <r, "">;
  } catch Ambiguity(loc donde, str noTerminal, str fragmento): {
    r.error = "Ambiguity(<donde>, \"<noTerminal>\")\nEl programa es ambiguo en: <fragmento>";
    return <r, "">;
  }

  r.parseOk = true;
  r.modulos = modulosDe(arbol);
  r.resumen = resumenDe(arbol, r.modulos);
  try {
    AstPrograma programa = construirAst(arbol);
    return <verificarYEjecutar(r, arbol, programa), programa>;
  } catch value problema: {
    r.error = "Error de Rascal: <problema>";
    return <r, "">;
  }
}

Resultado verificarYEjecutar(Resultado r, start[S] arbol, AstPrograma programa) {
  list[Message] errores = sort([m | m <- modeloDeTipos(arbol).messages, m is error], bool(Message a, Message b) {
    return a.at.offset < b.at.offset;
  });
  r.semanticErrors = dup([conLinea(m.msg, m.at) | m <- errores, esDeExistencia(m.msg)]);
  r.typeErrors = dup([conLinea(m.msg, m.at) | m <- errores, !esDeExistencia(m.msg)]);
  r.semanticOk = isEmpty(r.semanticErrors);
  r.typeCheckOk = isEmpty(r.typeErrors);

  return isEmpty(errores) ? ejecutarPrograma(r, programa) : r;
}

AstPrograma sinOrigen(AstPrograma programa) = visit(programa) {
  case node n => unset(n)
};

void escribirJson(loc destino, Resultado r, value ast) {
  map[str, value] documento = (
    "success": r.success,
    "module": r.\module,
    "parseOk": r.parseOk,
    "typeCheckOk": r.typeCheckOk,
    "semanticOk": r.semanticOk,
    "typeErrors": r.typeErrors,
    "semanticErrors": r.semanticErrors,
    "output": r.output,
    "error": r.error,
    "resumen": r.resumen,
    "modulos": [("tipo": m.tipo, "nombre": m.nombre, "linea": m.linea, "detalle": m.detalle) | m <- r.modulos]
  );
  if (AstPrograma programa := ast) documento["ast"] = sinOrigen(programa);
  writeJSON(destino, documento, explicitConstructorNames = true, indent = 2);
}

void exportar(loc archivo, loc destino) {
  try {
    <r, ast> = analizar(archivo);
    escribirJson(destino, r, ast);
  } catch value problema: {
    escribirJson(destino, resultado(\module = archivo.file, error = "Error de Rascal: <problema>"), "");
  }
}

void main(list[str] argumentos) {
  if (size(argumentos) != 2) {
    println("Uso: RunnerJson \<programa.ol\> \<salida.json\>");
    return;
  }
  exportar(ubicacion(argumentos[0]), ubicacion(argumentos[1]));
}
