module PruebasEjecucion

import Interprete;
import String;

private str salidaDe(str nombre) = ejecutarArchivo(|project://proyecto-4/examples/ejecucion/<nombre>.ol|);

test bool aritmetica() = salidaDe("aritmetica") ==
  "suma 9\ndivision 3\nmodulo 1\npotencia 1024\ndecimal 7.5\nprecedencia 9\nnegado -7\ncomparacion true\n";

test bool variables() = salidaDe("variables") == "contador=10 letra=z\nmaximo 10\n";

test bool objetos() = salidaDe("objetos") == "caja 42\nguau x3\nDog\ncuenta 5\n";

test bool lambdas() = salidaDe("lambdas") == "2\n5\ndoblando 21\n42\n";

test bool sobrescritura() = salidaDe("override") == "hola mundo\n";

test bool ejemploListaDelEnunciado() =
  ejecutarArchivo(|project://proyecto-4/examples/list.ol|) == "Print the line of animal dogs: Dog";

test bool ejemploTransformerDelEnunciado() =
  ejecutarArchivo(|project://proyecto-4/examples/transformer.ol|)
    == "Preparing specialized food for an animal...\nResulting food type: DogFood";

test bool divisionPorCeroEsErrorDeEjecucion() {
  try {
    ejecutarTexto("method main {\n  println(1 / 0)\n}");
  } catch errorEjecucion(_): return true;
  return false;
}

test bool variableInexistenteEsErrorDeEjecucion() {
  try {
    ejecutarTexto("method main {\n  println(x)\n}");
  } catch errorEjecucion(_): return true;
  return false;
}

test bool recursionYLlamadaEntreMetodos() =
  salidaDe("recursion") == "120\n48\n815915283247897734345611269596115894272000000000\n";

test bool decimalesNoSeTruncan() =
  salidaDe("decimales") == "0.5\n1.5\n0.5\n0.25\n2.5\n4.0\n0.5\n";

test bool camposHeredadosYEnOrdenDeDeclaracion() =
  salidaDe("herencia") == "Luna\nsoy Luna\nPerro(Sol, 5)\nprimero\nsegundo\n";

test bool nombresQueContienenPalabrasReservadas() =
  salidaDe("palabras") == "6\ntrue\ntrue\ntrue\n";

bool fallaEnEjecucion(str programa, str parte) {
  try {
    ejecutarTexto(programa);
  } catch errorEjecucion(str mensaje): return contains(mensaje, parte);
  return false;
}

test bool recursionSinFinEsErrorDeEjecucion() = fallaEnEjecucion(
  "object M\nM.f = method(n: Int): Int {\n  f(n + 1)\n}\nmethod main {\n  val m = new M\n  println(m.f(0))\n}",
  "Recursión demasiado profunda");

test bool recursionMedianaFunciona() = ejecutarTexto(
  "object M\nM.suma = method(n: Int): Int {\n  if n \< 1 then 0 else n + suma(n - 1)\n}\nmethod main {\n  val m = new M\n  println(m.suma(100))\n}") == "5050\n";

test bool exponenteNegativoEnteroEsErrorDeEjecucion() =
  fallaEnEjecucion("method main {\n  println(2 ** neg 1)\n}", "exponente negativo");

test bool potenciaDeBaseNoValidaEsErrorDeEjecucion() =
  fallaEnEjecucion("method main {\n  println(neg 2.0 ** 0.5)\n}", "exponente entero");

test bool herenciaDeTresNiveles() =
  ejecutarArchivo(|project://proyecto-4/examples/tipado/validos/herencia_tres_niveles.ol|)
    == "soy Nube soy Nube Nube\ncachorro Sol\n";

test bool metodosRedefinidosEnObjetosHijos() =
  salidaDe("polimorfismo") == "guau\nmiau\nhago guau guau\n";

// Corrección del proyecto 3: el for recorre rangos.
test bool rangos() = salidaDe("rangos") == "10\ni=1\ni=2\ni=3\ni=4\n-1\n0\n";

test bool forDelSnippet4() = salidaDe("colecciones") == "Movie: Up, Rating: 9\nMovie: Her, Rating: 8\n42\n";

test bool expresionesLogicasComoValorDeMetodo() = salidaDe("logicas") == "true\nfalse\ntrue\n";

test bool ambitosYValores() = salidaDe("ambitos") == "2\n10\nhola\nLocal(3)\ngrande\n1.5\n\n4\n";

test bool variableSinValor() = fallaEnEjecucion("var x: Int\nprintln(x)", "antes de recibir un valor");
