object Animal(val nombre: String)
object Perro(val nombre: String, val edad: Int) extends Animal
object Dupla[T](val zeta: T, val alfa: T)

Animal.saludar = method(): String {
  "soy $nombre"
}

method main {
  val animal: Animal = new Perro("Luna", 3)
  println(animal.nombre)
  println(animal.saludar())
  println(new Perro("Sol", 5))
  for (parte <- new Dupla("primero", "segundo")) println(parte)
}
