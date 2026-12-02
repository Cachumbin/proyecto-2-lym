package objectilang.model

import kotlinx.serialization.Serializable
import kotlinx.serialization.Transient
import kotlinx.serialization.json.JsonElement

/** Un elemento de primer nivel del programa: objeto, método externo o `main`. */
@Serializable
data class Modulo(
    val tipo: String = "",
    val nombre: String = "",
    val linea: Int = 0,
    val detalle: String = ""
)

/**
 * Contenido del archivo JSON que genera el módulo Rascal `RunnerJson`.
 * Los nombres de los campos coinciden con las claves del JSON.
 *
 * @property parseOk el programa respeta la gramática.
 * @property typeCheckOk TypePal no reportó errores de tipos.
 * @property semanticOk todos los elementos usados existen (regla de existencia).
 * @property error error de sintaxis de Rascal, de ejecución o del propio servicio.
 * @property ast árbol de sintaxis abstracta; es nulo si el programa no parsea.
 * @property jsonPath ruta del JSON leído; la asigna el servicio.
 */
@Serializable
data class RunResult(
    val success: Boolean = false,
    val module: String = "",
    val parseOk: Boolean = false,
    val typeCheckOk: Boolean = false,
    val semanticOk: Boolean = false,
    val typeErrors: List<String> = emptyList(),
    val semanticErrors: List<String> = emptyList(),
    val output: List<String> = emptyList(),
    val error: String = "",
    val resumen: String = "",
    val modulos: List<Modulo> = emptyList(),
    val ast: JsonElement? = null,
    @Transient val jsonPath: String = ""
)
