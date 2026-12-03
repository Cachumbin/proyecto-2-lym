object Caja[A](var dentro: A)
object Productor[+T](val caja: Caja[T])
