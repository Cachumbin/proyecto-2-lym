# Objectilang — Proyecto 4 (ISIS-2111 PLE)

Interfaz de escritorio en Kotlin para el lenguaje Objectilang definido en Rascal.
Rascal extrae el AST del programa `.ol` a un archivo JSON y la aplicación Kotlin lo abre.

## Requisitos

- JDK 17 (sirve cualquiera entre 17 y 21; Gradle 8.5 no corre con versiones más nuevas).
- Internet la primera vez: Gradle y Rascal descargan sus dependencias.
- `rascal-shell-stable.jar` (Rascal 0.43.0) en la raíz del proyecto:

```bash
curl -L -o rascal-shell-stable.jar https://releases.usethesource.io/maven/org/rascalmpl/rascal/0.43.0/rascal-0.43.0.jar
```

## Ejecutar la interfaz

```bash
cd kotlin-app
./gradlew run          # en Windows: gradlew.bat run
```

Si el Java por defecto no es 17–21, indicar el JDK:

```bash
JAVA_HOME=/ruta/al/jdk-17 ./gradlew run
```

En la ventana: **Buscar** un archivo `.ol` (por ejemplo en `examples/`) y pulsar **Correr**.
También se puede escribir la ruta; si es relativa, se toma desde la raíz del proyecto.
Cada ejecución tarda cerca de 20 segundos porque arranca Rascal. El JSON queda en `salida/`.

Variables de entorno opcionales: `OBJECTILANG_ROOT` (raíz del proyecto) y `RASCAL_JAR`.

## Desde la terminal (en la raíz del proyecto)

```bash
# Extraer el AST a JSON
java -Xss32m -jar rascal-shell-stable.jar RunnerJson examples/list.ol salida/list.json

# Solo ejecutar un programa
java -Xss32m -jar rascal-shell-stable.jar Main examples/ejecucion/objetos.ol
```

## El lenguaje en breve

`for` recorre un rango o una colección:

```
for (i <- 1 to 10) println(i)
for ((nombre, nota) <- notas) println("$nombre: $nota")
```

## Pruebas

Rascal, desde la raíz (`java -Xss32m -jar rascal-shell-stable.jar` abre la consola):

```
import Pruebas;
import PruebasTipos;
import PruebasEjecucion;
import PruebasPipeline;
import PruebasJson;
:test
```

Kotlin, de punta a punta (necesita el jar de Rascal):

```bash
cd kotlin-app
./gradlew test
```

## Estructura

| Ruta | Contenido |
|---|---|
| `src/` | Gramática, AST, parser, TypePal, intérprete, exportador JSON y pruebas Rascal |
| `examples/` | Programas `.ol` válidos e inválidos |
| `kotlin-app/` | Aplicación Compose Desktop |
| `pom.xml`, `META-INF/` | Configuración del proyecto Rascal (TypePal 0.17.4) |
