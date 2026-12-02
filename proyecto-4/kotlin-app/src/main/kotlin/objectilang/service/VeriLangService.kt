package objectilang.service

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlinx.serialization.json.Json
import objectilang.model.RunResult
import java.io.File
import java.util.concurrent.TimeUnit

/**
 * Servicio que conecta la interfaz Kotlin con el lenguaje definido en Rascal.
 *
 * 1. Ejecuta el módulo Rascal `RunnerJson`, que extrae el AST del programa a un archivo JSON.
 * 2. Abre ese archivo JSON y lo convierte en un [RunResult].
 *
 * La raíz del proyecto es la carpeta que contiene `META-INF/RASCAL.MF`. Se puede indicar
 * con la variable de entorno `OBJECTILANG_ROOT`; el jar de Rascal, con `RASCAL_JAR`.
 */
class VeriLangService(
    val projectRoot: File = defaultProjectRoot(),
    private val rascalJar: File = defaultRascalJar(projectRoot),
    private val timeoutSeconds: Long = 180
) {
    private val json = Json { ignoreUnknownKeys = true }

    /** Carpeta donde quedan los archivos JSON generados. */
    private val outputDir: File = projectRoot.resolve("salida")

    /**
     * Ejecuta Rascal sobre [sourcePath] y devuelve el contenido del JSON generado.
     * Una ruta relativa se toma desde la raíz del proyecto.
     */
    suspend fun run(sourcePath: String): RunResult = withContext(Dispatchers.IO) {
        try {
            val source = projectRoot.resolve(sourcePath).absoluteFile
            require(source.isFile) { "No existe el archivo: ${source.path}" }

            val target = outputDir.resolve("${source.nameWithoutExtension}.json")
            export(source, target)
            load(target)
        } catch (e: Exception) {
            RunResult(module = File(sourcePath).name, error = e.message ?: e.toString())
        }
    }

    /** Abre un archivo JSON generado por `RunnerJson`. */
    fun load(jsonFile: File): RunResult {
        val content = jsonFile.readText(Charsets.UTF_8)
        return json.decodeFromString<RunResult>(content).copy(jsonPath = jsonFile.absolutePath)
    }

    private fun export(source: File, target: File) {
        check(projectRoot.resolve("META-INF/RASCAL.MF").isFile) {
            "No se encontró el proyecto Rascal (META-INF/RASCAL.MF) en ${projectRoot.path}"
        }
        check(rascalJar.isFile) {
            "No se encontró el jar de Rascal en ${rascalJar.path}"
        }
        outputDir.mkdirs()
        // Se borra el JSON anterior para no mostrar un resultado viejo si Rascal falla.
        check(!target.exists() || target.delete()) { "No se pudo reemplazar ${target.path}" }

        val javaBinary = File(System.getProperty("java.home")).resolve("bin/java").path
        val command = listOf(
            javaBinary,
            "-Xss32m",
            "-Dfile.encoding=UTF-8",
            "-jar", rascalJar.absolutePath,
            "RunnerJson",
            source.path,
            target.absolutePath
        )

        // La salida de Rascal va a un archivo para que el proceso nunca se bloquee al escribir.
        val log = outputDir.resolve("rascal.log")
        val process = ProcessBuilder(command)
            .directory(projectRoot)
            .redirectErrorStream(true)
            .redirectOutput(log)
            .start()
        process.outputStream.close()

        // Si se cierra la ventana a mitad de una ejecución, Rascal no debe quedar vivo.
        val detener = Thread { process.destroyForcibly() }
        Runtime.getRuntime().addShutdownHook(detener)

        try {
            check(process.waitFor(timeoutSeconds, TimeUnit.SECONDS)) {
                "Rascal tardó más de $timeoutSeconds s y fue detenido"
            }
        } finally {
            if (process.isAlive) process.destroyForcibly()
            runCatching { Runtime.getRuntime().removeShutdownHook(detener) }
        }

        check(target.isFile) {
            val lastLines = log.readLines(Charsets.UTF_8).takeLast(25).joinToString("\n")
            "Rascal no generó el archivo JSON (código ${process.exitValue()}):\n$lastLines"
        }
    }

    companion object {
        fun defaultProjectRoot(): File {
            System.getenv("OBJECTILANG_ROOT")?.let { return File(it).absoluteFile }
            val start = File(System.getProperty("user.dir")).absoluteFile
            return generateSequence(start) { it.parentFile }
                .firstOrNull { it.resolve("META-INF/RASCAL.MF").isFile }
                ?: start
        }

        fun defaultRascalJar(projectRoot: File): File =
            System.getenv("RASCAL_JAR")?.let { File(it).absoluteFile }
                ?: projectRoot.resolve("rascal-shell-stable.jar")
    }
}
