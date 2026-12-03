object A
object B
A.f = method(): Int
A.g = method() {
  val b = new B { override f(): Int = { 1 } }
}
