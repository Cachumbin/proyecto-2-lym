module Parser

import ParseTree;
import Syntax;
import Cadenas;
import String;

start[S] parsearTexto(str texto, loc origen) = parse(#start[S], texto, origen);

start[S] parsearTexto(str texto) = parse(#start[S], texto);

start[S] parsearArchivo(loc archivo) = parse(#start[S], archivo);

// Acepta rutas absolutas (Linux o Windows) y relativas a la carpeta actual.
loc ubicacion(str ruta) {
  str normal = replaceAll(ruta, "\\", "/");
  if (startsWith(normal, "/")) return |file:///| + normal;
  if (/^[A-Za-z]:/ := normal) return |file:///| + normal;
  return |cwd:///| + normal;
}
