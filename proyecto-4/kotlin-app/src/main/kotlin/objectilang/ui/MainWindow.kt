package objectilang.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.selection.DisableSelection
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.launch
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement
import objectilang.model.Modulo
import objectilang.model.RunResult
import objectilang.service.VeriLangService
import java.io.File
import javax.swing.JFileChooser
import javax.swing.filechooser.FileNameExtensionFilter

private val green = Color(0xFF66BB6A)
private val red = Color(0xFFEF5350)
private val yellow = Color(0xFFFFB300)
private val blue = Color(0xFF90CAF9)
private val grey = Color(0xFF9E9E9E)
private val background = Color(0xFF1E1E1E)
private val surface = Color(0xFF2D2D2D)
private val textColor = Color(0xFFEEEEEE)
private val disabledButton = Color(0xFF3A3A3A)

private val prettyJson = Json { prettyPrint = true }

/** Máximo de líneas del AST y de la salida que se dibujan; todo queda en el archivo JSON. */
private const val AST_LINES = 400
private const val OUTPUT_LINES = 500

@Composable
fun MainWindow() {
    val service = remember { VeriLangService() }
    val scope = rememberCoroutineScope()

    var filePath by remember { mutableStateOf("") }
    var result by remember { mutableStateOf<RunResult?>(null) }
    var running by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier.fillMaxSize().background(background).padding(24.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Text("Objectilang — Runner", color = textColor, fontSize = 22.sp)

        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            OutlinedTextField(
                value = filePath,
                onValueChange = { filePath = it },
                label = { Text("Ruta del archivo .ol", color = grey) },
                modifier = Modifier.weight(1f),
                singleLine = true,
                colors = OutlinedTextFieldDefaults.colors(
                    focusedTextColor = textColor, unfocusedTextColor = textColor,
                    focusedBorderColor = blue, unfocusedBorderColor = Color.Gray
                ),
                textStyle = LocalTextStyle.current.copy(fontFamily = FontFamily.Monospace)
            )

            Button(
                onClick = { chooseFile(service.projectRoot, filePath)?.let { filePath = it } },
                enabled = !running,
                colors = buttonColors(Color(0xFF455A64))
            ) {
                Text("Buscar")
            }

            Button(
                onClick = {
                    scope.launch {
                        running = true
                        result = null
                        result = service.run(filePath.trim())
                        running = false
                    }
                },
                enabled = filePath.isNotBlank() && !running,
                colors = buttonColors(Color(0xFF1565C0))
            ) {
                Text("Correr")
            }
        }

        if (running) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                CircularProgressIndicator(modifier = Modifier.size(20.dp), color = blue, strokeWidth = 2.dp)
                Text("Ejecutando Rascal, puede tardar cerca de 20 segundos…", color = grey)
            }
        }

        result?.let { ResultPanel(it) }
    }
}

/** Colores de un botón; deshabilitado sigue siendo visible sobre el fondo oscuro. */
@Composable
private fun buttonColors(color: Color) = ButtonDefaults.buttonColors(
    containerColor = color,
    disabledContainerColor = disabledButton,
    disabledContentColor = grey
)

private fun chooseFile(projectRoot: File, current: String): String? {
    val chooser = JFileChooser().apply {
        fileFilter = FileNameExtensionFilter("Programas de Objectilang (*.ol)", "ol")
        currentDirectory = File(current).parentFile?.takeIf { it.isDirectory }
            ?: projectRoot.resolve("examples")
    }
    return if (chooser.showOpenDialog(null) == JFileChooser.APPROVE_OPTION)
        chooser.selectedFile.absolutePath
    else null
}

/** Muestra todo lo que contiene el JSON de un programa. */
@Composable
fun ResultPanel(result: RunResult) {
    SelectionContainer {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .background(surface, RoundedCornerShape(8.dp))
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                // Sin JSON no se llegó a parsear; sin parseo no hay revisiones siguientes.
                StatusChip("Parser", result.parseOk.takeIf { result.jsonPath.isNotBlank() })
                StatusChip("Tipos", result.typeCheckOk.takeIf { result.parseOk }, yellow)
                StatusChip("Existencia", result.semanticOk.takeIf { result.parseOk })
                if (result.module.isNotBlank())
                    Text(result.module, color = blue, fontFamily = FontFamily.Monospace)
            }

            if (result.resumen.isNotBlank())
                Text(result.resumen, color = grey, fontFamily = FontFamily.Monospace, fontSize = 12.sp)

            if (result.error.isNotBlank())
                SectionBox("Error", result.error, red)

            if (result.semanticErrors.isNotEmpty())
                SectionBox("Elementos que no existen", result.semanticErrors.joinToString("\n"), red)

            if (result.typeErrors.isNotEmpty())
                SectionBox("Errores de tipos", result.typeErrors.joinToString("\n"), yellow)

            if (result.parseOk)
                ModuleList(result.modulos)

            if (result.output.isNotEmpty())
                SectionBox("Salida del programa", limitLines(result.output, OUTPUT_LINES), green)

            result.ast?.let { AstSection(it) }

            if (result.jsonPath.isNotBlank())
                Text("JSON: ${result.jsonPath}", color = grey, fontSize = 11.sp, fontFamily = FontFamily.Monospace)
        }
    }
}

/** Estado de una etapa: OK, FAIL o sin ejecutar (`null`). */
@Composable
private fun StatusChip(label: String, ok: Boolean?, failColor: Color = red) {
    val color = when (ok) {
        true -> green
        false -> failColor
        null -> grey
    }
    val state = when (ok) {
        true -> "OK"
        false -> "FAIL"
        null -> "—"
    }
    Box(
        modifier = Modifier
            .background(color.copy(alpha = 0.2f), RoundedCornerShape(4.dp))
            .padding(horizontal = 10.dp, vertical = 4.dp)
    ) {
        Text("$label: $state", color = color, fontSize = 13.sp)
    }
}

@Composable
private fun ModuleList(modules: List<Modulo>) {
    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text("Módulos del archivo (${modules.size})", color = blue, fontSize = 13.sp)
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .background(blue.copy(alpha = 0.07f), RoundedCornerShape(4.dp))
                .padding(10.dp),
            verticalArrangement = Arrangement.spacedBy(2.dp)
        ) {
            if (modules.isEmpty())
                Text("El archivo no define objetos, métodos ni main.", color = grey, fontSize = 13.sp)
            modules.forEach { module ->
                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    MonoText("línea ${module.linea}", grey, Modifier.width(80.dp))
                    MonoText(module.tipo, blue, Modifier.width(70.dp))
                    MonoText("${module.nombre} ${module.detalle}".trim(), textColor, Modifier.weight(1f))
                }
            }
        }
    }
}

@Composable
private fun MonoText(content: String, color: Color, modifier: Modifier = Modifier) {
    Text(content, color = color, modifier = modifier, fontFamily = FontFamily.Monospace, fontSize = 13.sp)
}

@Composable
private fun AstSection(ast: JsonElement) {
    var visible by remember(ast) { mutableStateOf(false) }
    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
        // Dentro de un SelectionContainer el clic se toma como selección de texto.
        DisableSelection {
            Text(
                if (visible) "▼ AST (JSON)" else "▶ AST (JSON)",
                color = blue,
                fontSize = 13.sp,
                modifier = Modifier.clickable { visible = !visible }.padding(vertical = 4.dp)
            )
        }
        if (visible) {
            val content = remember(ast) {
                limitLines(prettyJson.encodeToString(JsonElement.serializer(), ast).lines(), AST_LINES)
            }
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(blue.copy(alpha = 0.07f), RoundedCornerShape(4.dp))
                    .horizontalScroll(rememberScrollState())
                    .padding(10.dp)
            ) {
                MonoText(content, textColor)
            }
        }
    }
}

/** Une las líneas; si son más de [max], indica cuántas quedan solo en el JSON. */
private fun limitLines(lines: List<String>, max: Int): String =
    if (lines.size <= max) lines.joinToString("\n")
    else lines.take(max).joinToString("\n") + "\n… ${lines.size - max} líneas más en el archivo JSON"

@Composable
private fun SectionBox(title: String, content: String, color: Color) {
    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text(title, color = color, fontSize = 13.sp)
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .background(color.copy(alpha = 0.07f), RoundedCornerShape(4.dp))
                .padding(10.dp)
        ) {
            MonoText(content, textColor)
        }
    }
}
