object Base[A](val item: A)
object Caja[T](val item: T) extends Base[T]
object Productor[+T](val producir: () -> T)
object Consumidor[-T](val consumir: (T) -> Int)

val global: Int = 1
Caja.sumar = method(): Int {
  global + tarde
}
val tarde: Int = 2

method main {
  val base: Base[Int] = new Caja[Int](global)
  println(base.item)
}
