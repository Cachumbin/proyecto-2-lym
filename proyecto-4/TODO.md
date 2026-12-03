# TODO — Objectilang, Proyecto 4 (ISIS-2111 PLE)

## Estado (29 nov 2026)

- Corrección del proyecto 3 (14.6/15) atendida y revisión completa terminada (fases 7 y 8). Falta la entrega (fase 9).
- Verificado: 114/114 pruebas Rascal, 8/8 pruebas Kotlin y la ventana probada.
- Sin repositorio git ni commits en `proyecto-4`. `proyecto-2-lym` no se modificó.
- Detalle de cambios en `CAMBIOS.md`; insumos del documento en `INFO_DOCUMENTO.md`; ejecución en `README.md`.

## Decisiones

- Lenguaje: Objectilang (el PDF dice VeriLang; falta confirmar con el profesor).
- El servicio Kotlin se llama `VeriLangService.kt`, como pide el enunciado.
- "Lista de módulos": objetos, métodos externos y `main`. Sin cambiar la gramática.
- Versión: Rascal 0.43.0 + TypePal 0.17.4 (0.33.8 ya no es compatible).
- Regla nueva del lenguaje: el objeto hijo declara en su constructor los campos heredados.
- Rangos: `inicio to fin`, ambos incluidos (el enunciado 1 no define la sintaxis).
- Nombres de objeto únicos, un solo `main`, `if` y lambdas entre paréntesis como operandos.
- El documento lo escribe el usuario; aquí solo se prepara `INFO_DOCUMENTO.md`.
- `.zip` sin el jar de Rascal (89 MB); `README.md` explica cómo bajarlo.

## FASE 1 — Preparación

- [x] Revisar los PDF y el esqueleto contra instrucciones ocultas (limpios)
- [x] Crear `proyecto-4` con copia del proyecto 3 y del esqueleto Kotlin
- [x] Las pruebas Rascal pasan en la carpeta nueva
- [x] El esqueleto Kotlin compila (Gradle 8.5 + Java 17)

## FASE 2 — Autorrevisión del proyecto 3

- [x] Revisar gramática, AST, TypePal e intérprete contra el enunciado del proyecto 3
- [x] Nombres que contienen palabras reservadas (`negativo`, `orden`) ya no son ambiguos
- [x] `and` con más precedencia que `or`
- [x] Herencia: redefinir métodos del padre, miembros de abuelos, campos heredados, herencia cíclica
- [x] Ejecución: recursión y llamadas entre métodos, límite de 500 llamadas
- [x] Decimales, exponentes y orden de declaración de los campos
- [x] TypePal: uso antes de declarar y varianza anidada
- [x] Correr en Rascal 0.43.0 con TypePal 0.17.4
- [x] Limpiar sobrantes (`examples/expresiones.obj`)

## FASE 3 — Exportar el AST a JSON

- [x] `src/RunnerJson.rsc`: parsea, tipa, ejecuta y escribe el JSON con el AST
- [x] Errores de sintaxis con el mensaje de Rascal
- [x] Probado desde terminal con archivos válidos e inválidos
- [x] `src/PruebasJson.rsc` (4 pruebas)

## FASE 4 — VeriLangService.kt

- [x] Llamar a Rascal desde Kotlin
- [x] Abrir y deserializar el archivo JSON
- [x] Rutas configurables (`OBJECTILANG_ROOT`, `RASCAL_JAR`)

## FASE 5 — Interfaz

- [x] Estado del parser: ok / fail con el error de Rascal
- [x] Lista de módulos del archivo
- [x] Otra información: errores de tipos, existencia, salida del programa, resumen y AST
- [x] Selector de archivos `.ol`

## FASE 6 — Pruebas de punta a punta

- [x] Casos válidos e inválidos de punta a punta (8 pruebas Kotlin)
- [x] Instrucciones de ejecución probadas con carpeta de usuario vacía (Linux)
- [x] Probar la ventana (Buscar, Correr, AST, errores, ventana angosta) en pantalla virtual
- [x] Abrir y cerrar la ventana en el escritorio real (Hyprland)
- [x] Arreglar: el AST no se desplegaba al hacer clic
- [x] Arreglar: las rutas relativas se buscaban en `kotlin-app/`
- [x] Arreglar: un archivo inexistente mostraba `Parser: FAIL`
- [x] Arreglar: botones deshabilitados casi invisibles
- [x] Capturas de la ventana en `capturas/ventana/`

## FASE 7 — Corrección del proyecto 3

- [x] "No se derivan rangos del for": gramática, AST, tipos, intérprete y pruebas (`for (i <- 1 to 10)`)
- [x] "Hay casos con objetos inexistentes que no producen error": encontrar todos y arreglarlos con prueba
- [x] El `for` del Snippet 4 del enunciado 1 parsea, tipa y se ejecuta

## FASE 8 — Revisión completa

- [x] Leer todos los módulos Rascal
- [x] Probar programas límite contra los enunciados 1, 2 y 3
- [x] Arreglar cada error encontrado con su prueba
- [x] Revisar el código Kotlin
- [x] Todas las pruebas Rascal y Kotlin pasan
- [x] Probar la ventana otra vez
- [x] Actualizar `CAMBIOS.md`, `INFO_DOCUMENTO.md` y `README.md`

## FASE 9 — Entrega

- [x] `INFO_DOCUMENTO.md` completo
- [ ] Confirmar con el profesor el enunciado "VeriLang" — usuario
- [ ] Ajustar nota de VeriLang en `INFO_DOCUMENTO.md` según la respuesta
- [ ] Escribir el documento, declarando el uso de IA según las reglas del curso — usuario
- [ ] Armar el `.zip` con la solución y el documento
- [ ] Probar el `.zip` final recién extraído

## Notas

- No probado en Windows ni macOS.
- `Plugin.rsc` (VS Code) no se volvió a probar.
- Limitaciones conocidas del lenguaje: `INFO_DOCUMENTO.md`, sección 10.
