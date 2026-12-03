module PruebasJson

import IO;
import String;
import lang::json::IO;
import RunnerJson;

loc ejemplos = |project://proyecto-4/examples|;

loc destino = |project://proyecto-4/salida/prueba.json|;

str exportado(str ruta) {
  exportar(ejemplos + ruta, destino);
  return readFile(destino);
}

test bool programaCorrecto() {
  str json = exportado("ejecucion/override.ol");
  return contains(json, "\"parseOk\": true") && contains(json, "\"success\": true")
    && contains(json, "hola mundo") && contains(json, "\"_constructor\": \"programa\"")
    && contains(json, "\"Saludo.decir\"") && !contains(json, "\"src\"");
}

test bool errorDeSintaxisIncluyeElErrorDeRascal() {
  str json = exportado("invalidos/parentesis_sin_cerrar.ol");
  return contains(json, "\"parseOk\": false") && contains(json, "ParseError(") && !contains(json, "\"ast\"");
}

test bool errorDeTiposConservaLosModulos() {
  str json = exportado("tipado/invalidos/tipo_asignacion.ol");
  return contains(json, "\"parseOk\": true") && contains(json, "\"typeCheckOk\": false")
    && contains(json, "\"semanticOk\": true") && contains(json, "\"main\"");
}

test bool elementoInexistenteSeReportaAparte() {
  str json = exportado("tipado/invalidos/padre_inexistente.ol");
  return contains(json, "\"semanticOk\": false") && contains(json, "\"typeCheckOk\": true");
}
