object Rango(val minimo: Int, val maximo: Int)
Rango.contiene = method(x: Int): Boolean {
  x >= minimo and x <= maximo
}
Rango.fuera = method(x: Int): Boolean {
  x < minimo or x > maximo
}

method main {
  val r = new Rango(1, 10)
  println(r.contiene(5))
  println(r.fuera(5))
  var ambos = false
  ambos = r.contiene(1) and r.contiene(10)
  println(ambos)
}
