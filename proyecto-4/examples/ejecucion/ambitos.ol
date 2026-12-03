object Contador(var n: Int)
Contador.mas = method(n: Int): Int { n + 1 }
Contador.saludo = method(): String { "hola" }

method main {
  val c = new Contador(10) { }
  println(c.mas(1))
  println(c.n)
  val f: () -> String = c.saludo
  println(f())
  object Local(val k: Int)
  println(new Local(3))
  if c.n > 5 then println("grande") else { c.n = 0 }
  val g: (Int) -> Decimal = (x: Int) => x
  println(g(3) / 2)
  println("")
  val paso = 4
  Contador.salto = method(): Int { paso }
  println(c.salto())
}
