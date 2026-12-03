module Syntax

import Cadenas;

layout Layout = EspacioOComentario* !>> [\ \t\n\r] !>> "//";

lexical EspacioOComentario
  = [\ \t\n\r]
  | @category="Comment" "//" ![\n]* $
  ;

keyword Reservada
  = "object" | "extends" | "method" | "val" | "var" | "new" | "override"
  | "if" | "then" | "else" | "for" | "in" | "to" | "true" | "false"
  | "and" | "or" | "neg"
  ;

lexical Identificador = ([a-zA-Z0-9] !<< [a-zA-Z] [a-zA-Z0-9]* !>> [a-zA-Z0-9]) \ Reservada;

lexical NombreObjeto = @category="Type" Identificador;

lexical Entero = @category="Constant" EnteroTexto;
lexical EnteroTexto = [a-zA-Z0-9] !<< [0-9]+ !>> [0-9];

lexical Decimal = @category="Constant" DecimalTexto;
lexical DecimalTexto = [a-zA-Z0-9] !<< [0-9]+ "." [0-9]+ !>> [0-9];

lexical Booleano = @category="Constant" BooleanoTexto;
lexical BooleanoTexto = [a-zA-Z0-9] !<< ("true" | "false") !>> [a-zA-Z0-9];

syntax Interpolacion = "${" Expresion e "}";

start syntax S = programa: Instruccion* instrucciones;

syntax Instruccion
  = ObjetoCreador
  | VariableDeclaracion
  | VariableAsignacion
  | MetodoPrincipal
  | MetodoExterno
  | MetodoOverride
  | Ciclo
  | instruccionExpresion: Expresion!igual!conjuncion!disyuncion e
  | instruccionExpresion: SentenciaLogica e
  ;

// `a and b` o `x > 0 or ok` como instrucción (por ejemplo, el valor de un método).
// El primer operando no puede ser una igualdad suelta: `x = a and b` es una asignación.
syntax SentenciaLogica
  = conjuncion: Expresion!igual!conjuncion!disyuncion!condicional!condicionalBloque!lambda!lambdaBloque izq "and" Expresion!conjuncion!disyuncion!condicional!condicionalBloque!lambda!lambdaBloque der
  | conjuncion: SentenciaLogica!disyuncion izq "and" Expresion!conjuncion!disyuncion!condicional!condicionalBloque!lambda!lambdaBloque der
  | disyuncion: Expresion!igual!conjuncion!disyuncion!condicional!condicionalBloque!lambda!lambdaBloque izq "or" Expresion!disyuncion!condicional!condicionalBloque!lambda!lambdaBloque der
  | disyuncion: SentenciaLogica izq "or" Expresion!disyuncion!condicional!condicionalBloque!lambda!lambdaBloque der
  ;

syntax ObjetoCreador
  = objetoCreador: "object" NombreObjeto nombre ParametrosDefinicion? genericos Constructor? constructor Extiende? extiende
  ;

syntax Objeto
  = objeto: NombreObjeto nombre ParametrosUso? parametros
  | tipoFuncion: "(" {Objeto ","}* parametros ")" "-\>" Objeto resultado
  ;
syntax Extiende = "extends" Objeto ob;

syntax ParametrosDefinicion = "[" {ParametroDefinicion ","}+ parametros "]";

syntax ParametroDefinicion
  = covariante: "+" NombreObjeto nombre
  | contravariante: "-" NombreObjeto nombre
  | invariante: NombreObjeto nombre
  ;

syntax ParametrosUso = "[" {Objeto ","}+ objetos "]";

syntax Constructor = "(" {ParametroConstructor ","}+ parametros ")";

syntax ParametroConstructor
  = parametroVal: "val" Identificador nombre AnotacionTipo tipo
  | parametroVar: "var" Identificador nombre AnotacionTipo tipo
  ;

syntax AnotacionTipo = ":" Objeto ob;

syntax VariableDeclaracion
  = valDeclaracion: "val" Identificador nombre AnotacionTipo? tipo Inicializacion? valor
  | varDeclaracion: "var" Identificador nombre AnotacionTipo? tipo Inicializacion? valor
  ;

syntax Inicializacion = "=" Expresion valor;

syntax VariableAsignacion = variableAsignacion: RutaOVariable destino "=" Expresion valor;

syntax MetodoPrincipal = metodoPrincipal: "method" "main" Bloque b;

syntax MetodoExterno
  = metodoExterno: NombreObjeto nombre "." {Identificador "."}+ ruta "=" "method" "(" {ParametroMetodo ","}* parametros ")" AnotacionTipo? tipo CuerpoMetodo? cuerpo
  ;

syntax CuerpoMetodo
  = "=" Bloque b
  | Bloque b
  ;

syntax MetodoOverride
  = metodoOverride: "override" Identificador nombre "(" {ParametroMetodo ","}* parametros ")" AnotacionTipo? tipo "=" Bloque b
  ;

syntax ParametroMetodo = parametroMetodo: Identificador nombre AnotacionTipo tipo;

syntax Bloque = bloque: "{" Instruccion* instrucciones "}";

syntax Ciclo
  = ciclo: "for" "(" Patron patron OperadorIteracion operador Iterable iterable ")" CuerpoCiclo cuerpo
  ;

// Un for recorre un rango de enteros (ambos extremos incluidos) o una colección.
syntax Iterable
  = rango: Expresion inicio "to" Expresion fin
  | coleccion: Expresion e
  ;

// En el cuerpo de un for, `s = s + i` es una asignación, igual que en un bloque.
syntax CuerpoCiclo
  = cuerpoBloque: Bloque b
  | cuerpoExpresion: Expresion!igual!conjuncion!disyuncion e
  | cuerpoExpresion: SentenciaLogica e
  | cuerpoAsignacion: VariableAsignacion asignacion
  ;

syntax Patron
  = patronVariable: Identificador nombre
  | patronTupla: "(" {Identificador ","}+ nombres ")"
  ;

syntax OperadorIteracion
  = desde: "\<-"
  | en: "in"
  ;

syntax Cuerpo
  = cuerpoBloque: Bloque b
  | cuerpoExpresion: Expresion e
  ;

syntax RutaOVariable
  = variable: Identificador id
  | acceso: RutaOVariable base "." Identificador campo
  | llamada: RutaOVariable base "(" {Expresion ","}* argumentos ")"
  ;

syntax Instanciacion
  = instanciacionConArgumentos: "new" Objeto ob "(" {Expresion ","}* argumentos ")" Bloque? cuerpo
  | instanciacionSimple: "new" Objeto ob () !>> "(" Bloque? cuerpo
  ;

// Los condicionales y las lambdas se extienden hasta donde puedan, así que como
// operandos de un operador van entre paréntesis.
syntax Expresion
  = entero: Entero n
  | decimal: Decimal d
  | booleano: Booleano b
  | cadena: Cadena c
  | caracter: Caracter c
  // `()` va después del espacio: un `(` en la línea siguiente también es una llamada.
  | ruta: RutaOVariable r () !>> "("
  | instanciacion: Instanciacion i
  | parentesis: "(" Expresion e ")"
  > negacion: "neg" Expresion!condicional!condicionalBloque!lambda!lambdaBloque e
    > right potencia: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "**" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
  > left ( multiplicacion: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "*" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
         | division: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "/" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
         | modulo: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "%" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
         )
  > left ( suma: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "+" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
         | resta: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "-" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
         )
  > non-assoc ( menor: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "\<" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
              | mayor: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "\>" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
              | menorIgual: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "\<=" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
              | mayorIgual: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "\>=" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
              | distinto: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "\<\>" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
              | igual: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "=" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
              )
  > left conjuncion: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "and" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
  > left disyuncion: Expresion!condicional!condicionalBloque!lambda!lambdaBloque izq "or" Expresion!condicional!condicionalBloque!lambda!lambdaBloque der
  > left ( condicional: "if" Expresion condicion "then" Cuerpo entonces "else" Expresion sino
    | condicionalBloque: "if" Expresion condicion "then" Cuerpo entonces "else" Bloque sino
    | lambda: "(" {ParametroMetodo ","}* parametros ")" "=\>" Expresion cuerpo
    | lambdaBloque: "(" {ParametroMetodo ","}* parametros ")" "=\>" Bloque b
    )
  ;
  