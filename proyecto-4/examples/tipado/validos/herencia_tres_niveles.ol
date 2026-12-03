object Animal(val nombre: String)
object Perro(val nombre: String) extends Animal
object Cachorro(val nombre: String) extends Perro

Animal.presentar = method(): String {
  "soy $nombre"
}
Perro.ladrar = method(): String {
  presentar()
}
Cachorro.jugar = method(): String {
  "${presentar()} ${ladrar()} $nombre"
}

method main {
  val c = new Cachorro("Nube")
  val texto: String = c.presentar()
  println(c.jugar())
  val otro = new Cachorro("Sol") {
    override presentar(): String = {
      "cachorro $nombre"
    }
  }
  println(otro.ladrar())
}
