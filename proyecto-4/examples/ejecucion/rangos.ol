method main {
  var suma = 0
  for (i <- 1 to 4) suma = suma + i
  println(suma)
  val limite = 2
  for (i in limite - 1 to limite * 2) {
    println("i=$i")
  }
  for (i <- 3 to 1) println("no se imprime")
  for (i <- neg 1 to 0) println(i)
}
