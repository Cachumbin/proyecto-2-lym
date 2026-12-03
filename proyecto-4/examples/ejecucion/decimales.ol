object Medida(val valor: Decimal)
object Calculo

Calculo.mitad = method(d: Decimal): Decimal {
  d / 2
}

Calculo.uno = method(): Decimal {
  1
}

method main {
  val calculo = new Calculo
  val d: Decimal = 1
  var total: Decimal = 0.5
  total = 3
  println(d / 2)
  println(total / 2)
  println(calculo.mitad(1))
  println(calculo.uno() / 4)
  val medida = new Medida(5)
  println(medida.valor / 2)
  println(neg 2.0 ** 2)
  println(2.0 ** neg 1)
}
