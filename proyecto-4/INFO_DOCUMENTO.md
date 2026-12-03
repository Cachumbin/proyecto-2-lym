# Información para el documento — Proyecto 4

Material de consulta para escribir el documento. No es el documento.

## 1. Datos generales

- Curso: ISIS-2111 PLE. Proyecto 4.
- Lenguaje: **Objectilang** (definición propia de los proyectos anteriores).
- El enunciado habla de **VeriLang** y está fechado el 12 de mayo de 2026, antes del enunciado del proyecto 3 (13 de octubre de 2026). **Confirmar con el profesor** y ajustar esta nota según la respuesta. El servicio conserva el nombre pedido, `VeriLangService.kt`.
- Entrega: `.zip` con la solución y el documento.

## 2. Requisitos del enunciado y dónde se cumplen

| Requisito | Dónde |
|---|---|
| Reutilizar la definición del proyecto 3 corrigiendo errores | `src/`, sección 7 |
| Ejecutar el proyecto desde Kotlin | `kotlin-app/` |
| Extraer el AST a un archivo JSON | `src/RunnerJson.rsc`, salida en `salida/<programa>.json` |
| `VeriLangService.kt` abre el JSON | `kotlin-app/src/main/kotlin/objectilang/service/VeriLangService.kt` |
| La GUI llama al servicio | `ui/MainWindow.kt`, botón **Correr** |
| Parser: ok / fail con el error de Rascal | Indicador **Parser** y caja **Error** con `ParseError(...)` |
| Lista de módulos del archivo | Sección **Módulos del archivo** |
| Otra información relevante | Indicadores **Tipos** y **Existencia**, errores, salida del programa, resumen, AST, ruta del JSON |

## 3. Arquitectura y flujo

```
Usuario elige archivo.ol
        │
MainWindow.kt ──► VeriLangService.run(ruta)
        │
        │  java -Xss32m -Dfile.encoding=UTF-8 -jar rascal-shell-stable.jar
        │       RunnerJson <archivo.ol> <salida/archivo.json>
        ▼
RunnerJson.rsc: parsea → AST (implode) → TypePal → intérprete (solo sin errores)
        │
        ▼
salida/archivo.json
        │
VeriLangService.load(json) ──► RunResult ──► ResultPanel
```

### Lado Rascal

- `Syntax.rsc`, `Cadenas.rsc`: gramática. `Parser.rsc`: parser. `AST.rsc`, `Implode.rsc`: sintaxis abstracta.
- `TypeChecker.rsc`: tipos y regla de existencia con TypePal.
- `Interprete.rsc`: ejecución sobre el AST.
- `RunnerJson.rsc` (nuevo): arma el resultado y lo escribe con `lang::json::IO::writeJSON`, usando `explicitConstructorNames=true` para que cada nodo del AST guarde su constructor. Antes de escribir se quitan las anotaciones de ubicación (`unset`).
- Si falla algo inesperado, también se escribe un JSON con el error.

### Lado Kotlin

- `service/VeriLangService.kt`: valida el archivo y el jar, borra el JSON anterior (para no mostrar un resultado viejo), ejecuta Rascal con límite de 180 s, guarda la salida de Rascal en `salida/rascal.log` y abre el JSON.
- `model/RunResult.kt`: clases que corresponden a las claves del JSON.
- `ui/MainWindow.kt`: selector de archivos `.ol`, indicador de espera y panel de resultados.
- La llamada corre en un hilo de entrada/salida, así la ventana no se congela.

## 4. Formato del JSON

| Clave | Tipo | Significado |
|---|---|---|
| `success` | booleano | Parseó, tipó y se ejecutó sin errores |
| `module` | texto | Nombre del archivo |
| `parseOk` | booleano | Respeta la gramática |
| `typeCheckOk` | booleano | Sin errores de tipos |
| `semanticOk` | booleano | Todos los elementos usados existen |
| `typeErrors` | lista | Errores de tipos con su línea |
| `semanticErrors` | lista | Elementos inexistentes con su línea |
| `output` | lista | Líneas impresas por el programa |
| `error` | texto | Error de sintaxis, de ejecución o de Rascal |
| `resumen` | texto | Conteo de objetos, métodos, `main` e instrucciones globales |
| `modulos` | lista | `tipo`, `nombre`, `linea`, `detalle` |
| `ast` | objeto | AST completo; no aparece si falla el parser |

Ejemplo (resumido) para un programa con un padre inexistente:

```json
{
  "success": false,
  "module": "padre_inexistente.ol",
  "parseOk": true,
  "typeCheckOk": true,
  "semanticOk": false,
  "semanticErrors": ["Línea 1: Undefined objeto `Fantasma`"],
  "modulos": [
    { "tipo": "objeto", "nombre": "Perro", "linea": 1, "detalle": "extends Fantasma" }
  ],
  "ast": {
    "_constructor": "programa",
    "instrucciones": [
      { "_constructor": "objetoCreador", "nombre": "Perro", "genericos": [], "campos": [],
        "extiende": [ { "_constructor": "objeto", "nombre": "Fantasma", "argumentos": [] } ] }
    ]
  }
}
```

## 5. Decisiones de diseño

- **Módulos:** Objectilang no tiene la palabra `module`; se listan objetos, métodos externos y `main`, sin cambiar la gramática.
- **Comunicación por archivo:** como pide el enunciado, Kotlin lee un archivo JSON y no la salida de consola. El esqueleto del curso leía el JSON desde la consola.
- **Tipos y existencia separados:** los mensajes de nombres no resueltos van a "Elementos que no existen"; el resto, a "Errores de tipos".
- **Ejecución:** solo si no hay errores de tipos ni de existencia. Si falla durante la ejecución, se conserva la salida impresa hasta ese punto.
- **Indicadores:** si falla el parser, Tipos y Existencia aparecen como "—" (no se revisaron).
- **Versiones:** Rascal 0.43.0, TypePal 0.17.4 (en `pom.xml`), Kotlin 1.9.22, Compose Desktop 1.6.0, Gradle 8.5, JDK 17. La versión anterior (Rascal 0.33.8) ya no es compatible con esta configuración.

## 6. Punto de partida y fuentes

- Lenguaje: proyecto 3 propio (`proyecto-2-lym`). No se partió de soluciones de monitores ni de otros estudiantes.
- Interfaz: esqueleto Kotlin entregado por el curso (`skeleton-kotlin-app`). Cambios: paquete `milang` → `objectilang`; `LangService.kt` reemplazado por `VeriLangService.kt` (lee un archivo JSON); `RunResult.kt` con `modulos` y `ast`; interfaz con lista de módulos, AST, desplazamiento y estados sin ejecutar; `RunnerJson.rsc` escrito de nuevo para este lenguaje; pruebas Kotlin y `gradlew`.
- Librerías: Rascal y TypePal (usethesource), Compose Desktop y kotlinx (JetBrains).
- Se usó asistencia de IA (Claude Code) en revisión y código. Declararlo según la política del curso.

## 7. Corrección del proyecto 3 y errores corregidos

Nota recibida: 14,6 / 15. Comentarios:

1. **"No se derivan rangos del for".** Se agregó `for (i <- 1 to 10)` (también con `in`).
2. **"Hay casos con objetos inexistentes que no producen error".** Causas halladas en la versión entregada: `override` contra métodos de otro objeto, parámetros de tipo del padre visibles en el hijo, acceso a miembros que caía en variables globales y excepciones internas al pedir un miembro a un tipo básico.

Detalle de cada arreglo y su prueba en `CAMBIOS.md`: "Corrección del proyecto 3", "Revisión completa" y "Fase 2" (autorrevisión anterior).

### Cambios de gramática respecto a lo entregado

```
Ciclo            = "for" "(" Patron OperadorIteracion Iterable ")" CuerpoCiclo
Iterable         = Expresion "to" Expresion | Expresion
CuerpoCiclo      = Bloque | Expresion | SentenciaLogica | VariableAsignacion
Instruccion      = ... | Expresion (sin =, and, or) | SentenciaLogica
SentenciaLogica  = expresión and/or cuyo primer operando no es una igualdad
```

- `to` es palabra reservada.
- `if` y lambdas van entre paréntesis cuando son operandos de un operador o de `neg`.
- Un `(` después de un nombre o de `new A` pertenece a esa expresión, aunque esté en la línea siguiente.
- AST: `ciclo` recibe un `AstIterable` (`rango` o `coleccion`) y `AstCuerpo` agrega `cuerpoAsignacion`.

### Reglas del lenguaje que cambiaron

- El rango incluye ambos extremos; si el inicio supera al fin no se ejecuta.
- Los nombres de objeto son únicos en todo el programa, solo hay un `main` y los tipos básicos no se redefinen.
- `objeto.metodo` sin paréntesis es la función; para ejecutarla se escriben `()`.
- Al recorrer un objeto, sus campos deben tener un tipo común.
- Dentro de un `if` usado como instrucción, asignar requiere llaves.

## 8. Pruebas realizadas

| Conjunto | Casos | Resultado |
|---|---|---|
| `Pruebas` (parser y AST) | 21 | pasan |
| `PruebasTipos` | 57 | pasan |
| `PruebasEjecucion` | 24 | pasan |
| `PruebasPipeline` | 8 | pasan |
| `PruebasJson` | 4 | pasan |
| `VeriLangServiceTest` (Kotlin → Rascal → JSON) | 8 | pasan |

Además, durante la revisión (no forman parte del proyecto): 277 programas límite, varios miles de programas aleatorios sin ambigüedades ni caídas en la versión final, y tandas de 400 programas bien tipados cuya salida coincidió con un cálculo independiente.

La ventana se probó con clics y teclado en una pantalla virtual: **Buscar**, **Correr**, AST, errores de sintaxis, tipos, existencia y ejecución, rangos, salida larga, archivo inexistente, ventana angosta y cierre durante una ejecución. En el escritorio real (Hyprland) se abrió y cerró.

Probado en una fase anterior con una carpeta de usuario vacía: Rascal descarga TypePal solo.
Sistema de prueba: Linux. No se probó en Windows ni en macOS.

## 9. Cómo ejecutar

Ver `README.md`.

## 10. Limitaciones conocidas

- No se puede encadenar sobre una instanciación ni sobre paréntesis (`new A.m()`, `((x: Int) => x)(1)`); hay que guardar el valor en un `val`.
- Las cadenas no admiten secuencias de escape.
- Rutas de método de un solo nivel (`Objeto.metodo`).
- No hay colecciones nativas; `for` recorre un rango o los campos de una instancia.
- Si una variable declarada con el tipo padre guarda un hijo con campos adicionales, `for` también recorre esos campos, aunque el tipo se calculó solo con los del padre.
- `(if c then 1 else 2.0) / 4` hace división entera cuando se toma la rama entera; con `val x: Decimal = ...` el resultado es decimal.
- Los mensajes de nombres no resueltos salen en inglés (vienen de TypePal) y reasignar un `val` muestra uno de ellos.
- Recursión limitada a 500 llamadas anidadas; la interfaz detiene Rascal a los 180 segundos.
- Cada ejecución tarda cerca de 20 segundos porque arranca Rascal.
- `Plugin.rsc` (resaltado en VS Code) carga en la consola, pero no se probó dentro de VS Code.

## 11. Capturas

En `capturas/ventana/`, tomadas de la aplicación en ejecución (pantalla virtual, sin marco de ventana):

| Archivo | Qué muestra |
|---|---|
| `1_todo_ok_objetos.png` | Todo OK, módulos y salida |
| `2_parser_fail.png` | Parser FAIL con error de Rascal |
| `3_error_de_tipos.png` | Error de tipos |
| `4_regla_de_existencia.png` | Regla de existencia |
| `5_polimorfismo_ast.png` | Herencia y AST desplegado |

Las demás imágenes de `capturas/` son del panel generado por las pruebas. No van en el `.zip`.
