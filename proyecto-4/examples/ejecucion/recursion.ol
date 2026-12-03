object Calculo

Calculo.factorial = method(n: Int): Int {
  if n < 2 then 1 else n * factorial(n - 1)
}

Calculo.doble = method(n: Int): Int {
  factorial(n) * 2
}

method main {
  val calculo = new Calculo
  println(calculo.factorial(5))
  println(calculo.doble(4))
  println(calculo.factorial(40))
}
