package objectilang

import androidx.compose.ui.ImageComposeScene
import androidx.compose.ui.unit.Density
import kotlinx.coroutines.runBlocking
import objectilang.model.RunResult
import objectilang.service.VeriLangService
import objectilang.ui.ResultPanel
import org.jetbrains.skia.EncodedImageFormat
import java.io.File
import kotlin.test.Test
import kotlin.test.assertContains
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** Pruebas de punta a punta: Kotlin llama a Rascal, que escribe el JSON, y Kotlin lo abre. */
class VeriLangServiceTest {
    private val service = VeriLangService()

    private fun run(example: String): RunResult = runBlocking {
        service.run(service.projectRoot.resolve("examples/$example").path)
    }.also { draw(it, File(example).nameWithoutExtension) }

    /** Dibuja el panel de resultados en una imagen, sin abrir ventanas. */
    private fun draw(result: RunResult, name: String) {
        val scene = ImageComposeScene(width = 950, height = 900, density = Density(1f)) { ResultPanel(result) }
        try {
            val png = assertNotNull(scene.render().encodeToData(EncodedImageFormat.PNG))
            val folder = File("build/capturas").apply { mkdirs() }
            folder.resolve("$name.png").writeBytes(png.bytes)
        } finally {
            scene.close()
        }
    }

    @Test
    fun `un programa correcto se parsea, se tipa y se ejecuta`() {
        val result = run("ejecucion/objetos.ol")

        assertTrue(result.success, result.error)
        assertTrue(result.parseOk && result.typeCheckOk && result.semanticOk)
        assertEquals(listOf("caja 42", "guau x3", "Dog", "cuenta 5"), result.output)
        assertEquals(
            listOf("Animal", "Dog", "Caja", "Contador", "Dog.ladrar", "main"),
            result.modulos.map { it.nombre }
        )
        assertNotNull(result.ast)
        assertTrue(File(result.jsonPath).isFile)
    }

    @Test
    fun `un error de sintaxis muestra el error de Rascal`() {
        val result = run("invalidos/parentesis_sin_cerrar.ol")

        assertFalse(result.parseOk)
        assertContains(result.error, "ParseError(")
        assertTrue(result.modulos.isEmpty())
        assertNull(result.ast)
    }

    @Test
    fun `un error de tipos conserva el parser en OK y no ejecuta`() {
        val result = run("tipado/invalidos/tipo_asignacion.ol")

        assertTrue(result.parseOk)
        assertFalse(result.typeCheckOk)
        assertTrue(result.output.isEmpty())
        assertContains(result.typeErrors.single(), "String")
    }

    @Test
    fun `un elemento inexistente se reporta en la regla de existencia`() {
        val result = run("tipado/invalidos/padre_inexistente.ol")

        assertTrue(result.parseOk)
        assertFalse(result.semanticOk)
        assertContains(result.semanticErrors.single(), "Fantasma")
    }

    @Test
    fun `un error de ejecucion conserva la salida anterior y acepta rutas con espacios`() = runBlocking {
        val folder = service.projectRoot.resolve("salida/carpeta con espacios").apply { mkdirs() }
        val source = folder.resolve("division por cero.ol")
        source.writeText("method main {\n  println(\"antes ñ\")\n  println(1 / 0)\n}\n")

        val result = service.run(source.path)
        draw(result, "error_de_ejecucion")

        assertTrue(result.parseOk && result.typeCheckOk)
        assertFalse(result.success)
        assertEquals(listOf("antes ñ"), result.output)
        assertContains(result.error, "División por cero")
    }

    @Test
    fun `una ruta relativa se toma desde la raiz del proyecto`() = runBlocking {
        val result = service.run("examples/list.ol")

        assertTrue(result.parseOk, result.error)
        assertEquals("list.ol", result.module)
    }

    @Test
    fun `un archivo inexistente no llama a Rascal`() = runBlocking {
        val result = service.run("/no/existe.ol")

        assertFalse(result.parseOk)
        assertContains(result.error, "No existe el archivo")
        assertEquals("", result.jsonPath)
    }

    @Test
    fun `un jar inexistente se explica`() = runBlocking {
        val broken = VeriLangService(rascalJar = File("/no/existe.jar"))

        val result = broken.run(broken.projectRoot.resolve("examples/list.ol").path)

        assertContains(result.error, "No se encontró el jar de Rascal")
    }
}
