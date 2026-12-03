object Par[K, V](val clave: K, val valor: V)
object Ratings[K, V](val primero: Par[K, V], val segundo: Par[K, V])
object Numeros(val uno: Int, val dos: Int)

method main {
  val ratings = new Ratings(new Par("Up", 9), new Par("Her", 8))
  for ((name, rating) <- ratings) print("Movie: $name, Rating: $rating
")
  var total = 0
  for (n <- new Numeros(20, 22)) total = total + n
  println(total)
}
