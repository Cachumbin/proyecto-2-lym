object Animal
object Perro extends Animal
object Gato extends Animal
object Cachorro extends Perro

Animal.sonido = method(): String
Animal.presentar = method(): String {
  "hago ${sonido()}"
}
Perro.sonido = method(): String {
  "guau"
}
Gato.sonido = method(): String {
  "miau"
}
Cachorro.sonido = method(): String {
  "guau guau"
}

method main {
  val perro: Animal = new Perro
  val gato: Animal = new Gato
  val cachorro = new Cachorro
  println(perro.sonido())
  println(gato.sonido())
  println(cachorro.presentar())
}
